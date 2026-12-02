import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/lomba.dart';
import '../models/ui_state.dart';
import '../state/auth_state.dart';
import '../state/lomba_list_state.dart';
import '../state/sync_state.dart';
import 'lomba_detail_page.dart';
import 'ui_state_view.dart';

enum LombaMode { cari, saya }

class LombaTab extends StatelessWidget {
  const LombaTab({super.key, required this.mode});
  final LombaMode mode;

  UiState<List<Lomba>> _filter(UiState<List<Lomba>> s, int? me) {
    if (s is UiData<List<Lomba>>) {
      final f = s.data.where((l) => mode == LombaMode.cari
          ? (l.pemostingId != me && l.status == 'terbit')
          : l.pemostingId == me).toList();
      return f.isEmpty
          ? const UiEmpty()
          : UiData(f, fromCache: s.fromCache);
    }
    return s;
  }

  @override
  Widget build(BuildContext context) {
    final list = context.watch<LombaListState>();
    final me = context.watch<AuthState>().userId;
    final cari = mode == LombaMode.cari;

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Text(
            cari
                ? 'Lomba dari penyelenggara lain yang bisa kamu ikuti.'
                : 'Lomba yang kamu posting sebagai penyelenggara.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
        Expanded(
          child: UiStateView<List<Lomba>>(
            state: _filter(list.state, me),
            onRefresh: () async {
              await context.read<SyncState>().syncNow();
              if (context.mounted) await list.load(refresh: true);
            },
            emptyText: cari
                ? 'Belum ada lomba dari penyelenggara lain.'
                : 'Kamu belum memposting lomba. Tekan "Buat lomba".',
            onData: (items) => ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: items.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final l = items[i];
                return ListTile(
                  title: Text(l.judul),
                  isThreeLine: true,
                  subtitle: Text(cari
                      ? 'oleh ${l.pemostingNama ?? l.penyelenggara}\n'
                          '${l.kategori}, tutup ${l.tanggalTutup}'
                      : '${l.penyelenggara}\n'
                          '${l.kategori}, tutup ${l.tanggalTutup}'),
                  trailing: cari
                      ? Text(l.sisaKuota == null
                          ? 'Tanpa batas'
                          : 'Sisa ${l.sisaKuota}')
                      : Chip(label: Text(_statusLabel(l.status))),
                  onTap: () => openLombaDetail(context, l.id),
                );
              },
            ),
          ),
        ),
      ],
    );
  }

  static String _statusLabel(String s) => switch (s) {
        'draft' => 'Draft',
        'terbit' => 'Terbit',
        'ditutup' => 'Ditutup',
        _ => s,
      };
}
