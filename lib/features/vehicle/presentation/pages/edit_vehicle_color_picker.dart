part of 'edit_vehicle_page.dart';

/// Vehicle colours offered as tappable swatches (stored in English).
const List<(String, Color)> kVehicleColors = [
  ('White', Color(0xFFFFFFFF)),
  ('Black', Color(0xFF111111)),
  ('Silver', Color(0xFFC0C0C0)),
  ('Grey', Color(0xFF808080)),
  ('Red', Color(0xFFD32F2F)),
  ('Blue', Color(0xFF1E5BD6)),
  ('Green', Color(0xFF2E7D32)),
  ('Yellow', Color(0xFFF9C80E)),
  ('Orange', Color(0xFFEF7D1A)),
  ('Brown', Color(0xFF795548)),
  ('Beige', Color(0xFFD9C7A3)),
  ('Gold', Color(0xFFC9A227)),
];

class _ColorPicker extends StatelessWidget {
  const _ColorPicker({required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tr('Color'),
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 11,
            color: AppColors.primaryDeep,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final (name, color) in kVehicleColors)
              _ColorCard(
                name: tr(name),
                color: color,
                selected: value.toLowerCase() == name.toLowerCase(),
                onTap: () => onChanged(name),
              ),
          ],
        ),
      ],
    );
  }
}

class _ColorCard extends StatelessWidget {
  const _ColorCard({
    required this.name,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 74,
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primarySoft : AppColors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.grey200,
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Column(
          children: [
            Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.grey300),
              ),
              child: selected
                  ? Icon(
                      Icons.check_rounded,
                      size: 16,
                      color: color.computeLuminance() > 0.5
                          ? AppColors.primaryDeep
                          : AppColors.white,
                    )
                  : null,
            ),
            const SizedBox(height: 6),
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryDeep,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Popup shown when the driver taps a different vehicle type.
Future<File?> showVehicleSwitchDialog(
  BuildContext context,
  VehicleKind target,
) {
  final isCar = target == VehicleKind.car;
  return showDialog<File?>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: Text(
        isCar ? tr('Switch to a car?') : tr('Switch to a motorcycle?'),
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
      ),
      content: Text(
        isCar
            ? tr(
                'Do you want to change your vehicle type to receive car orders? Upload a clear photo of the car where the plate number is visible. You will also need the car registration. The admin reviews it, and your current vehicle stays active until it is approved.',
              )
            : tr(
                'Do you want to change your vehicle type to receive motorcycle orders? Upload a clear photo of the motorcycle where the plate number is visible. The admin reviews it, and your current vehicle stays active until it is approved.',
              ),
        style: const TextStyle(height: 1.45, color: AppColors.grey600),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text(tr('Cancel')),
        ),
        FilledButton.icon(
          style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
          icon: const Icon(Icons.photo_camera_outlined, size: 18),
          label: Text(tr('Upload photo')),
          onPressed: () async {
            final file = await ImagePickHelper.fromGallery();
            if (ctx.mounted) Navigator.of(ctx).pop(file);
          },
        ),
      ],
    ),
  );
}
