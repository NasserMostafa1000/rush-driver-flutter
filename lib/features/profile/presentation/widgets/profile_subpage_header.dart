import 'package:flutter/material.dart';

import '../../../../shared/widgets/app_screen_header.dart';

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
    return AppScreenHeader(
      title: title,
      showBack: true,
      onSupport: onSupport,
      onNotifications: onNotifications,
    );
  }
}
