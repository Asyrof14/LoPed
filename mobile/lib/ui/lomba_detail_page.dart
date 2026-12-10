import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../api/api_client.dart';
import '../api/cloudinary_service.dart';
import '../models/lomba.dart';
import '../models/pendaftaran.dart';
import '../models/ui_state.dart';
import '../repository/lomba_repository.dart';
import '../state/auth_state.dart';
import '../state/lomba_detail_state.dart';
import '../state/lomba_list_state.dart';
import '../state/pendaftaran_list_state.dart';
import '../state/sync_state.dart';
import 'login_page.dart';
import 'lomba_form_page.dart';
import 'loped_widgets.dart';
import 'ui_state_view.dart';

void openLombaDetail(BuildContext context, int id) {
  final repo = context.read<LombaRepository>();
  final list = context.read<LombaListState>();
  final pend = context.read<PendaftaranListState>();
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => ChangeNotifierProvider(
        create: (_) => LombaDetailState(repo, id, onChanged: () {
          list.load(refresh: true);
          pend.load(refresh: true);
        })
          ..load(),
        child: const LombaDetailPage(),
      ),
    ),
  );
}

class LombaDetailPage extends StatefulWidget {
  const LombaDetailPage({super.key});
  @override
  State<LombaDetailPage> createState() => _LombaDetailPageState();
}

class _LombaDetailPageState extends State<LombaDetailPage> {
  final _catatan = TextEditingController();
  final _scrollCtrl = ScrollController();
  final _picker = ImagePicker();
  final _cloudinary = CloudinaryService();

  // State daftar peserta & file sertifikat yang dipilih penyelenggara
  List<Pendaftaran>? _participants;
  bool _loadingParticipants = false;
  final Map<int, XFile> _pickedCertFiles = {};
  bool _publishingCerts = false;

  @override
  void dispose() {
    _catatan.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  bool _isDeadlinePassed(Lomba l) {
    final tutup = DateTime.tryParse(l.tanggalTutup.replaceFirst(' ', 'T'));
    if (tutup == null) return false;
    return DateTime.now().isAfter(tutup);
  }

  bool _isOutsideSchedule(Lomba l) {
    final now = DateTime.now();
    final buka = DateTime.tryParse(l.tanggalBuka.replaceFirst(' ', 'T'));
    final tutup = DateTime.tryParse(l.tanggalTutup.replaceFirst(' ', 'T'));

    if (buka != null && now.isBefore(buka)) return true;
    if (tutup != null && now.isAfter(tutup)) return true;
    return false;
  }

  String? _participantsError;

  Future<void> _ensureParticipantsLoaded(LombaRepository repo, int lombaId) async {
    if (_participants != null || _loadingParticipants || _participantsError != null) return;
    _loadingParticipants = true;
    try {
      final list = await repo.pesertaLomba(lombaId);
      if (mounted) {
        setState(() {
          // Ambil semua peserta yang tidak dibatalkan
          _participants = list.where((p) => p.status != 'dibatalkan').toList();
          _participantsError = null;
        });
      }
    } on ApiException catch (e) {
      if (mounted) {
        setState(() => _participantsError = '${e.status ?? ''} ${e.message}');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _participantsError = e.toString());
      }
    } finally {
      _loadingParticipants = false;
    }
  }

  Future<void> _pickCertificateFor(int pendaftaranId) async {
    final picked = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (picked == null) return;
    setState(() {
      _pickedCertFiles[pendaftaranId] = picked;
    });
  }

  Future<void> _publishCertificates(LombaRepository repo, int lombaId) async {
    if (_pickedCertFiles.isEmpty) {
      showSnack('Pilih minimal satu file sertifikat peserta terlebih dahulu.');
      return;
    }
    setState(() => _publishingCerts = true);
    try {
      for (final entry in _pickedCertFiles.entries) {
        final url = await _cloudinary.uploadImage(entry.value);
        await repo.kirimSertifikat(entry.key, url);
      }
      _pickedCertFiles.clear();
      _participants = null; // muat ulang status sertifikat peserta
      await _ensureParticipantsLoaded(repo, lombaId);
      showSnack('Sertifikat berhasil dipublikasikan ke peserta!');
    } on ApiException catch (e) {
      showSnack(e.message);
    } catch (_) {
      showSnack('Gagal mengunggah sertifikat. Periksa koneksi internet.');
    } finally {
      if (mounted) setState(() => _publishingCerts = false);
    }
  }

