import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../models/lomba.dart';
import '../repository/lomba_repository.dart';
import '../state/lomba_form_state.dart';
import 'loped_widgets.dart';

class LombaFormPage extends StatelessWidget {
  const LombaFormPage({super.key, this.existingLomba});
  final Lomba? existingLomba;

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider(
        create: (c) => LombaFormState(c.read<LombaRepository>())..loadKategori(),
        child: _FormBody(existingLomba: existingLomba),
      );
}

class _FormBody extends StatefulWidget {
  const _FormBody({this.existingLomba});
  final Lomba? existingLomba;

  @override
  State<_FormBody> createState() => _FormBodyState();
}

class _FormBodyState extends State<_FormBody> {
  final _judul = TextEditingController();
  final _deskripsi = TextEditingController();
  final _buka = TextEditingController();
  final _tutup = TextEditingController();
  final _kuota = TextEditingController();
  final _picker = ImagePicker();

  int? _kategoriId;
  String? _kategoriNama;
  String? _localQuotaError;
  final List<_PosterItem> _posters = [];

  bool get _isEdit => widget.existingLomba != null;

  /// True jika mode edit dan waktu sekarang sudah melewati tanggal_buka.
  bool get _isAlreadyOpen {
    if (!_isEdit) return false;
    final buka = DateTime.tryParse(
        widget.existingLomba!.tanggalBuka.replaceFirst(' ', 'T'));
    if (buka == null) return false;
    return !DateTime.now().isBefore(buka);
  }

  @override
  void initState() {
    super.initState();
    final l = widget.existingLomba;
    if (l != null) {
      _judul.text = l.judul;
      _deskripsi.text = l.deskripsi;
      _buka.text = l.tanggalBuka;
      _tutup.text = l.tanggalTutup;
      if (l.kuota != null) _kuota.text = '${l.kuota}';
      _kategoriNama = l.kategori;
      for (final url in l.gambar) {
        _posters.add(_PosterItem.url(url));
      }
    }
  }

