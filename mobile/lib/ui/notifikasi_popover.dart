import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/notifikasi.dart';
import '../state/notifikasi_state.dart';
import '../state/pendaftaran_list_state.dart';
import 'lomba_detail_page.dart';

Future<void> showNotifikasiPopover(BuildContext parentContext) async {
  final notifState = parentContext.read<NotifikasiState>();
  final pendState = parentContext.read<PendaftaranListState>();
  notifState.load(silent: notifState.items.isNotEmpty);

  await showGeneralDialog<void>(
    context: parentContext,
    barrierDismissible: true,
    barrierLabel: 'Tutup notifikasi',
    barrierColor: Colors.black26,
    transitionDuration: const Duration(milliseconds: 140),
    pageBuilder: (dialogContext, _, _) {
      return SafeArea(
        child: Align(
          alignment: Alignment.topRight,
          child: Padding(
            padding: const EdgeInsets.only(top: kToolbarHeight + 8, right: 12),
            child: Material(
              elevation: 8,
              color: const Color(0xFFEDEDED),
              borderRadius: BorderRadius.circular(14),
              clipBehavior: Clip.antiAlias,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 350,
                  maxHeight: 420,
                ),
                child: ChangeNotifierProvider.value(
                  value: notifState,
                  child: _NotifikasiPanel(
                    onTapItem: (item) {
                      Navigator.of(dialogContext).pop();
                      notifState.markAsRead(item.id);
                      pendState.load(refresh: true);
                      openLombaDetail(parentContext, item.lombaId);
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _NotifikasiPanel extends StatelessWidget {
  const _NotifikasiPanel({required this.onTapItem});
  final void Function(NotifikasiItem item) onTapItem;

  static Color _avatarColor(String name) {
    const palette = [
      Color(0xFFAE7171),
      Color(0xFF5D8A82),
      Color(0xFF7B7EA8),
      Color(0xFFB5865E),
    ];
    final code = name.isEmpty ? 0 : name.codeUnitAt(0);
    return palette[code % palette.length];
  }

  @override
  Widget build(BuildContext context) {
    final st = context.watch<NotifikasiState>();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 10, 10),
          child: Row(
            children: [
              const Text(
                'Notification',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              if (st.unreadCount > 0)
                TextButton(
                  onPressed: st.markAllAsRead,
                  child: const Text(
                    'Tandai dibaca',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
            ],
          ),
        ),
        const Divider(height: 1, thickness: 1, color: Color(0xFF9E9E9E)),
        if (st.loading && st.items.isEmpty)
          const Padding(
            padding: EdgeInsets.all(28),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (st.error != null && st.items.isEmpty)
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(st.error!, textAlign: TextAlign.center),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: st.load,
                  child: const Text('Coba lagi'),
                ),
              ],
            ),
          )
        else if (st.items.isEmpty)
          const Padding(
            padding: EdgeInsets.all(28),
            child: Text(
              'Belum ada notifikasi sertifikat.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF6B7280)),
            ),
          )
        else
          Flexible(
            child: Scrollbar(
              thumbVisibility: true,
              child: ListView.separated(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: st.items.length,
                separatorBuilder: (_, _) => const SizedBox(height: 2),
                itemBuilder: (_, i) {
                  final n = st.items[i];
                  final initial =
                      n.judul.isNotEmpty ? n.judul[0].toUpperCase() : 'P';

                  return InkWell(
                    onTap: () => onTapItem(n),
                    child: Container(
                      color: n.sudahDibaca
                          ? Colors.transparent
                          : Colors.teal.withValues(alpha: 0.07),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 21,
                            backgroundColor: _avatarColor(n.judul),
                            child: Text(
                              initial,
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        n.judul,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 14,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    if (!n.sudahDibaca)
                                      Container(
                                        width: 8,
                                        height: 8,
                                        margin: const EdgeInsets.only(left: 6),
                                        decoration: const BoxDecoration(
                                          color: Colors.teal,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  n.pesan,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    color: Color(0xFF4B5563),
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  n.tanggal,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF6B7280),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }
}
