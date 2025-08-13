import 'package:flutter/material.dart';
import '../theme/app_styles.dart';

class CustomBottomNavigation extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemSelected;

  const CustomBottomNavigation({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70,
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            offset: const Offset(0, -2),
            blurRadius: 8,
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            Expanded(
              child: _BottomNavItem(
                icon: Icons.home,
                label: 'Home',
                isSelected: selectedIndex == 0,
                onTap: () => onItemSelected(0),
              ),
            ),
            Expanded(
              child: _BottomNavItem(
                icon: Icons.people_outline,
                label: 'Vendors',
                isSelected: selectedIndex == 1,
                onTap: () => onItemSelected(1),
              ),
            ),
            Expanded(
              child: _BottomNavItem(
                icon: Icons.explore_outlined,
                label: 'Explore',
                isSelected: selectedIndex == 2,
                onTap: () => onItemSelected(2),
              ),
            ),
            Expanded(
              child: _BottomNavItem(
                icon: Icons.calendar_today_outlined,
                label: 'Schedule',
                isSelected: selectedIndex == 3,
                onTap: () => onItemSelected(3),
              ),
            ),
            Expanded(
              child: _BottomNavItem(
                icon: Icons.smart_toy_outlined,
                label: 'AI',
                isSelected: selectedIndex == 4,
                onTap: () => onItemSelected(4),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _BottomNavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 22,
              color: isSelected ? AppColors.primary : AppColors.textSecondary,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                color: isSelected ? AppColors.primary : AppColors.textSecondary,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
