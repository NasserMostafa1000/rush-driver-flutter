import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/storage_keys.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/helpers/image_pick_helper.dart';
import '../../../../core/helpers/image_source_sheet.dart';
import '../../../../core/helpers/name_helpers.dart';
import '../../../../core/helpers/uae_banks.dart';
import '../../../../core/localization/tr.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/step_progress_header.dart';
import '../../domain/entities/driver_upload_paths.dart';
import '../../domain/entities/vehicle_kind.dart';
import '../providers/auth_providers.dart';
import 'setup/driver_setup_documents_step.dart';
import 'setup/driver_setup_identity_step.dart';
import 'setup/driver_setup_profile_step.dart';
import 'setup/driver_setup_uploader.dart';

part 'driver_setup_logic.dart';

/// 3-step driver profile setup after registration.
class DriverSetupPage extends ConsumerStatefulWidget {
  const DriverSetupPage({super.key});

  @override
  ConsumerState<DriverSetupPage> createState() => _DriverSetupPageState();
}

class _DriverSetupPageState extends _DriverSetupLogic {
  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: SafeArea(
        child: Column(
          children: [
            StepProgressHeader(
              title: l10n.setupTitle,
              step: _step + 1,
              total: 3,
              stepLabel: l10n.setupStepOf(_step + 1, 3),
              trailingLabel: l10n.setupYourProfile,
              onBack: _back,
            ),
            Expanded(
              child: PageView(
                controller: _page,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  DriverSetupProfileStep(
                    firstName: NameHelpers.firstName(_name.text),
                    initials: NameHelpers.initials(_name.text),
                    name: _name,
                    email: _email,
                    city: _city,
                    cities: _DriverSetupLogic._cities,
                    profilePhoto: _profilePhoto,
                    onCity: (c) => setState(() => _city = c),
                    onPhoto: () => _pick((f) => _profilePhoto = f),
                    onContinue: _nextFromStep1,
                    bottomInset: bottom,
                    loading: _busy && _step == 0,
                  ),
                  DriverSetupDocumentsStep(
                    personalPhoto: _personalPhoto,
                    licenseFront: _licenseFront,
                    vehicle: _vehicle,
                    plate: _plate,
                    vehiclePhoto: _vehiclePhoto,
                    onPersonalPhoto: () => _pick((f) => _personalPhoto = f),
                    onLicense: () => _pick((f) => _licenseFront = f),
                    onVehicle: (v) => setState(() => _vehicle = v),
                    onVehiclePhoto: () => _pick((f) => _vehiclePhoto = f),
                    onContinue: _nextFromStep2,
                    bottomInset: bottom,
                    loading: _busy && _step == 1,
                  ),
                  DriverSetupIdentityStep(
                    nationalId: _nationalId,
                    idFront: _idFront,
                    idBack: _idBack,
                    faceScan: _faceScan,
                    onIdFront: () => _pickAndUploadId(front: true),
                    onIdBack: () => _pickAndUploadId(front: false),
                    onFaceScan: () => _pickCamera((f) => _faceScan = f),
                    onContinue: _finish,
                    bottomInset: bottom,
                    loading: (_busy || _uploadingIdDoc) && _step == 2,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
