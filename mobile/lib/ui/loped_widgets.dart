import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/lomba.dart';
import '../state/auth_state.dart';
import '../state/lomba_list_state.dart';
import '../state/pendaftaran_list_state.dart';
import 'login_page.dart';
import 'register_page.dart';

/// Top Bar tetap: LOPED di kiri, Sign In/Sign Up (guest) atau Lonceng & Avatar Popup (logged in).
class LopedTopBar extends StatelessWidget {
  const LopedTopBar({super.key, this.onSelectMyCompetition});

  final VoidCallback? onSelectMyCompetition;

  String _initial(String? nama, String? email) {
    final src = (nama != null && nama.trim().isNotEmpty)
        ? nama.trim()
        : (email != null && email.trim().isNotEmpty ? email.trim() : 'U');
    return src[0].toUpperCase();
  }

  Future<void> _showProfileMenu(
    BuildContext context,
    Offset tapPosition,
    AuthState auth,
  ) async {
    final overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
    final nama = (auth.userNama != null && auth.userNama!.trim().isNotEmpty)
        ? auth.userNama!
        : 'User #${auth.userId ?? ''}';
    final email = auth.userEmail ?? '';

    final action = await showMenu<String>(
      context: context,
      color: Colors.white,
      elevation: 8,
      shadowColor: Colors.black26,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Color(0xFFEEEEEE), width: 1),
      ),
      position: RelativeRect.fromRect(
        Rect.fromLTWH(tapPosition.dx, tapPosition.dy + 12, 0, 0),
        Offset.zero & overlay.size,
      ),
      items: [
        // Header Nama & Email (non-clickable)
        PopupMenuItem<String>(
          enabled: false,
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                nama,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                ),
              ),
              if (email.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  email,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: Colors.black54,
                  ),
                ),
              ],
            ],
          ),
        ),
        const PopupMenuDivider(height: 1),
        // Menu My Competition
        const PopupMenuItem<String>(
          value: 'my_comp',
          padding: EdgeInsets.symmetric(horizontal: 18, vertical: 4),
          child: Row(
            children: [
              Icon(Icons.person_outline_rounded,
                  size: 20, color: Colors.black87),
              SizedBox(width: 12),
              Text(
                'My Competition',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
        // Tombol Sign Out merah muda
        PopupMenuItem<String>(
          value: 'sign_out',
          padding: const EdgeInsets.fromLTRB(10, 4, 10, 8),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFFDF0F0),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Row(
              children: [
                Icon(Icons.logout_rounded, size: 19, color: Color(0xFFE53935)),
                SizedBox(width: 10),
                Text(
                  'Sign Out',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFFE53935),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );

    if (!context.mounted || action == null) return;

    if (action == 'my_comp') {
      if (onSelectMyCompetition != null) {
        onSelectMyCompetition!();
      } else if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }
    } else if (action == 'sign_out') {
      await auth.logout();
      if (context.mounted) {
        context.read<LombaListState>().load(refresh: true);
        context.read<PendaftaranListState>().load(refresh: true);
        if (Navigator.canPop(context)) {
          Navigator.popUntil(context, (route) => route.isFirst);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthState>();
    final isLoggedIn = auth.status == AuthStatus.loggedIn;

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 10),
      child: Row(
        children: [
          const Text(
            'LOPED',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.5,
              color: Colors.black,
            ),
          ),
          const Spacer(),
          if (!isLoggedIn) ...[
            // Mode belum login: tombol Sign In & Sign Up yang jelas
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                );
              },
              style: TextButton.styleFrom(
                foregroundColor: Colors.black87,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              ),
              child: const Text(
                'Sign In',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
              ),
            ),
            const SizedBox(width: 6),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RegisterPage()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF4A938),
                foregroundColor: Colors.black,
                elevation: 0,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: const Text(
                'Sign Up',
                style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600),
              ),
            ),
          ] else ...[
            // Mode sudah login: Lonceng + Avatar oranye berinisial
            Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                color: Color(0xFFEEEEEE),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                onPressed: () {
                  // Notifikasi dibiarkan dulu
                },
                icon: const Icon(
                  Icons.notifications_none_rounded,
                  color: Colors.black87,
                  size: 20,
                ),
                padding: EdgeInsets.zero,
              ),
            ),
            const SizedBox(width: 10),
            GestureDetector(
              onTapDown: (details) =>
                  _showProfileMenu(context, details.globalPosition, auth),
              child: Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: Color(0xFFF4A938),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  _initial(auth.userNama, auth.userEmail),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: Colors.black,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Delegate agar Search Bar mentok persis di bawah Top Bar saat di-scroll.
class StickySearchDelegate extends SliverPersistentHeaderDelegate {
  StickySearchDelegate({
    required this.controller,
    required this.onChanged,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;

  @override
  double get minExtent => 62;

  @override
  double get maxExtent => 62;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 10),
      alignment: Alignment.center,
      child: Container(
        height: 44,
        decoration: BoxDecoration(
          color: const Color(0xFFEEEEEE),
          borderRadius: BorderRadius.circular(22),
        ),
        child: TextField(
          controller: controller,
          onChanged: onChanged,
          style: const TextStyle(fontSize: 14, color: Colors.black87),
          decoration: InputDecoration(
            hintText: 'Search Competition...',
            hintStyle: const TextStyle(color: Colors.black45, fontSize: 14),
            prefixIcon:
                const Icon(Icons.search, color: Colors.black45, size: 20),
            suffixIcon: controller.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.close,
                        size: 18, color: Colors.black45),
                    onPressed: () {
                      controller.clear();
                      onChanged('');
                    },
                  )
                : null,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 11),
          ),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant StickySearchDelegate oldDelegate) => true;
}

/// Card Item Lomba sesuai desain mockup.
class CompetitionFeedCard extends StatelessWidget {
  const CompetitionFeedCard({
    super.key,
    required this.lomba,
    required this.onTap,
    this.badgeText,
  });

  final Lomba lomba;
  final VoidCallback onTap;
  final String? badgeText;

  @override
  Widget build(BuildContext context) {
    final hasImage = lomba.gambar.isNotEmpty;
    final countText =
        lomba.kuota != null ? '${lomba.sisaKuota ?? lomba.kuota}' : '∞';

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AspectRatio(
                  aspectRatio: 16 / 10,
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD9D9D9),
                      borderRadius: BorderRadius.circular(2),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (hasImage)
                          Image.network(
                            lomba.gambar.first,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                Container(color: const Color(0xFFD9D9D9)),
                          ),
                        if (badgeText != null)
                          Positioned(
                            top: 10,
                            right: 10,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.7),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                badgeText!,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: const BoxDecoration(
                        color: Color(0xFFD9D9D9),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        lomba.judul,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Icon(
                      Icons.person_outline_rounded,
                      size: 18,
                      color: Colors.black87,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      countText,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}