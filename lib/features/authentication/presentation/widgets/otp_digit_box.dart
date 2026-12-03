import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Single OTP digit cell.
class OtpDigitBox extends StatelessWidget {
  const OtpDigitBox({
    super.key,
    required this.char,
    required this.active,
    required this.error,
  });

  final String char;
  final bool active;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final color = error
        ? AppColors.error
        : active
            ? AppColors.primary
            : char.isNotEmpty
                ? AppColors.primary
                : AppColors.grey200;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      width: 48,
      height: 56,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: color,
          width: active || char.isNotEmpty ? 2 : 1.2,
        ),
      ),
      child: Text(
        char.isEmpty && active ? '—' : char,
        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: char.isEmpty && active
                  ? AppColors.primary
                  : AppColors.grey900,
              fontWeight: FontWeight.w700,
            ),
      ),
    );
  }
}
