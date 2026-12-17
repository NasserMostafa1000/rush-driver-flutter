import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/asset_paths.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_screen_header.dart';
import '../providers/home_providers.dart';

class HomeTopBar extends ConsumerWidget {
  const HomeTopBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lang = ref.watch(localeProvider).languageCode.toUpperCase();

    return AppScreenHeader(
      leading: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            AssetPaths.logoWordmark,
            height: 36,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => const Text(
              'RUSH',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 22,
                color: AppColors.primaryDeep,
              ),
            ),
          ),
          const SizedBox(width: 8),
          _RoundChip(
            onTap: () async {
              final err =
                  await ref.read(appLanguageControllerProvider).toggle();
              if (err != null && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(err)),
                );
              }
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('🇦🇺', style: TextStyle(fontSize: 14)),
                const SizedBox(width: 6),
                Text(
                  lang,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                    color: AppColors.grey900,
                  ),
                ),
                const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundChip extends StatelessWidget {
  const _RoundChip({required this.child, required this.onTap});

  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.white,
      shape: StadiumBorder(
        side: BorderSide(color: AppColors.grey300.withValues(alpha: 0.9)),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: child,
        ),
      ),
    );
  }
}
