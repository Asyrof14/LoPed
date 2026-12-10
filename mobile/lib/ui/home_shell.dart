import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/lomba.dart';
import '../models/ui_state.dart';
import '../state/auth_state.dart';
import '../state/lomba_list_state.dart';
import '../state/notifikasi_state.dart';
import '../state/pendaftaran_list_state.dart';
import '../state/sync_state.dart';
import 'lomba_form_page.dart';
import 'lomba_tab.dart';
import 'notifikasi_popover.dart';
import 'pendaftaran_tab.dart';

/// Tiga tab dengan fungsi berbeda:
/// 0 Cari Lomba      = lomba orang lain, untuk didaftari
/// 1 Lomba Saya      = lomba yang saya posting (sebagai penyelenggara)
/// 2 Pendaftaran Saya = lomba yang saya ikuti
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _tab = 0;
  static const _titles = ['Cari Lomba', 'Lomba Saya', 'Pendaftaran Saya'];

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
    final notif = context.watch<NotifikasiState>();
    final s = list.state;
    final offline = s is UiData<List<Lomba>> && s.fromCache;

    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_tab]),
        actions: [
          IconButton(
            tooltip: 'Notifikasi',
            icon: Badge.count(
              count: notif.unreadCount,
              isLabelVisible: notif.unreadCount > 0,
              child: const Icon(Icons.notifications_outlined),
            ),
            onPressed: () => showNotifikasiPopover(context),
          ),
          IconButton(
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<AuthState>().logout(),
          ),
        ],
      ),
      floatingActionButton: _tab == 1
          ? FloatingActionButton.extended(
              icon: const Icon(Icons.add),
              label: const Text('Buat lomba'),
              onPressed: () async {
                final msg = await Navigator.push<String>(context,
                    MaterialPageRoute(builder: (_) => const LombaFormPage()));
                if (msg != null) showSnack(msg);
                if (mounted) list.load(refresh: true);
              },
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.search), label: 'Cari Lomba'),
          NavigationDestination(
              icon: Icon(Icons.campaign_outlined), label: 'Lomba Saya'),
          NavigationDestination(
              icon: Icon(Icons.how_to_reg_outlined), label: 'Pendaftaran'),
        ],
      ),
      body: Column(
        children: [
          if (offline)
            const _Banner('Mode offline: menampilkan data tersimpan.', Colors.orange),
          if (sync.pending > 0)
            _Banner(
              '${sync.pending} operasi menunggu sinkron',
              Colors.blue,
              action: sync.syncing
                  ? const SizedBox(
                      height: 16, width: 16,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : TextButton(
                      onPressed: sync.syncNow, child: const Text('Sinkronkan')),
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
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        child: Row(
          children: [
            Expanded(child: Text(text)),
            if (action != null) action!,
          ],
        ),
      );
}
