import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Selectable motorcycle / car card for driver setup.
class VehicleChoiceCard extends StatelessWidget {
  const VehicleChoiceCard({
    super.key,
    required this.label,
    required this.asset,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String asset;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primarySoft : AppColors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.grey200,
              width: selected ? 1.6 : 1.2,
            ),
          ),
          child: Column(
            children: [
              Align(
                alignment: AlignmentDirectional.topEnd,
                child: Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  size: 20,
                  color: selected ? AppColors.primary : AppColors.grey300,
                ),
              ),
              Image.asset(
                asset,
                height: 88,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => Icon(
                  label.toLowerCase().contains('car')
                      ? Icons.directions_car_filled_rounded
                      : Icons.two_wheeler_rounded,
                  size: 72,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: selected ? AppColors.primaryDeep : AppColors.grey800,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
