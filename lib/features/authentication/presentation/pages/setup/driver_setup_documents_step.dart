import 'dart:io';

import 'package:flutter/material.dart';

import '../../../../../core/constants/asset_paths.dart';
import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../shared/widgets/app_text_field.dart';
import '../../../../../shared/widgets/primary_pill_button.dart';
import '../../../../../shared/widgets/upload_tile.dart';
import '../../../domain/entities/vehicle_kind.dart';
import '../../widgets/setup_section_label.dart';
import '../../widgets/vehicle_choice_card.dart';

/// Step 2 — documents + vehicle (Figma Complete Your Profile).
class DriverSetupDocumentsStep extends StatelessWidget {
  const DriverSetupDocumentsStep({
    super.key,
    required this.personalPhoto,
    required this.licenseFront,
    required this.vehicle,
    required this.plate,
    required this.vehiclePhoto,
    required this.onPersonalPhoto,
    required this.onLicense,
    required this.onVehicle,
    required this.onVehiclePhoto,
    required this.onContinue,
    required this.bottomInset,
    this.loading = false,
  });

  final File? personalPhoto;
  final File? licenseFront;
  final VehicleKind? vehicle;
  final TextEditingController plate;
  final File? vehiclePhoto;
  final VoidCallback onPersonalPhoto;
  final VoidCallback onLicense;
  final ValueChanged<VehicleKind> onVehicle;
  final VoidCallback onVehiclePhoto;
  final VoidCallback onContinue;
  final double bottomInset;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.zero,
            children: [
              Image.asset(
                AssetPaths.signupVehiclesHero,
                height: 148,
                width: double.infinity,
                fit: BoxFit.cover,
                alignment: Alignment.center,
                filterQuality: FilterQuality.high,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.setupCompleteTitle,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l10n.setupCompleteBody,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.grey500,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 20),
                    SetupSectionLabel(
                      icon: Icons.person_outline_rounded,
                      label: l10n.setupPersonalPhoto,
                    ),
                    const SizedBox(height: 8),
                    UploadTile(
                      title: l10n.uploadPhoto,
                      uploaded: personalPhoto != null,
                      previewFile: personalPhoto,
                      onTap: onPersonalPhoto,
                    ),
                    const SizedBox(height: 16),
                    SetupSectionLabel(
                      icon: Icons.description_outlined,
                      label: l10n.setupLicence,
                    ),
                    const SizedBox(height: 8),
                    UploadTile(
                      title: l10n.setupFrontLicence,
                      subtitle: l10n.uploadPhoto,
                      uploaded: licenseFront != null,
                      previewFile: licenseFront,
                      onTap: onLicense,
                    ),
                    const SizedBox(height: 16),
                    SetupSectionLabel(
                      icon: Icons.two_wheeler_rounded,
                      label: l10n.setupYourVehicle,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: VehicleChoiceCard(
                            label: l10n.motorcycle,
                            asset: AssetPaths.iconMotorcycle,
                            selected: vehicle == VehicleKind.motorcycle,
                            onTap: () => onVehicle(VehicleKind.motorcycle),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: VehicleChoiceCard(
                            label: l10n.car,
                            asset: AssetPaths.iconCar,
                            selected: vehicle == VehicleKind.car,
                            onTap: () => onVehicle(VehicleKind.car),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SetupSectionLabel(
                      icon: Icons.pin_outlined,
                      label: l10n.setupVehicleNumber,
                    ),
                    const SizedBox(height: 8),
                    AppTextField(
                      controller: plate,
                      hint: l10n.setupVehicleNumberHint,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 16),
                    SetupSectionLabel(
                      icon: Icons.photo_camera_outlined,
                      label: l10n.setupVehiclePhoto,
                    ),
                    const SizedBox(height: 8),
                    UploadTile(
                      title: l10n.setupVehicleImage,
                      subtitle: l10n.uploadPhoto,
                      uploaded: vehiclePhoto != null,
                      previewFile: vehiclePhoto,
                      onTap: onVehiclePhoto,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(20, 8, 20, 16 + bottomInset),
          child: PrimaryPillButton(
            label: l10n.continueLabel,
            onPressed: onContinue,
            loading: loading,
          ),
        ),
      ],
    );
  }
}
