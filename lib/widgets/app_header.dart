import 'package:flutter/material.dart';
import '../theme/app_styles.dart';

class AppHeader extends StatelessWidget {
  final VoidCallback? onMenuPressed;

  const AppHeader({
    super.key,
    this.onMenuPressed,
  });

  @override
  Widget build(BuildContext context) {
    final bool isDesktop = MediaQuery.of(context).size.width > 768;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            offset: const Offset(0, 1),
            blurRadius: 3,
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            if (!isDesktop && onMenuPressed != null)
              IconButton(
                icon: const Icon(Icons.menu),
                onPressed: onMenuPressed,
              ),
            const SizedBox(width: 8),
            const Text(
              '9:41',
              style: AppTextStyles.body2,
            ),
            const Spacer(),
            Row(
              children: [
                Icon(
                  Icons.location_on,
                  size: 16,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: 4),
                Text(
                  'Current Location',
                  style: AppTextStyles.caption,
                ),
                const Icon(
                  Icons.arrow_drop_down,
                  size: 20,
                ),
              ],
            ),
            const SizedBox(width: 16),
          ],
        ),
      ),
    );
  }
}
