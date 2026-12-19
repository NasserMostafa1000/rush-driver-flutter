import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/asset_paths.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';

/// Auth chrome: beige header · circular back · logo · eyebrow · title.
class AuthScreenHeader extends StatelessWidget {
  const AuthScreenHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.onBack,
    this.logoOnly = false,
  });

  final String title;
  final String subtitle;
  final VoidCallback? onBack;

  /// Figma auth layout: logo at the start, no back button or eyebrow.
  final bool logoOnly;

  static const headerBg = Color(0xFFF8FBF6);
  static const eyebrow = Color(0xFF6B9608);
  static const headline = Color(0xFF183A17);
  static const muted = Color(0xFF71806B);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    if (logoOnly) return _logoOnly();
    return Container(
      width: double.infinity,
      color: headerBg,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 48,
                child: Row(
                  children: [
                    Material(
                      color: AppColors.white,
                      elevation: 1.5,
                      shadowColor: AppColors.black.withValues(alpha: 0.1),
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: onBack ??
                            () {
                              if (context.canPop()) {
                                context.pop();
                              } else {
                                context.go(RoutePaths.welcome);
                              }
                            },
                        child: const SizedBox(
                          width: 40,
                          height: 40,
                          child: Icon(
                            Icons.arrow_back_ios_new_rounded,
                            size: 18,
                            color: AppColors.grey900,
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    Image.asset(
                      AssetPaths.logoWordmark,
                      height: 36,
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.high,
                      errorBuilder: (_, __, ___) => const Text(
                        'RUSH',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                          fontStyle: FontStyle.italic,
                          fontSize: 22,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text(
                l10n.signInEyebrow,
                style: const TextStyle(
                  color: eyebrow,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                title,
                style: const TextStyle(
                  color: headline,
                  fontSize: 27,
                  fontWeight: FontWeight.w700,
                  height: 1.15,
                  letterSpacing: -0.7,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                subtitle,
                style: const TextStyle(
                  color: muted,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _logoOnly() => Container(
        width: double.infinity,
        color: headerBg,
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.asset(
                  AssetPaths.logoWordmark,
                  width: 124,
                  height: 29,
                  fit: BoxFit.contain,
                  alignment: AlignmentDirectional.centerStart,
                  filterQuality: FilterQuality.high,
                ),
                const SizedBox(height: 32),
                Text(
                  title,
                  style: const TextStyle(
                    color: headline,
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  subtitle,
                  style:
                      const TextStyle(color: muted, fontSize: 13, height: 1.4),
                ),
              ],
            ),
          ),
        ),
      );
}

class SocialButton extends StatelessWidget {
  const SocialButton({
    super.key,
    required this.label,
    required this.leading,
    required this.onPressed,
    this.loading = false,
  });

  final String label;
  final Widget leading;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: OutlinedButton(
        onPressed: loading ? null : onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.grey800,
          side: const BorderSide(color: Color(0xFFE5E7E2)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          backgroundColor: AppColors.white,
        ),
        child: loading
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.2),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  leading,
                  const SizedBox(width: 12),
                  Flexible(
                    child: Text(
                      label,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 16,
                        color: Color(0xFF003B3A),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class OrDivider extends StatelessWidget {
  const OrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            context.l10n.orDivider,
            style: context.textTheme.bodySmall,
          ),
        ),
        const Expanded(child: Divider()),
      ],
    );
  }
}
