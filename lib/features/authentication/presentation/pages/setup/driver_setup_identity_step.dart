import 'dart:io';

import 'package:flutter/material.dart';

import '../../../../../core/constants/asset_paths.dart';
import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../shared/widgets/app_text_field.dart';
import '../../../../../shared/widgets/primary_pill_button.dart';
import '../../../../../shared/widgets/upload_tile.dart';
import '../../widgets/setup_section_label.dart';

/// Step 3 — national ID + face verification (Figma Verify Your Identity).
class DriverSetupIdentityStep extends StatelessWidget {
  const DriverSetupIdentityStep({
    super.key,
    required this.nationalId,
    required this.idFront,
    required this.idBack,
    required this.faceScan,
    required this.onIdFront,
    required this.onIdBack,
    required this.onFaceScan,
    required this.onContinue,
    required this.bottomInset,
    this.loading = false,
  });

  final TextEditingController nationalId;
  final File? idFront;
  final File? idBack;
  final File? faceScan;
  final VoidCallback onIdFront;
  final VoidCallback onIdBack;
  final VoidCallback onFaceScan;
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
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            children: [
              Center(
                child: Image.asset(
                  AssetPaths.signupIdVerified,
                  height: 128,
                  fit: BoxFit.contain,
                  filterQuality: FilterQuality.high,
                ),
              ),
              const SizedBox(height: 14),
              Text.rich(
                TextSpan(
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1A1A1A),
                    height: 1.2,
                  ),
                  children: [
                    TextSpan(text: l10n.setupVerifyPrefix),
                    TextSpan(
                      text: l10n.setupVerifyHighlight,
                      style: const TextStyle(color: AppColors.primary),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                l10n.setupVerifyBody,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.grey500,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 22),
              SetupSectionLabel(
                icon: Icons.badge_outlined,
                label: l10n.setupNationalId,
              ),
              const SizedBox(height: 8),
              AppTextField(
                controller: nationalId,
                hint: l10n.setupNationalIdHint,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 16),
              SetupSectionLabel(
                icon: Icons.credit_card_outlined,
                label: l10n.setupIdCardPhoto,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: UploadTile(
                      title: l10n.setupFrontId,
                      subtitle: l10n.uploadPhoto,
                      uploaded: idFront != null,
                      previewFile: idFront,
                      onTap: onIdFront,
                      compact: true,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: UploadTile(
                      title: l10n.setupBackId,
                      subtitle: l10n.uploadPhoto,
                      uploaded: idBack != null,
                      previewFile: idBack,
                      onTap: onIdBack,
                      compact: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SetupSectionLabel(
                icon: Icons.face_retouching_natural_outlined,
                label: l10n.setupScanFace,
              ),
              const SizedBox(height: 8),
              UploadTile(
                title: l10n.setupScanFace,
                subtitle: l10n.setupLookCamera,
                uploaded: faceScan != null,
                previewFile: faceScan,
                onTap: onFaceScan,
                highlighted: true,
                icon: Icons.face_rounded,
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
