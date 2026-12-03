import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import 'screen_header_actions.dart';

/// Shared header for Profile sub-screens (Edit profile / Loyalty / …).
class ProfileSubpageHeader extends StatelessWidget {
  const ProfileSubpageHeader({
    super.key,
    required this.title,
    this.onSupport,
    this.onNotifications,
  });

  final String title;
  final VoidCallback? onSupport;
  final VoidCallback? onNotifications;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_rounded),
          color: AppColors.primaryDeep,
        ),
        Expanded(
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 20,
              color: AppColors.primaryDeep,
            ),
          ),
        ),
        ScreenHeaderActions(
          onSupport: onSupport,
          onNotifications: onNotifications,
        ),
      ],
    );
  }
}

