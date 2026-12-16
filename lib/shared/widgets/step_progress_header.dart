import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// App-bar style header with back, title, and segmented step progress.
class StepProgressHeader extends StatelessWidget {
  const StepProgressHeader({
    super.key,
    required this.title,
    required this.step,
    required this.total,
    required this.onBack,
    this.trailingLabel,
    this.stepLabel,
  });

  final String title;
  final int step;
  final int total;
  final VoidCallback onBack;
  final String? trailingLabel;
  final String? stepLabel;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 16, 8),
      child: Column(
        children: [
          SizedBox(
            height: 48,
            child: Row(
              children: [
                IconButton(
                  onPressed: onBack,
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
                Expanded(
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 17,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                ),
                const SizedBox(width: 48),
              ],
            ),
          ),
          if (stepLabel != null || trailingLabel != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  if (stepLabel != null)
                    Text(
                      stepLabel!,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                  const Spacer(),
                  if (trailingLabel != null)
                    Text(
                      trailingLabel!,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.grey500,
                      ),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                for (var i = 0; i < total; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      height: 4,
                      decoration: BoxDecoration(
                        color: i < step
                            ? AppColors.primary
                            : const Color(0xFFE8E8E8),
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
