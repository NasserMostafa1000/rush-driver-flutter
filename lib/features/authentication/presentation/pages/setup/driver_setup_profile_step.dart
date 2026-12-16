import 'dart:io';

import 'package:flutter/material.dart';

import '../../../../../core/extensions/context_extensions.dart';
import '../../../../../core/localization/tr.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_text_styles.dart';
import '../../../../../shared/widgets/app_text_field.dart';
import '../../../../../shared/widgets/info_banner.dart';
import '../../../../../shared/widgets/primary_pill_button.dart';

/// Step 1 — name, email, city, avatar photo (Figma Frame 8).
class DriverSetupProfileStep extends StatelessWidget {
  const DriverSetupProfileStep({
    super.key,
    required this.firstName,
    required this.initials,
    required this.name,
    required this.email,
    required this.city,
    required this.cities,
    required this.profilePhoto,
    required this.onCity,
    required this.onPhoto,
    required this.onContinue,
    required this.bottomInset,
    this.loading = false,
  });

  final String firstName;
  final String initials;
  final TextEditingController name;
  final TextEditingController email;
  final String city;
  final List<String> cities;
  final File? profilePhoto;
  final ValueChanged<String> onCity;
  final VoidCallback onPhoto;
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
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            children: [
              Text(
                l10n.setupNiceToMeet(firstName),
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF1A1A1A),
                  height: 1.15,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.setupFewDetails,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.grey500,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 24),
              InkWell(
                onTap: onPhoto,
                borderRadius: BorderRadius.circular(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 34,
                      backgroundColor: AppColors.primaryTint,
                      backgroundImage: profilePhoto != null
                          ? FileImage(profilePhoto!)
                          : null,
                      child: profilePhoto != null
                          ? null
                          : Text(
                              initials,
                              style: const TextStyle(
                                color: AppColors.primaryDeep,
                                fontWeight: FontWeight.w700,
                                fontSize: 18,
                              ),
                            ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.setupAddPhoto,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                              color: Color(0xFF1A1A1A),
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            l10n.setupPhotoHint,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.grey500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              AppTextField(
                controller: name,
                label: l10n.fullName,
                required: true,
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: 16),
              AppTextField(
                controller: email,
                label: l10n.emailAddress,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                suffix: const Icon(Icons.mail_outline_rounded, size: 20),
              ),
              const SizedBox(height: 16),
              Text(
                l10n.city,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: AppColors.black,
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: city,
                style: AppTextStyles.input,
                icon: const Icon(Icons.keyboard_arrow_down_rounded),
                decoration: const InputDecoration(),
                items: [
                  for (final c in cities)
                    DropdownMenuItem(
                      value: c,
                      child: Text(tr(c), style: AppTextStyles.input),
                    ),
                ],
                onChanged: (v) {
                  if (v != null) onCity(v);
                },
              ),
              const SizedBox(height: 18),
              InfoBanner(message: l10n.setupNameMatchHint),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(20, 8, 20, 16 + bottomInset),
          child: PrimaryPillButton(
            label: l10n.setupContinueDocuments,
            onPressed: onContinue,
            loading: loading,
          ),
        ),
      ],
    );
  }
}
