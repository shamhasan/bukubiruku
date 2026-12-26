import 'package:flutter/material.dart';
import 'package:money_tracker_app/core/theme/app_colors.dart';

class FloatingCenterBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTabChanged;
  final VoidCallback onAddPressed;

  const FloatingCenterBottomNav({
    super.key,
    required this.currentIndex,
    required this.onTabChanged,
    required this.onAddPressed,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(left: 24, right: 24, bottom: 14),
      child: SizedBox(
        height: 80,
        child: Stack(
          alignment: Alignment.bottomCenter,
          clipBehavior: Clip.none,
          children: [
            Container(
              height: 58,
              decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    color: colors.surface,
                    border: isDark ? Border.all(color: colors.border, width: 1) : null,
                boxShadow: isDark
                    ? null
                    : const [
                        BoxShadow(
                          color: Color.fromRGBO(7, 31, 79, 0.12),
                          blurRadius: 24,
                          offset: Offset(0, 8),
                        ),
                      ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _NavItem(
                      icon: Icons.home_rounded,
                      label: 'Beranda',
                      isActive: currentIndex == 0,
                      onTap: () => onTabChanged(0),
                    ),
                  ),
                  const SizedBox(width: 64),
                  Expanded(
                    child: _NavItem(
                      icon: Icons.grid_view_rounded,
                      label: 'Kategori',
                      isActive: currentIndex == 1,
                      onTap: () => onTabChanged(1),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 0,
              child: GestureDetector(
                onTap: onAddPressed,
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.background,
                  ),
                  alignment: Alignment.center,
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colors.accent,
                      boxShadow: const [
                        BoxShadow(
                          color: Color.fromRGBO(7, 31, 79, 0.18),
                          blurRadius: 12,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Icon(
                      Icons.add_rounded,
                      size: 30,
                      color: colors.onAccent,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final itemColor = isActive ? colors.primary : colors.textMuted;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: SizedBox(
        height: 58,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 22, color: itemColor),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: itemColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
