part of 'edit_vehicle_page.dart';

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
            final file = await showImageSourceSheet(ctx);
            if (ctx.mounted) Navigator.of(ctx).pop(file);
          },
        ),
      ],
    ),
  );
}
