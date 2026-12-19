part of 'edit_vehicle_page.dart';

class _VehicleForm extends StatelessWidget {
  const _VehicleForm({
    required this.heroAsset,
    required this.kind,
    required this.approved,
    required this.onKindChanged,
    required this.vehiclePhotoReady,
    required this.onPickVehiclePhoto,
    required this.showLicense,
    required this.licenseReady,
    required this.onPickLicense,
    required this.model,
    required this.color,
    required this.plate,
    required this.plateUnlocked,
    required this.onUnlockPlate,
    required this.plateHint,
    required this.documentSubtitle,
    required this.documentVerified,
    required this.onViewDocument,
    required this.onReplaceDocument,
    required this.saving,
    required this.onSave,
  });

  final String heroAsset;
  final VehicleKind kind;
  final bool approved;
  final ValueChanged<VehicleKind> onKindChanged;
  final bool vehiclePhotoReady;
  final VoidCallback onPickVehiclePhoto;
  final bool showLicense;
  final bool licenseReady;
  final VoidCallback onPickLicense;
  final TextEditingController model;
  final TextEditingController color;
  final TextEditingController plate;
  final bool plateUnlocked;
  final VoidCallback onUnlockPlate;
  final String? plateHint;
  final String documentSubtitle;
  final bool documentVerified;
  final VoidCallback? onViewDocument;
  final VoidCallback onReplaceDocument;
  final bool saving;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Image.asset(
                heroAsset,
                width: 110,
                height: 90,
                fit: BoxFit.contain,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr(kind.displayModel),
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 20,
                        color: AppColors.primaryDeep,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      approved
                          ? tr('Approved for delivery')
                          : tr('Pending review'),
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: approved ? AppColors.primary : AppColors.grey600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          tr('Vehicle type'),
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 11,
            color: AppColors.primaryDeep,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<VehicleKind>(
          value: kind,
          style: AppTextStyles.input,
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.grey200),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.grey200),
            ),
          ),
          items: VehicleKind.values
              .map(
                (k) => DropdownMenuItem(
                  value: k,
                  child: Text(tr(k.displayModel), style: AppTextStyles.input),
                ),
              )
              .toList(),
          // Changing type asks for a plate photo and goes to admin review.
          onChanged: (v) {
            if (v != null) onKindChanged(v);
          },
        ),
        const SizedBox(height: 12),
        AppTextField(
          controller: model,
          label: tr('Make & model'),
          required: true,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 12),
        AppTextField(
          controller: color,
          label: tr('Color'),
          hint: tr('e.g. White'),
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 12),
        AppTextField(
          controller: plate,
          label: tr('Plate'),
          required: true,
          readOnly: !plateUnlocked,
          textInputAction: TextInputAction.done,
          suffix: IconButton(
            icon: const Icon(Icons.edit_outlined, size: 20),
            onPressed: onUnlockPlate,
          ),
          onTap: plateUnlocked ? null : onUnlockPlate,
        ),
        if (vehiclePhotoReady) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(
                Icons.check_circle_rounded,
                color: AppColors.primary,
                size: 18,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  tr('Vehicle photo with plate ready for review'),
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryDeep,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ],
        if (plateHint != null) ...[
          const SizedBox(height: 4),
          Text(
            plateHint!,
            style: const TextStyle(
              color: AppColors.grey500,
              fontSize: 10,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.grey200),
          ),
          child: Column(
            children: [
              _DocTile(
                icon: Icons.photo_camera_outlined,
                title: tr('Vehicle photo'),
                subtitle: vehiclePhotoReady
                    ? tr('New file ready to upload')
                    : tr('Clear photo showing the plate number'),
                verified: false,
                onReplace: onPickVehiclePhoto,
              ),
              const Divider(height: 1, color: AppColors.grey200),
              _DocTile(
                icon: Icons.description_outlined,
                title: tr('Registration'),
                subtitle: documentSubtitle,
                verified: documentVerified,
                onView: onViewDocument,
                onReplace: onReplaceDocument,
              ),
              if (showLicense) ...[
                const Divider(height: 1, color: AppColors.grey200),
                _DocTile(
                  icon: Icons.badge_outlined,
                  title: tr('Car driving license'),
                  subtitle: licenseReady
                      ? tr('New file ready to upload')
                      : tr('Required to drive a car'),
                  verified: false,
                  onReplace: onPickLicense,
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.info_outline_rounded, color: AppColors.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  tr('Plate or document changes may need a new review before you can go online.'),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.primaryDeep,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        FilledButton(
          onPressed: saving ? null : onSave,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.white,
            minimumSize: const Size.fromHeight(54),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(100),
            ),
            textStyle: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
          child: saving
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    color: AppColors.white,
                  ),
                )
              : Text(tr('Save vehicle changes')),
        ),
      ],
    );
  }
}
