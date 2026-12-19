import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/asset_paths.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/onboarding_providers.dart';
import '../widgets/rush_brand_mark.dart';

/// Driver onboarding: Receive. Deliver. → Track. Earn. Repeat.
class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final PageController _controller = PageController();
  int _index = 0;

  static const int _count = 2;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _finish() {
    ref.read(onboardingCompletedProvider.notifier).complete();
    context.go(RoutePaths.login);
  }

  void _back() {
    if (_index == 0) {
      context.go(RoutePaths.welcome);
      return;
    }
    _controller.previousPage(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  void _next() {
    if (_index == _count - 1) {
      _finish();
    } else {
      _controller.nextPage(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            OnboardingTopBar(
              onBack: _back,
              onSkip: _finish,
              skipLabel: l10n.skip,
            ),
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (i) => setState(() => _index = i),
                children: [
                  _ReceiveDeliverSlide(eyebrow: l10n.onbReceiveEyebrow),
                  _TrackEarnSlide(eyebrow: l10n.onbEarnEyebrow),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(28, 4, 28, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < _count; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      width: 40,
                      height: 3.6,
                      margin: EdgeInsetsDirectional.only(
                        end: i == _count - 1 ? 0 : 8,
                      ),
                      decoration: BoxDecoration(
                        color: i == _index
                            ? const Color(0xFF328500)
                            : const Color(0xFFDDE6D2),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(28, 10, 28, 16 + bottom),
              child: SizedBox(
                width: double.infinity,
                height: 55.5,
                child: ElevatedButton(
                  onPressed: _next,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                    textStyle: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 19,
                    ),
                  ),
                  child: Text(
                    _index == _count - 1
                        ? l10n.startDelivering
                        : l10n.continueLabel,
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

/// Dark Order story art — Receive / Deliver + New Order card.
class _ReceiveDeliverSlide extends StatelessWidget {
  const _ReceiveDeliverSlide({required this.eyebrow});

  final String eyebrow;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Column(
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              eyebrow,
              textAlign: TextAlign.start,
              style: const TextStyle(
                color: Color(0xFF24442B),
                fontWeight: FontWeight.w500,
                fontSize: 13.8,
                letterSpacing: 2.05,
                height: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Image.asset(
              AssetPaths.onboardingReceiveStory,
              fit: BoxFit.contain,
              width: double.infinity,
              height: double.infinity,
              alignment: Alignment.center,
              filterQuality: FilterQuality.high,
              errorBuilder: (_, __, ___) => const Center(
                child: Icon(
                  Icons.local_shipping_rounded,
                  size: 72,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

/// Earnings story art — Track / Earn / Repeat + Today's Earnings card.
class _TrackEarnSlide extends StatelessWidget {
  const _TrackEarnSlide({required this.eyebrow});

  final String eyebrow;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Column(
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              eyebrow,
              textAlign: TextAlign.start,
              style: const TextStyle(
                color: Color(0xFF24442B),
                fontWeight: FontWeight.w500,
                fontSize: 13.8,
                letterSpacing: 2.05,
                height: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: Image.asset(
              AssetPaths.onboardingEarnStory,
              fit: BoxFit.contain,
              width: double.infinity,
              height: double.infinity,
              alignment: Alignment.center,
              filterQuality: FilterQuality.high,
              errorBuilder: (_, __, ___) => const Center(
                child: Icon(
                  Icons.payments_rounded,
                  size: 72,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