  @override
  void dispose() {
    for (final c in [_judul, _deskripsi, _buka, _tutup, _kuota]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _pickImages() async {
    if (_posters.length >= 5) return;
    final picked = await _picker.pickMultiImage(imageQuality: 80);
    if (picked.isEmpty) return;

    final sisaSlot = 5 - _posters.length;
    final diambil = picked.take(sisaSlot).toList();
    final bytesList = await Future.wait(diambil.map((f) => f.readAsBytes()));

    setState(() {
      for (var i = 0; i < diambil.length; i++) {
        _posters.add(_PosterItem.file(diambil[i], bytesList[i]));
      }
    });
  }

  void _removePoster(int index) {
    setState(() => _posters.removeAt(index));
  }

  Future<void> _pickCategory(List<Kategori> list) async {
    if (list.isEmpty) return;
    final selected = await showModalBottomSheet<Kategori>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.black26,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const Text(
                'Select Category',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 10),
              for (final k in list)
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  title: Text(
                    k.nama,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight:
                          (_kategoriId == k.id || _kategoriNama == k.nama)
                              ? FontWeight.w600
                              : FontWeight.w400,
                      color: Colors.black87,
                    ),
                  ),
                  trailing: (_kategoriId == k.id || _kategoriNama == k.nama)
                      ? const Icon(Icons.check_circle,
                          color: Color(0xFFF4A938))
                      : null,
                  onTap: () => Navigator.pop(ctx, k),
                ),
            ],
          ),
        ),
      ),
    );

    if (selected != null) {
      setState(() {
        _kategoriId = selected.id;
        _kategoriNama = selected.nama;
      });
    }
  }

  Future<void> _pickDateTime(TextEditingController c) async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 3),
    );
    if (d == null || !mounted) return;

    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(now),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (t == null) return;

    final dt = DateTime(d.year, d.month, d.day, t.hour, t.minute);
    final yyyy = dt.year.toString().padLeft(4, '0');
    final mm = dt.month.toString().padLeft(2, '0');
    final dd = dt.day.toString().padLeft(2, '0');
    final hh = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');

    c.text = '$yyyy-$mm-$dd $hh:$min';
  }

  Future<void> _submit(List<Kategori> kategoriList) async {
    setState(() => _localQuotaError = null);

    final kuotaText = _kuota.text.trim();
    final parsedKuota = kuotaText.isEmpty ? null : int.tryParse(kuotaText);

    // Validasi aturan kuota saat lomba sudah berjalan (_isAlreadyOpen)
    if (_isEdit && _isAlreadyOpen) {
      final oldKuota = widget.existingLomba!.kuota;
      if (oldKuota == null && parsedKuota != null) {
        setState(() => _localQuotaError =
            'Kuota sebelumnya Unlimited, tidak dapat diubah menjadi terbatas.');
        return;
      }
      if (oldKuota != null && parsedKuota != null && parsedKuota < oldKuota) {
        setState(() => _localQuotaError =
            'Kuota tidak boleh dikurangi (minimal $oldKuota atau kosongkan untuk Unlimited).');
        return;
      }
    }

    final form = context.read<LombaFormState>();
    var resolvedKategoriId = _kategoriId;
    if (resolvedKategoriId == null && _kategoriNama != null) {
      for (final k in kategoriList) {
        if (k.nama == _kategoriNama) {
          resolvedKategoriId = k.id;
          break;
        }
      }
    }

    final filesToUpload =
        _posters.where((p) => p.file != null).map((p) => p.file!).toList();
    final existingUrls =
        _posters.where((p) => p.url != null).map((p) => p.url!).toList();

    final outcome = await form.submit(
      {
        'judul': _judul.text,
        'deskripsi': _deskripsi.text,
        'kategori_id': resolvedKategoriId,
        'tanggal_buka': _buka.text,
        'tanggal_tutup': _tutup.text,
        'kuota': kuotaText.isEmpty ? null : (parsedKuota ?? kuotaText),
        'status': widget.existingLomba?.status ?? 'terbit',
        'gambar': existingUrls,
      },
      images: filesToUpload,
      lombaId: widget.existingLomba?.id,
    );
    if (outcome == null || !mounted) return;
    Navigator.pop(
      context,
      outcome == WriteOutcome.done
          ? (_isEdit ? 'Lomba berhasil diperbarui.' : 'Lomba berhasil dibuat.')
          : 'Sedang offline. Perubahan masuk antrean dan dikirim saat online.',
    );
  }

  InputDecoration _pillDecoration(
    String hint, {
    String? errorText,
    Widget? suffixIcon,
    bool disabled = false,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.black45, fontSize: 14),
      errorText: errorText,
      suffixIcon: suffixIcon,
      filled: disabled,
      fillColor: disabled ? const Color(0xFFF2F2F2) : null,
      contentPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 15),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: BorderSide(
          color: disabled ? Colors.black26 : Colors.black54,
          width: 1,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: BorderSide(
          color: disabled ? Colors.black26 : Colors.black,
          width: disabled ? 1 : 1.4,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: const BorderSide(color: Colors.red, width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(30),
        borderSide: const BorderSide(color: Colors.red, width: 1.4),
      ),
    );
  }

  Widget _fieldLabel(String text, {String? note}) => Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 6),
        child: Row(
          children: [
            Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
            if (note != null) ...[
              const SizedBox(width: 6),
              Text(
                note,
                style: const TextStyle(fontSize: 11.5, color: Colors.black45),
              ),
            ],
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final f = context.watch<LombaFormState>();
    final e = f.fieldErrors;
    final kategoriCtrl = TextEditingController(text: _kategoriNama ?? '');
    final lockOpen = _isAlreadyOpen;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            const LopedTopBar(),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(22, 4, 22, 32),
                    children: [
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          Align(
                            alignment: Alignment.centerLeft,
                            child: IconButton(
                              onPressed: () => Navigator.pop(context),
                              icon: const Icon(Icons.arrow_back_ios_new_rounded,
                                  size: 20, color: Colors.black87),
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(),
                            ),
                          ),
                          Text(
                            _isEdit
                                ? 'Edit\nCompetition'
                                : 'Create New\nCompetition',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w500,
                              height: 1.2,
                              color: Colors.black,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),

                      _fieldLabel('Title'),
                      TextField(
                        controller: _judul,
                        decoration:
                            _pillDecoration('Title', errorText: e['judul']),
                      ),
                      const SizedBox(height: 16),

                      _fieldLabel('Description'),
                      TextField(
                        controller: _deskripsi,
                        minLines: 1,
                        maxLines: 4,
                        decoration: _pillDecoration('Description',
                            errorText: e['deskripsi']),
                      ),
                      const SizedBox(height: 16),

                      _fieldLabel('Category'),
                      TextField(
                        controller: kategoriCtrl,
                        readOnly: true,
                        onTap: () => _pickCategory(f.kategori),
                        decoration: _pillDecoration(
                          'Category',
                          errorText: e['kategori_id'] ?? f.kategoriError,
                          suffixIcon: const Padding(
                            padding: EdgeInsets.only(right: 12),
                            child: Icon(Icons.keyboard_arrow_down_rounded,
                                color: Colors.black54),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      _fieldLabel('Open',
                          note: lockOpen ? '(Locked - already opened)' : null),
                      TextField(
                        controller: _buka,
                        readOnly: true,
                        onTap: lockOpen ? null : () => _pickDateTime(_buka),
                        style: TextStyle(
                          color: lockOpen ? Colors.black45 : Colors.black87,
                        ),
                        decoration: _pillDecoration(
                          'Select Date',
                          errorText: e['tanggal_buka'],
                          disabled: lockOpen,
                          suffixIcon: lockOpen
                              ? const Padding(
                                  padding: EdgeInsets.only(right: 14),
                                  child: Icon(Icons.lock_outline_rounded,
                                      size: 18, color: Colors.black38),
                                )
                              : null,
                        ),
                      ),
                      const SizedBox(height: 16),

                      _fieldLabel('Close'),
                      TextField(
                        controller: _tutup,
                        readOnly: true,
                        onTap: () => _pickDateTime(_tutup),
                        decoration: _pillDecoration('Select Date',
                            errorText: e['tanggal_tutup']),
                      ),
                      const SizedBox(height: 16),

                      _fieldLabel(
                        'Quota',
                        note: lockOpen
                            ? '(Increase only or blank for unlimited)'
                            : null,
                      ),
                      TextField(
                        controller: _kuota,
                        keyboardType: TextInputType.number,
                        decoration: _pillDecoration(
                          'Quota (blank if unlimited)',
                          errorText: _localQuotaError ?? e['kuota'],
                        ),
                      ),
                      const SizedBox(height: 18),

                      // Full Upload Lokal (tanpa input URL)
                      _fieldLabel('Posters (${_posters.length}/5)'),
                      InkWell(
                        onTap: (f.submitting || _posters.length >= 5)
                            ? null
                            : _pickImages,
                        borderRadius: BorderRadius.circular(30),
                        child: Container(
                          height: 52,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                              color: _posters.length >= 5
                                  ? Colors.black26
                                  : Colors.black54,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.add_photo_alternate_outlined,
                                size: 20,
                                color: _posters.length >= 5
                                    ? Colors.black38
                                    : Colors.black87,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                _posters.length >= 5
                                    ? 'Maximum 5 Posters Reached'
                                    : 'Upload Poster from Device',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                  color: _posters.length >= 5
                                      ? Colors.black38
                                      : Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      if (e['gambar'] != null || e['gambar.0'] != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 6, left: 6),
                          child: Text(e['gambar'] ?? e['gambar.0']!,
                              style: const TextStyle(
                                  color: Colors.red, fontSize: 12)),
                        ),

                      if (_posters.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 100,
                          child: ListView.separated(
                            scrollDirection: Axis.horizontal,
                            itemCount: _posters.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(width: 10),
                            itemBuilder: (_, i) {
                              final item = _posters[i];
                              return Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(14),
                                    child: Container(
                                      width: 140,
                                      height: 100,
                                      color: const Color(0xFFD9D9D9),
                                      child: item.bytes != null
                                          ? Image.memory(
                                              item.bytes!,
                                              fit: BoxFit.cover,
                                            )
                                          : Image.network(
                                              item.url!,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, __, ___) =>
                                                  const Icon(
                                                Icons.broken_image_outlined,
                                                color: Colors.black45,
                                              ),
                                            ),
                                    ),
                                  ),
                                  Positioned(
                                    top: 4,
                                    right: 4,
                                    child: GestureDetector(
                                      onTap: f.submitting
                                          ? null
                                          : () => _removePoster(i),
                                      child: Container(
                                        decoration: const BoxDecoration(
                                          color: Colors.black54,
                                          shape: BoxShape.circle,
                                        ),
                                        padding: const EdgeInsets.all(4),
                                        child: const Icon(Icons.close,
                                            size: 14, color: Colors.white),
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ],

                      if (f.generalError != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 14),
                          child: Text(f.generalError!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.red)),
                        ),

                      const SizedBox(height: 28),
                      SizedBox(
                        height: 52,
                        child: ElevatedButton(
                          onPressed:
                              f.submitting ? null : () => _submit(f.kategori),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFF4A938),
                            foregroundColor: Colors.black87,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          child: f.submitting
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2, color: Colors.black87))
                              : Text(
                                  _isEdit
                                      ? 'SAVE CHANGES'
                                      : '+ Create New Competition',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PosterItem {
  _PosterItem._({this.file, this.bytes, this.url});
  factory _PosterItem.file(XFile file, Uint8List bytes) =>
      _PosterItem._(file: file, bytes: bytes);
  factory _PosterItem.url(String url) => _PosterItem._(url: url);

  final XFile? file;
  final Uint8List? bytes;
  final String? url;
}