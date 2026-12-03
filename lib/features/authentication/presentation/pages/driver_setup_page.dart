import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/storage_keys.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/helpers/image_pick_helper.dart';
import '../../../../core/helpers/image_source_sheet.dart';
import '../../../../core/helpers/name_helpers.dart';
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

/// 3-step driver profile setup after registration.
class DriverSetupPage extends ConsumerStatefulWidget {
  const DriverSetupPage({super.key});

  @override
  ConsumerState<DriverSetupPage> createState() => _DriverSetupPageState();
}

class _DriverSetupPageState extends ConsumerState<DriverSetupPage> {
  final _page = PageController();
  int _step = 0;
  bool _busy = false;

  final _name = TextEditingController();
  final _email = TextEditingController();
  String _city = 'Dubai';
  File? _profilePhoto;

  File? _personalPhoto;
  File? _licenseFront;
  VehicleKind? _vehicle;
  final _plate = TextEditingController();
  File? _vehiclePhoto;

  final _nationalId = TextEditingController();
  File? _idFront;
  File? _idBack;
  File? _faceScan;
  bool _idFrontUploaded = false;
  bool _idBackUploaded = false;
  bool _uploadingIdDoc = false;

  /// Cloudflare R2 object keys returned by the API (store these in DB).
  DriverUploadPaths _paths = const DriverUploadPaths();

  static const _cities = [
    'Dubai',
    'Abu Dhabi',
    'Sharjah',
    'Ajman',
    'Ras Al Khaimah',
    'Fujairah',
    'Umm Al Quwain',
  ];

  late final DriverSetupUploader _uploader;

  @override
  void initState() {
    super.initState();
    _uploader = DriverSetupUploader(ref);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = ref.read(currentUserProvider);
      if (user == null || !mounted) return;
      // Create Account registers a provisional 'Rush Captain' user; never
      // show that placeholder (or an empty email) as pre-filled data.
      final name = user.name.trim();
      final email = user.email?.trim() ?? '';
      setState(() {
        if (name.isNotEmpty && name != 'Rush Captain') _name.text = name;
        if (email.isNotEmpty) _email.text = email;
      });
    });
  }

  @override
  void dispose() {
    _page.dispose();
    _name.dispose();
    _email.dispose();
    _plate.dispose();
    _nationalId.dispose();
    super.dispose();
  }

  void _go(int step) {
    setState(() => _step = step);
    _page.animateToPage(
      step,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  void _back() {
    if (_busy) return;
    if (_step == 0) {
      if (context.canPop()) {
        context.pop();
      } else {
        context.go(RoutePaths.login);
      }
      return;
    }
    _go(_step - 1);
  }

  void _toast(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _pick(void Function(File file) apply) async {
    final file = await showImageSourceSheet(context);
    if (file == null || !mounted) return;
    setState(() => apply(file));
  }

  Future<void> _pickCamera(void Function(File file) apply) async {
    final file = await ImagePickHelper.fromCamera();
    if (file == null || !mounted) return;
    setState(() => apply(file));
  }

  /// Upload national ID front/back as soon as the user picks them (draft on server).
  Future<void> _pickAndUploadId({required bool front}) async {
    final file = await showImageSourceSheet(context);
    if (file == null || !mounted) return;
    setState(() {
      if (front) {
        _idFront = file;
        _idFrontUploaded = false;
      } else {
        _idBack = file;
        _idBackUploaded = false;
      }
      _uploadingIdDoc = true;
    });
    try {
      _paths = await _uploader.uploadIdDocument(
        front: front ? file : null,
        back: front ? null : file,
        current: _paths,
      );
      if (!mounted) return;
      setState(() {
        if (front) {
          _idFrontUploaded = true;
        } else {
          _idBackUploaded = true;
        }
      });
    } catch (e) {
      if (mounted) {
        _toast(DriverSetupUploader.errorMessage(e));
        setState(() {
          if (front) {
            _idFront = null;
            _idFrontUploaded = false;
          } else {
            _idBack = null;
            _idBackUploaded = false;
          }
        });
      }
    } finally {
      if (mounted) setState(() => _uploadingIdDoc = false);
    }
  }

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } catch (e) {
      if (mounted) _toast(DriverSetupUploader.errorMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _nextFromStep1() async {
    if (_name.text.trim().isEmpty) {
      _toast(context.l10n.fieldRequired);
      return;
    }
    await _run(() async {
      _paths = await _uploader.saveStep1(
        name: _name.text.trim(),
        city: _city,
        profilePhoto: _profilePhoto,
        current: _paths,
      );
      if (mounted) _go(1);
    });
  }

  Future<void> _nextFromStep2() async {
    if (_vehicle == null) {
      _toast(context.l10n.setupPickVehicle);
      return;
    }
    if (_plate.text.trim().isEmpty) {
      _toast(context.l10n.setupEnterPlate);
      return;
    }
    await _run(() async {
      _paths = await _uploader.saveStep2(
        vehicle: _vehicle!,
        plate: _plate.text.trim(),
        personalPhoto: _personalPhoto,
        licenseFront: _licenseFront,
        vehiclePhoto: _vehiclePhoto,
        current: _paths,
      );
      if (mounted) _go(2);
    });
  }

  Future<void> _finish() async {
    if (_nationalId.text.trim().isEmpty) {
      _toast(context.l10n.setupEnterNationalId);
      return;
    }
    if (_uploadingIdDoc) {
      _toast(context.l10n.setupUploadingDocsWait);
      return;
    }
    await _run(() async {
      _paths = await _uploader.saveStep3(
        nationalId: _nationalId.text.trim(),
        // Already uploaded on pick — only resend if upload failed earlier.
        idFront: _idFrontUploaded ? null : _idFront,
        idBack: _idBackUploaded ? null : _idBack,
        faceScan: _faceScan,
        personalPhoto: null,
        current: _paths,
      );
      final prefs = ref.read(sharedPreferencesProvider);
      await prefs.setBool(StorageKeys.driverSetupCompleted, true);
      if (_vehicle != null) {
        await prefs.setString(
          StorageKeys.driverVehicleKind,
          _vehicle!.apiCode,
        );
      }
      if (!mounted) return;
      final l10n = context.l10n;
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.setupPendingApprovalTitle),
          content: Text(l10n.setupPendingApprovalBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text(l10n.setupPendingApprovalGotIt),
            ),
          ],
        ),
      );
      if (!mounted) return;
      context.go(RoutePaths.home);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: AppColors.white,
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
                    cities: _cities,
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
