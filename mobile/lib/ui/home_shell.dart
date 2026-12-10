import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/lomba.dart';
import '../models/ui_state.dart';
import '../state/lomba_list_state.dart';
import '../state/notifikasi_state.dart';
import '../state/pendaftaran_list_state.dart';
import '../state/sync_state.dart';
import 'lomba_tab.dart';
import 'loped_widgets.dart';
import 'pendaftaran_tab.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.read<PendaftaranListState>().load();
      context.read<NotifikasiState>().load();
      await context.read<LombaListState>().load();
      if (mounted) context.read<SyncState>().syncNow();
    });
  }

  @override
  Widget build(BuildContext context) {
    final list = context.watch<LombaListState>();
    final sync = context.watch<SyncState>();
    final s = list.state;
    final offline = s is UiData<List<Lomba>> && s.fromCache;

    return Scaffold(
      backgroundColor: Colors.white,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Color(0xFFE0E0E0),
          border: Border(top: BorderSide(color: Color(0xFFD0D0D0), width: 0.5)),
        ),
        child: BottomNavigationBar(
          currentIndex: _tab,
          onTap: (i) => setState(() => _tab = i),
          backgroundColor: const Color(0xFFE0E0E0),
          elevation: 0,
          selectedItemColor: Colors.black,
          unselectedItemColor: Colors.black54,
          selectedFontSize: 11,
          unselectedFontSize: 11,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.explore_outlined),
              activeIcon: Icon(Icons.explore),
              label: 'Explore',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'My Competition',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.history),
              activeIcon: Icon(Icons.history),
              label: 'History',
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            LopedTopBar(
              onSelectMyCompetition: () => setState(() => _tab = 1),
            ),
            if (offline)
              const _Banner(
                  'Mode offline: menampilkan data tersimpan.', Colors.orange),
            if (sync.pending > 0)
              _Banner(
                '${sync.pending} operasi menunggu sinkron',
                Colors.blue,
                action: sync.syncing
                    ? const SizedBox(
                        height: 16,
                        width: 16,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : TextButton(
                        onPressed: sync.syncNow,
                        child: const Text('Sinkronkan')),
              ),
            Expanded(
              child: switch (_tab) {
                0 => const LombaTab(mode: LombaMode.cari),
                1 => const LombaTab(mode: LombaMode.saya),
                _ => const PendaftaranTab(),
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner(this.text, this.color, {this.action});
  final String text;
  final Color color;
  final Widget? action;
  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        color: color.withValues(alpha: 0.15),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
        child: Row(
          children: [
            Expanded(child: Text(text, style: const TextStyle(fontSize: 12))),
            if (action != null) action!,
          ],
        ),
      );
}