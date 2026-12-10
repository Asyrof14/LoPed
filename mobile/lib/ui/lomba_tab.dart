import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/lomba.dart';
import '../models/ui_state.dart';
import '../state/auth_state.dart';
import '../state/lomba_list_state.dart';
import '../state/sync_state.dart';
import 'login_page.dart';
import 'lomba_detail_page.dart';
import 'lomba_form_page.dart';
import 'loped_widgets.dart';

enum LombaMode { cari, saya }

class LombaTab extends StatefulWidget {
  const LombaTab({super.key, required this.mode});
  final LombaMode mode;

  @override
  State<LombaTab> createState() => _LombaTabState();
}

class _LombaTabState extends State<LombaTab> {
  final _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<Lomba> _filterItems(List<Lomba> source, int? me) {
    final isCari = widget.mode == LombaMode.cari;
    final q = _query.trim().toLowerCase();

    return source.where((l) {
      final matchOwner = isCari
          ? (l.pemostingId != me && l.status == 'terbit')
          : (me != null && l.pemostingId == me);
      if (!matchOwner) return false;
      if (q.isEmpty) return true;
      return l.judul.toLowerCase().contains(q) ||
          l.penyelenggara.toLowerCase().contains(q) ||
          l.kategori.toLowerCase().contains(q);
    }).toList();
  }

  Future<void> _onCreateTap(BuildContext context, bool isLoggedIn) async {
    if (!isLoggedIn) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
      return;
    }
    final list = context.read<LombaListState>();
    final msg = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const LombaFormPage()),
    );
    if (msg != null) showSnack(msg);
    if (mounted) list.load(refresh: true);
  }

  @override
  Widget build(BuildContext context) {
    final list = context.watch<LombaListState>();
    final auth = context.watch<AuthState>();
    final isLoggedIn = auth.status == AuthStatus.loggedIn;
    final me = isLoggedIn ? auth.userId : null;
    final isCari = widget.mode == LombaMode.cari;
    final state = list.state;

    return RefreshIndicator(
      onRefresh: () async {
        await context.read<SyncState>().syncNow();
        if (mounted) await list.load(refresh: true);
      },
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          // 1. Bagian Header yang akan ikut tergulung ke atas saat di-scroll
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
              child: isCari
                  ? _buildExploreHeader()
                  : _buildMyCompHeader(context, isLoggedIn),
            ),
          ),

          // 2. Search Bar yang mentok (pinned) persis di bawah LOPED Top Bar
          SliverPersistentHeader(
            pinned: true,
            delegate: StickySearchDelegate(
              controller: _searchCtrl,
              onChanged: (val) => setState(() => _query = val),
            ),
          ),

          // 3. Daftar Kartu Lomba
          ...switch (state) {
            UiLoading<List<Lomba>>() => [
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: CircularProgressIndicator()),
                ),
              ],
            UiError<List<Lomba>>(:final message) => [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: !isLoggedIn
                          ? Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Text(
                                  'Masuk untuk menjelajahi dan mendaftar lomba di LoPed.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      fontSize: 14, color: Colors.black54),
                                ),
                                const SizedBox(height: 14),
                                ElevatedButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (_) => const LoginPage()),
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFF4A938),
                                    foregroundColor: Colors.black,
                                    elevation: 0,
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 24, vertical: 12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(24),
                                    ),
                                  ),
                                  child: const Text(
                                    'Sign In',
                                    style:
                                        TextStyle(fontWeight: FontWeight.w600),
                                  ),
                                ),
                              ],
                            )
                          : Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(message, textAlign: TextAlign.center),
                                const SizedBox(height: 8),
                                OutlinedButton(
                                  onPressed: () => list.load(refresh: true),
                                  child: const Text('Coba lagi'),
                                ),
                              ],
                            ),
                    ),
                  ),
                ),
              ],
            UiEmpty<List<Lomba>>() => [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Text(
                        isCari
                            ? 'Belum ada lomba tersedia.'
                            : 'Kamu belum membuat lomba.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.black54),
                      ),
                    ),
                  ),
                ),
              ],
            UiData<List<Lomba>>(:final data) => () {
                final items = _filterItems(data, me);
                if (items.isEmpty) {
                  return [
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            !isCari && !isLoggedIn
                                ? 'Silakan masuk terlebih dahulu untuk melihat dan membuat lombamu.'
                                : (_query.isNotEmpty
                                    ? 'Lomba "$_query" tidak ditemukan.'
                                    : (isCari
                                        ? 'Belum ada lomba dari penyelenggara lain.'
                                        : 'Kamu belum memposting lomba.')),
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
                        final l = items[index];
                        return CompetitionFeedCard(
                          lomba: l,
                          badgeText: isCari ? null : l.status.toUpperCase(),
                          onTap: () => openLombaDetail(context, l.id),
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

  Widget _buildExploreHeader() {
    const accent = Color(0xFFF4A938);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: const TextSpan(
            style: TextStyle(
              fontSize: 40,
              fontWeight: FontWeight.w600,
              height: 1.08,
              color: Colors.black,
            ),
            children: [
              TextSpan(text: 'Lo', style: TextStyle(color: accent)),
              TextSpan(text: 'mba\n'),
              TextSpan(text: 'Ped', style: TextStyle(color: accent)),
              TextSpan(text: 'ia'),
            ],
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Search and WIN your Competition',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w400,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildMyCompHeader(BuildContext context, bool isLoggedIn) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'My Own\nCompetition',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w500,
            height: 1.15,
            color: Colors.black,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'This is your Own Competition page',
          style: TextStyle(
            fontSize: 12,
            color: Colors.black54,
          ),
        ),
        const SizedBox(height: 14),
        ElevatedButton(
          onPressed: () => _onCreateTap(context, isLoggedIn),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFF4A938),
            foregroundColor: Colors.black87,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          child: const Text(
            '+ Create New Competition',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }
}