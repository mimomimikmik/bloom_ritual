import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../theme/app_colors.dart';
import 'package:google_fonts/google_fonts.dart';

class BottomNavBar extends StatelessWidget {
  final int currentIndex;

  const BottomNavBar({super.key, required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest.withOpacity(0.95),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF675492).withOpacity(0.12),
            offset: const Offset(0, -4),
            blurRadius: 16,
          ),
        ],
        border: Border(
          top: BorderSide(
            color: AppColors.outlineVariant.withOpacity(0.4),
            width: 1,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(
                icon: Icons.home_outlined,
                label: 'Home',
                index: 0,
                currentIndex: currentIndex,
                route: '/home',
              ),
              _NavItem(
                icon: Icons.local_florist_outlined,
                label: 'Rituals',
                index: 1,
                currentIndex: currentIndex,
                route: '/my-rituals',
              ),
              _NavItem(
                icon: Icons.bar_chart_rounded,
                label: 'Stats',
                index: 2,
                currentIndex: currentIndex,
                route: '/statistics',
              ),
              _NavItem(
                icon: Icons.receipt_long_outlined,
                label: 'History',
                index: 3,
                currentIndex: currentIndex,
                route: '/history',
              ),
              _NavItem(
                icon: Icons.settings_outlined,
                label: 'Settings',
                index: 4,
                currentIndex: currentIndex,
                route: '/settings',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final int index;
  final int currentIndex;
  final String route;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.index,
    required this.currentIndex,
    required this.route,
  });

  @override
  Widget build(BuildContext context) {
    final isActive = index == currentIndex;
    return GestureDetector(
      // ✅ FIX: JANGAN pakai context.go kalau tab sudah aktif
      // ✅ FIX: pakai context.push agar tidak reset navigasi stack
      onTap: () {
        if (index == currentIndex) return;
        if (route == '/home' ||
            route == '/my-rituals' ||
            route == '/statistics' ||
            route == '/history' ||
            route == '/settings') {
          context.go(route);
        } else {
          context.push(route);
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: isActive
            ? BoxDecoration(
                color: AppColors.primaryFixed,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.15),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              )
            : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 24,
              color: isActive ? AppColors.primary : AppColors.onSurfaceVariant,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: GoogleFonts.nunitoSans(
                fontSize: 11,
                fontWeight: isActive ? FontWeight.w700 : FontWeight.w400,
                color:
                    isActive ? AppColors.primary : AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
