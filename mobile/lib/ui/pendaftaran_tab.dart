import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/pendaftaran.dart';
import '../state/lomba_list_state.dart';
import '../state/pendaftaran_list_state.dart';
import '../state/sync_state.dart';
import 'lomba_detail_page.dart';
import 'ui_state_view.dart';

class PendaftaranTab extends StatelessWidget {
  const PendaftaranTab({super.key});

  /// Hanya bisa dibatalkan jika status masih 'terdaftar', lomba masih 'terbit',
  /// dan tanggal hari ini (kalender asli) belum melewati tanggal_tutup.
  bool _bisaDibatalkan(Pendaftaran p) {
    if (!p.aktif || p.lomba.status != 'terbit') return false;
    final tutup = DateTime.tryParse(p.lomba.tanggalTutup);
    if (tutup == null) return true;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final batas = DateTime(tutup.year, tutup.month, tutup.day);
    return !today.isAfter(batas);
  }

  Future<void> _konfirmasiBatal(
    BuildContext context,
    PendaftaranListState st,
    Pendaftaran p,
  ) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Batalkan Pendaftaran?'),
        content: Text(
          'Kamu yakin ingin membatalkan pendaftaran pada lomba "${p.lomba.judul}"?',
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
    final msg = await st.batalkan(p);
    showSnack(msg);
    if (context.mounted) {
      // Muat ulang daftar lomba agar sisa kuota di tab Cari Lomba ikut terbarui
      context.read<LombaListState>().load(refresh: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final st = context.watch<PendaftaranListState>();
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Text('Lomba yang kamu daftari sebagai peserta.',
              style: Theme.of(context).textTheme.bodySmall),
        ),
        Expanded(
          child: UiStateView<List<Pendaftaran>>(
            state: st.state,
            onRefresh: () async {
              await context.read<SyncState>().syncNow();
              if (context.mounted) await st.load(refresh: true);
            },
            emptyText:
                'Kamu belum mendaftar lomba apa pun. Buka tab Cari Lomba.',
            onData: (items) => ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: items.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final p = items[i];
                final tgl = p.tanggalDaftar.length >= 10
                    ? p.tanggalDaftar.substring(0, 10)
                    : p.tanggalDaftar;
                final bisaBatal = _bisaDibatalkan(p);
                final sedangProses = st.cancellingIds.contains(p.id);

                return ListTile(
                  title: Text(p.lomba.judul),
                  isThreeLine: true,
                  subtitle: Text(
                      'oleh ${p.lomba.pemostingNama ?? p.lomba.penyelenggara}\n'
                      'Daftar $tgl, lomba tutup ${p.lomba.tanggalTutup}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Chip(label: Text(p.aktif ? 'Terdaftar' : 'Dibatalkan')),
                      if (bisaBatal) ...[
                        const SizedBox(width: 8),
                        sedangProses
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              )
                            : OutlinedButton(
                                onPressed: () =>
                                    _konfirmasiBatal(context, st, p),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.red,
                                  side: const BorderSide(color: Colors.red),
                                ),
                                child: const Text('Batalkan'),
                              ),
                      ],
                    ],
                  ),
                  onTap: () => openLombaDetail(context, p.lomba.id),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}