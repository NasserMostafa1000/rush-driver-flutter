import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/asset_paths.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';

/// Driver welcome — hero on top, copy + CTAs below (Figma / PDF layout).
class WelcomePage extends ConsumerWidget {
  const WelcomePage({super.key});

  static const _headlineGreen = Color(0xFF2F4A08);
  static const _bodyGrey = Color(0xFF3A3A3A);
  static const _featureTile = Color(0xFFEAF3D4);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Scaffold(
      backgroundColor: AppColors.white,
      body: Column(
        children: [
          Expanded(
            flex: 11,
            child: Image.asset(
              AssetPaths.welcomeHero,
              fit: BoxFit.cover,
              width: double.infinity,
              alignment: Alignment.topCenter,
              filterQuality: FilterQuality.high,
              errorBuilder: (_, __, ___) => const ColoredBox(
                color: Color(0xFF0A0A0A),
                child: Center(
                  child: Icon(
                    Icons.two_wheeler_rounded,
                    size: 96,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            flex: 12,
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: 72,
                  child: CustomPaint(
                    painter: _WelcomeWavePainter(
                      color: AppColors.primary.withValues(alpha: 0.12),
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(28, 18, 28, 16 + bottom),
                  child: Column(
                    children: [
                      Text.rich(
                        TextSpan(
                          style: const TextStyle(
                            color: _headlineGreen,
                            fontWeight: FontWeight.w800,
                            fontSize: 28,
                            height: 1.2,
                          ),
                          children: isRtl
                              ? [
                                  TextSpan(text: l10n.welcomeTo),
                                  TextSpan(text: '${l10n.welcomeCaptain} '),
                                  TextSpan(
                                    text: l10n.welcomeBrand,
                                    style: const TextStyle(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w900,
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                ]
                              : [
                                  TextSpan(text: l10n.welcomeTo),
                                  TextSpan(
                                    text: l10n.welcomeBrand,
                                    style: const TextStyle(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w900,
                                      fontStyle: FontStyle.italic,
                                    ),
                                  ),
                                  TextSpan(text: ' ${l10n.welcomeCaptain}'),
                                ],
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        l10n.welcomeBody,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: _bodyGrey,
                          fontSize: 15,
                          height: 1.45,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: _FeatureTile(
                              icon: Icons.calendar_month_rounded,
                              label: l10n.featureFlexible,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _FeatureTile(
                              icon: Icons.savings_rounded,
                              label: l10n.featureEarnings,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _FeatureTile(
                              icon: Icons.route_rounded,
                              label: l10n.featureNearby,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: () => context.go(RoutePaths.onboarding),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(28),
                            ),
                            textStyle: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 17,
                            ),
                          ),
                          child: Text(l10n.getStarted),
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextButton(
                        onPressed: () => context.go(RoutePaths.login),
                        style: TextButton.styleFrom(
                          foregroundColor: _headlineGreen,
                          textStyle: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                        child: Text(l10n.alreadyHaveAccount),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: WelcomePage._featureTile,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.primaryDark, size: 26),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: WelcomePage._headlineGreen,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}

class _WelcomeWavePainter extends CustomPainter {
  const _WelcomeWavePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path()
      ..moveTo(0, size.height * 0.45)
      ..quadraticBezierTo(
        size.width * 0.25,
        size.height * 0.1,
        size.width * 0.5,
        size.height * 0.4,
      )
      ..quadraticBezierTo(
        size.width * 0.75,
        size.height * 0.7,
        size.width,
        size.height * 0.35,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _WelcomeWavePainter oldDelegate) =>
      oldDelegate.color != color;
}
