import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/pendaftaran.dart';
import '../models/ui_state.dart';
import '../state/auth_state.dart';
import '../state/pendaftaran_list_state.dart';
import '../state/sync_state.dart';
import 'lomba_detail_page.dart';
import 'loped_widgets.dart';

class PendaftaranTab extends StatefulWidget {
  const PendaftaranTab({super.key});

  @override
  State<PendaftaranTab> createState() => _PendaftaranTabState();
}

class _PendaftaranTabState extends State<PendaftaranTab> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<Pendaftaran> _filterItems(List<Pendaftaran> source) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return source;
    return source.where((p) {
      return p.lomba.judul.toLowerCase().contains(q) ||
          p.lomba.penyelenggara.toLowerCase().contains(q) ||
          p.lomba.kategori.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final st = context.watch<PendaftaranListState>();
    final isLoggedIn =
        context.watch<AuthState>().status == AuthStatus.loggedIn;

    return RefreshIndicator(
      onRefresh: () async {
        await context.read<SyncState>().syncNow();
        if (mounted) await st.load(refresh: true);
      },
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          // 1. Header History
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(20, 8, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'History',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w500,
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'This is your History page',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 2. Sticky Search Bar
          SliverPersistentHeader(
            pinned: true,
            delegate: StickySearchDelegate(
              controller: _searchCtrl,
              onChanged: (val) => setState(() => _query = val),
            ),
          ),

          // 3. Daftar Riwayat Pendaftaran
          if (!isLoggedIn)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Silakan masuk terlebih dahulu untuk melihat riwayat pendaftaranmu.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.black54),
                  ),
                ),
              ),
            )
          else
            ...switch (st.state) {
              UiLoading<List<Pendaftaran>>() => [
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ],
              UiError<List<Pendaftaran>>(:final message) => [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(message, textAlign: TextAlign.center),
                            const SizedBox(height: 8),
                            OutlinedButton(
                              onPressed: () => st.load(refresh: true),
                              child: const Text('Coba lagi'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              UiEmpty<List<Pendaftaran>>() => [
                  const SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.all(24),
                        child: Text(
                          'Kamu belum mendaftar lomba apa pun.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.black54),
                        ),
                      ),
                    ),
                  ),
                ],
              UiData<List<Pendaftaran>>(:final data) => () {
                  final items = _filterItems(data);
                  if (items.isEmpty) {
                    return [
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              'Riwayat "$_query" tidak ditemukan.',
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.black54),
                            ),
                          ),
                        ),
                      ),
                    ];
                  }
                  return [
                    SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final p = items[index];
                          return CompetitionFeedCard(
                            lomba: p.lomba,
                            badgeText: p.aktif ? 'Terdaftar' : 'Dibatalkan',
                            onTap: () => openLombaDetail(context, p.lomba.id),
                          );
                        },
                        childCount: items.length,
                      ),
                    ),
                  ];
                }(),
            },
        ],
      ),
    );
  }
}