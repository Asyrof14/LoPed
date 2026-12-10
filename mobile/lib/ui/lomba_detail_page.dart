import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/lomba.dart';
import '../repository/lomba_repository.dart';
import '../state/auth_state.dart';
import '../state/lomba_detail_state.dart';
import '../state/lomba_list_state.dart';
import '../state/pendaftaran_list_state.dart';
import '../state/sync_state.dart';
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

  @override
  void dispose() {
    _catatan.dispose();
    super.dispose();
  }

  bool _isOutsideSchedule(Lomba l) {
    final now = DateTime.now();
    final buka = DateTime.tryParse(l.tanggalBuka.replaceFirst(' ', 'T'));
    final tutup = DateTime.tryParse(l.tanggalTutup.replaceFirst(' ', 'T'));

    if (buka != null && now.isBefore(buka)) {
      return true; // Belum masuk jam buka
    }
    if (tutup != null && now.isAfter(tutup)) {
      return true; // Sudah melewati jam tutup
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final d = context.watch<LombaDetailState>();
    final repo = context.watch<LombaRepository>();
    final me = context.watch<AuthState>().userId;

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Lomba')),
      body: UiStateView<Lomba>(
        state: d.state,
        onRefresh: () => d.load(refresh: true),
        onData: (l) {
          final isOwner = l.pemostingId != null && l.pemostingId == me;
          final registered = repo.isRegistered(l.id);
          final pending = repo.hasPendingDaftar(l.id);
          final full = l.sisaKuota != null && l.sisaKuota! <= 0;
          final closed = l.status != 'terbit' || _isOutsideSchedule(l);

          String label = 'Daftar';
          if (registered) {
            label = 'Sudah terdaftar';
          } else if (pending) {
            label = 'Menunggu sinkron';
          } else if (closed) {
            label = 'Pendaftaran ditutup';
          } else if (full) {
            label = 'Kuota penuh';
          }

          final canRegister = !(registered || pending || closed || full);
          final enabled = canRegister && !d.submitting;

          return ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              if (l.gambar.isNotEmpty) ...[
                SizedBox(
                  height: 220,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: l.gambar.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 10),
                    itemBuilder: (_, i) => ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        l.gambar[i],
                        height: 220,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 180,
                          color: Colors.grey.shade200,
                          child: const Icon(Icons.broken_image_outlined),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              Text(l.judul, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text('Penyelenggara: ${l.penyelenggara}'),
              if (l.pemostingNama != null) Text('Diposting oleh: ${l.pemostingNama}'),
              const SizedBox(height: 12),
              Text('Kategori: ${l.kategori}'),
              Text('Buka: ${l.tanggalBuka}   Tutup: ${l.tanggalTutup}'),
              Text(l.kuota == null
                  ? 'Kuota: tanpa batas'
                  : 'Kuota: ${l.kuota} (sisa ${l.sisaKuota})'),
              Text('Status: ${l.status}'),
              const SizedBox(height: 12),
              Text(l.deskripsi),
              const Divider(height: 32),
              if (isOwner)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        const Icon(Icons.campaign_outlined),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'Ini lomba yang kamu posting. Penyelenggara tidak '
                            'dapat mendaftar ke lomba sendiri.',
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else ...[
                TextField(
                  controller: _catatan,
                  enabled: enabled,
                  maxLength: 500,
                  decoration: InputDecoration(
                      labelText: 'Catatan (opsional)', errorText: d.catatanError),
                ),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: enabled
                      ? () async {
                          final msg = await d.daftar(_catatan.text);
                          showSnack(msg);
                        }
                      : null,
                  child: d.submitting
                      ? const SizedBox(
                          height: 18, width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : Text(label),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}