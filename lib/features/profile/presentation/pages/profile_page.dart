import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/bloc/auth_event.dart';
import '../../../auth/presentation/bloc/auth_state.dart';

/// The signed-in user's profile, matching `uis/03_profile`'s layout: a
/// back-arrow header, a large avatar with a camera badge, the user's name,
/// a grouped list of menu rows, and Log Out.
///
/// The mock's Settings / My Friends / My Favourite / Latest Reviews /
/// Followers rows have no backing DummyJSON feature - rather than omit
/// them (breaking the 1:1 visual match) or wire them to fabricated data,
/// each shows a honest "coming soon" message on tap, the same pattern the
/// spec itself sanctions for "Register". Log Out is fully real.
///
/// [onBack] lets a parent embed this without its own `Scaffold`/`AppBar`
/// (see `DashboardPage`, which shows this as one of its bottom-nav tabs);
/// it defaults to popping the current route for standalone/push usage.
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, this.onBack});

  final VoidCallback? onBack;

  void _showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$feature is coming soon.')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          if (state is! AuthAuthenticated) {
            return const SizedBox.shrink();
          }
          final user = state.session.user;

          return SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 8, 16, 8),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                        onPressed: onBack ?? () => Navigator.of(context).maybePop(),
                      ),
                      const Expanded(
                        child: Text(
                          'Profile',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.onSurface),
                        ),
                      ),
                      const SizedBox(width: 40),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
                    children: [
                      Center(
                        child: Column(
                          children: [
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                CircleAvatar(
                                  radius: 44,
                                  backgroundColor: AppColors.primary,
                                  child: Text(
                                    user.initials,
                                    style: const TextStyle(color: AppColors.white, fontSize: 28, fontWeight: FontWeight.w700),
                                  ),
                                ),
                                Positioned(
                                  right: -2,
                                  bottom: -2,
                                  child: GestureDetector(
                                    onTap: () => _showComingSoon(context, 'Changing your photo'),
                                    child: Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: const BoxDecoration(
                                        color: AppColors.onSurface,
                                        shape: BoxShape.circle,
                                        border: Border.fromBorderSide(BorderSide(color: AppColors.white, width: 2)),
                                      ),
                                      child: const Icon(Icons.camera_alt_rounded, size: 14, color: AppColors.white),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              user.fullName.isNotEmpty ? user.fullName : user.username,
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppColors.onSurface),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),
                      _ProfileMenuTile(
                        icon: Icons.settings_outlined,
                        label: 'Settings',
                        onTap: () => _showComingSoon(context, 'Settings'),
                      ),
                      _ProfileMenuTile(
                        icon: Icons.people_alt_outlined,
                        label: 'My Friends',
                        onTap: () => _showComingSoon(context, 'Friends'),
                      ),
                      _ProfileMenuTile(
                        icon: Icons.favorite_border_rounded,
                        label: 'My Favourite',
                        onTap: () => _showComingSoon(context, 'Favourites'),
                      ),
                      _ProfileMenuTile(
                        icon: Icons.star_border_rounded,
                        label: 'Latest Reviews',
                        onTap: () => _showComingSoon(context, 'Reviews'),
                      ),
                      _ProfileMenuTile(
                        icon: Icons.rss_feed_rounded,
                        label: 'Followers',
                        onTap: () => _showComingSoon(context, 'Followers'),
                      ),
                      const SizedBox(height: 24),
                      _ProfileMenuTile(
                        icon: Icons.logout_rounded,
                        label: 'Log Out',
                        color: AppColors.critical,
                        showChevron: false,
                        onTap: () => context.read<AuthBloc>().add(const AuthLogoutRequested()),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ProfileMenuTile extends StatelessWidget {
  const _ProfileMenuTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = AppColors.onSurface,
    this.showChevron = true,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Icon(icon, size: 22, color: color),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: color),
              ),
            ),
            if (showChevron) const Icon(Icons.chevron_right_rounded, color: AppColors.secondary),
          ],
        ),
      ),
    );
  }
}