  Future<void> _downloadCertificate(String url) async {
    final uri = Uri.tryParse(url);
    if (uri == null) {
      showSnack('Tautan sertifikat tidak valid.');
      return;
    }
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok) {
      showSnack('Tidak dapat membuka tautan sertifikat.');
    }
  }

  Pendaftaran? _findMyPendaftaran(
      PendaftaranListState pendState, int lombaId) {
    final s = pendState.state;
    if (s is UiData<List<Pendaftaran>>) {
      for (final p in s.data) {
        if (p.lomba.id == lombaId) return p;
      }
    }
    return null;
  }

  Future<void> _konfirmasiBatal(
    BuildContext context,
    PendaftaranListState pendState,
    LombaDetailState detailState,
    Pendaftaran p,
  ) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Batalkan Pendaftaran?'),
        content: Text(
          'Kamu yakin ingin membatalkan pendaftaran pada "${p.lomba.judul}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Tidak'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Ya, Batalkan'),
          ),
        ],
      ),
    );

    if (yakin != true || !context.mounted) return;
    final msg = await pendState.batalkan(p);
    showSnack(msg);
    if (context.mounted) {
      await detailState.load(refresh: true);
      if (context.mounted) {
        context.read<LombaListState>().load(refresh: true);
      }
    }
  }

  Widget _infoBlock(String label, String value, {bool isTitle = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.black54,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: TextStyle(
              fontSize: isTitle ? 19 : 14.5,
              fontWeight: isTitle ? FontWeight.w600 : FontWeight.w400,
              height: 1.4,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final d = context.watch<LombaDetailState>();
    final repo = context.watch<LombaRepository>();
    final auth = context.watch<AuthState>();
    final pendState = context.watch<PendaftaranListState>();

    final isLoggedIn = auth.status == AuthStatus.loggedIn;
    final me = isLoggedIn ? auth.userId : null;
    final screenWidth = MediaQuery.of(context).size.width;
    final galleryHeight = screenWidth > 700 ? 270.0 : 205.0;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const LopedTopBar(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 20, 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back_ios_new_rounded,
                        size: 19, color: Colors.black87),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Competition Detail',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: UiStateView<Lomba>(
                state: d.state,
                onRefresh: () async {
                  _participants = null;
                  await d.load(refresh: true);
                },
                onData: (l) {
                  final isOwner = me != null &&
                      l.pemostingId != null &&
                      l.pemostingId == me;
                  final deadlinePassed = _isDeadlinePassed(l);

                  if (isOwner && deadlinePassed) {
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      _ensureParticipantsLoaded(repo, l.id);
                    });
                  }

                  final registered = isLoggedIn && repo.isRegistered(l.id);
                  final pending = isLoggedIn && repo.hasPendingDaftar(l.id);
                  final full = l.sisaKuota != null && l.sisaKuota! <= 0;
                  final closed = l.status != 'terbit' || _isOutsideSchedule(l);

                  final myPendaftaran =
                      isLoggedIn ? _findMyPendaftaran(pendState, l.id) : null;
                  final activePendaftaran =
                      (myPendaftaran != null && myPendaftaran.aktif)
                          ? myPendaftaran
                          : null;

                  final canCancel = activePendaftaran != null && !closed;
                  final isCancelling = activePendaftaran != null &&
                      pendState.cancellingIds.contains(activePendaftaran.id);

                  final hasCertificate =
                      myPendaftaran != null && myPendaftaran.punyaSertifikat;

                  String buttonLabel = 'JOIN THIS COMPETITION';
                  if (!isLoggedIn) {
                    buttonLabel = 'SIGN IN TO JOIN';
                  } else if (registered) {
                    buttonLabel = 'ALREADY JOINED';
                  } else if (pending) {
                    buttonLabel = 'WAITING TO SYNC';
                  } else if (closed) {
                    buttonLabel = 'REGISTRATION CLOSED';
                  } else if (full) {
                    buttonLabel = 'KUOTA PENUH';
                  }

                  final canRegister = !isLoggedIn
                      ? (!closed && !full)
                      : !(registered || pending || closed || full);
                  final enabled = canRegister && !d.submitting;

                  final quotaText = l.kuota == null
                      ? 'Unlimited'
                      : '${l.kuota} (${l.sisaKuota ?? 0} remaining)';

                  final posterCount = l.gambar.isEmpty ? 1 : l.gambar.length;

                  return ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.only(bottom: 32),
                    children: [
                      // 1. Galeri Poster
                      SizedBox(
                        height: galleryHeight,
                        child: Scrollbar(
                          controller: _scrollCtrl,
                          thumbVisibility:
                              screenWidth > 700 && posterCount > 1,
                          child: ListView.separated(
                            controller: _scrollCtrl,
                            scrollDirection: Axis.horizontal,
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            itemCount: posterCount,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 12),
                            itemBuilder: (_, i) {
                              return AspectRatio(
                                aspectRatio: 16 / 10,
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: l.gambar.isEmpty
                                      ? Container(
                                          color: const Color(0xFFD9D9D9),
                                        )
                                      : Image.network(
                                          l.gambar[i],
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) =>
                                              Container(
                                            color: const Color(0xFFD9D9D9),
                                            child: const Center(
                                              child: Icon(
                                                Icons.broken_image_outlined,
                                                color: Colors.black45,
                                              ),
                                            ),
                                          ),
                                        ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // 2. Detail Informasi Lomba
                      Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 720),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 22),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _infoBlock('Title', l.judul, isTitle: true),
                                _infoBlock('Description', l.deskripsi),
                                _infoBlock('Category', l.kategori),
                                _infoBlock('Open', l.tanggalBuka),
                                _infoBlock('Close', l.tanggalTutup),
                                _infoBlock('Quota', quotaText),
                                if (l.pemostingNama != null)
                                  _infoBlock('Organizer',
                                      '${l.penyelenggara} (${l.pemostingNama})'),

                                const SizedBox(height: 10),

                                // 3A. TAMPILAN PEMILIK LOMBA (OWNER)
                                if (isOwner) ...[
                                  if (!deadlinePassed)
                                    // Sebelum deadline -> Tombol EDIT COMPETITION
                                    SizedBox(
                                      width: double.infinity,
                                      height: 52,
                                      child: ElevatedButton.icon(
                                        onPressed: () async {
                                          final msg =
                                              await Navigator.push<String>(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => LombaFormPage(
                                                  existingLomba: l),
                                            ),
                                          );
                                          if (msg != null) showSnack(msg);
                                          if (context.mounted) {
                                            await d.load(refresh: true);
                                            if (context.mounted) {
                                              context
                                                  .read<LombaListState>()
                                                  .load(refresh: true);
                                            }
                                          }
                                        },
                                        icon: const Icon(Icons.edit_outlined,
                                            size: 18),
                                        label: const Text(
                                          'EDIT COMPETITION',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            letterSpacing: 0.4,
                                          ),
                                        ),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              const Color(0xFFF4A938),
                                          foregroundColor: Colors.black,
                                          elevation: 0,
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(30),
                                          ),
                                        ),
                                      ),
                                    )
                                  else ...[
                                    // Setelah deadline -> Daftar Participant + Upload Certificate
                                    const Text(
                                      'Participant',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.black54,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    if (_participants == null)
                                      const Padding(
                                        padding:
                                            EdgeInsets.symmetric(vertical: 16),
                                        child: Center(
                                            child: CircularProgressIndicator()),
                                      )
                                    else if (_participants!.isEmpty)
                                      const Padding(
                                        padding:
                                            EdgeInsets.symmetric(vertical: 12),
                                        child: Text(
                                          'Belum ada peserta terdaftar.',
                                          style: TextStyle(
                                              fontSize: 13.5,
                                              color: Colors.black54),
                                        ),
                                      )
                                    else ...[
                                      for (final p in _participants!)
                                        _buildParticipantRow(p),
                                      const SizedBox(height: 18),
                                      SizedBox(
                                        width: double.infinity,
                                        height: 52,
                                        child: ElevatedButton.icon(
                                          onPressed: _publishingCerts
                                              ? null
                                              : () => _publishCertificates(
                                                  repo, l.id),
                                          icon: const Icon(
                                              Icons.publish_rounded,
                                              size: 19),
                                          label: _publishingCerts
                                              ? const SizedBox(
                                                  height: 20,
                                                  width: 20,
                                                  child:
                                                      CircularProgressIndicator(
                                                          strokeWidth: 2,
                                                          color:
                                                              Colors.black87))
                                              : const Text(
                                                  'PUBLISH CERTIFICATES',
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w600,
                                                    letterSpacing: 0.4,
                                                  ),
                                                ),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                const Color(0xFFF4A938),
                                            foregroundColor: Colors.black,
                                            elevation: 0,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(30),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ] else ...[
                                  // 3B. TAMPILAN PESERTA / PENGUNJUNG (!isOwner)

                                  // Tampilkan kolom Certificate HANYA jika sudah dikirimi sertifikat
                                  if (hasCertificate) ...[
                                    const Text(
                                      'Certificate',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.black54,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 14, vertical: 10),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                            color: Colors.black38, width: 0.9),
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 32,
                                            height: 32,
                                            decoration: const BoxDecoration(
                                              color: Color(0xFFD9D9D9),
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Text(
                                              l.pemostingNama ??
                                                  l.penyelenggara,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w500,
                                                color: Colors.black87,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          const Text(
                                            'Certificate:',
                                            style: TextStyle(
                                              fontSize: 12.5,
                                              color: Colors.black87,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          ElevatedButton.icon(
                                            onPressed: () =>
                                                _downloadCertificate(
                                                    myPendaftaran
                                                        .sertifikatUrl!),
                                            icon: const Icon(
                                                Icons.download_rounded,
                                                size: 16),
                                            label: const Text(
                                              'Download',
                                              style: TextStyle(
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor:
                                                  const Color(0xFFF4A938),
                                              foregroundColor: Colors.black87,
                                              elevation: 0,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      horizontal: 14,
                                                      vertical: 9),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 18),
                                  ],

                                  // Input catatan & tombol daftar (hanya tampil jika belum terdaftar & bukan setelah tutup dengan sertifikat)
                                  if (!registered &&
                                      !pending &&
                                      canRegister) ...[
                                    TextField(
                                      controller: _catatan,
                                      enabled: enabled && isLoggedIn,
                                      maxLength: 500,
                                      decoration: InputDecoration(
                                        hintText: 'Note / Team Name (optional)',
                                        hintStyle: const TextStyle(
                                            color: Colors.black45,
                                            fontSize: 13.5),
                                        errorText: d.catatanError,
                                        counterText: '',
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                                horizontal: 20, vertical: 14),
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(30),
                                          borderSide: const BorderSide(
                                              color: Colors.black54, width: 1),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(30),
                                          borderSide: const BorderSide(
                                              color: Colors.black, width: 1.4),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                  ],

                                  if (!hasCertificate)
                                    SizedBox(
                                      width: double.infinity,
                                      height: 52,
                                      child: ElevatedButton(
                                        onPressed: enabled
                                            ? () async {
                                                if (!isLoggedIn) {
                                                  await Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                        builder: (_) =>
                                                            const LoginPage()),
                                                  );
                                                  return;
                                                }
                                                final msg = await d
                                                    .daftar(_catatan.text);
                                                showSnack(msg);
                                              }
                                            : null,
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor:
                                              const Color(0xFFF4A938),
                                          foregroundColor: Colors.black,
                                          disabledBackgroundColor:
                                              const Color(0xFFE0E0E0),
                                          disabledForegroundColor:
                                              Colors.black45,
                                          elevation: 0,
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(30),
                                          ),
                                        ),
                                        child: d.submitting
                                            ? const SizedBox(
                                                height: 20,
                                                width: 20,
                                                child:
                                                    CircularProgressIndicator(
                                                        strokeWidth: 2,
                                                        color: Colors.black87))
                                            : Text(
                                                buttonLabel,
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w600,
                                                  letterSpacing: 0.4,
                                                ),
                                              ),
                                      ),
                                    ),

                                  if (canCancel) ...[
                                    const SizedBox(height: 12),
                                    SizedBox(
                                      width: double.infinity,
                                      height: 48,
                                      child: OutlinedButton(
                                        onPressed: isCancelling
                                            ? null
                                            : () => _konfirmasiBatal(
                                                context,
                                                pendState,
                                                d,
                                                activePendaftaran),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: Colors.red,
                                          side: const BorderSide(
                                              color: Colors.red),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(30),
                                          ),
                                        ),
                                        child: isCancelling
                                            ? const SizedBox(
                                                height: 18,
                                                width: 18,
                                                child:
                                                    CircularProgressIndicator(
                                                        strokeWidth: 2))
                                            : const Text(
                                                'CANCEL REGISTRATION',
                                                style: TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                      ),
                                    ),
                                  ],
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Baris kapsul peserta untuk upload sertifikat (sesuai mockup kedua).
  Widget _buildParticipantRow(Pendaftaran p) {
    final pickedFile = _pickedCertFiles[p.id];
    final alreadySent = p.punyaSertifikat;
    final name = p.pesertaNama ?? 'Peserta #${p.id}';

    String btnText = 'Upload';
    if (pickedFile != null) {
      btnText = 'Ready';
    } else if (alreadySent) {
      btnText = 'Uploaded';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.black38, width: 0.9),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              color: Color(0xFFD9D9D9),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
                if (pickedFile != null)
                  Text(
                    pickedFile.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11, color: Colors.black54),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Text(
            'Certificate:',
            style: TextStyle(fontSize: 12.5, color: Colors.black87),
          ),
          const SizedBox(width: 8),
          OutlinedButton.icon(
            onPressed:
                _publishingCerts ? null : () => _pickCertificateFor(p.id),
            icon: Icon(
              pickedFile != null
                  ? Icons.check_circle_outline
                  : (alreadySent
                      ? Icons.verified_outlined
                      : Icons.upload_rounded),
              size: 15,
              color: pickedFile != null
                  ? const Color(0xFFE89B2D)
                  : Colors.black54,
            ),
            label: Text(
              btnText,
              style: TextStyle(
                fontSize: 12,
                color: pickedFile != null ? Colors.black : Colors.black54,
                fontWeight:
                    pickedFile != null ? FontWeight.w600 : FontWeight.w400,
              ),
            ),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              side: BorderSide(
                color: pickedFile != null
                    ? const Color(0xFFE89B2D)
                    : Colors.black38,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ],
      ),
    );
  }
}