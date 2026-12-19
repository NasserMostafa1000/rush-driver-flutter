import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/asset_paths.dart';
import '../../../../core/constants/storage_keys.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/helpers/image_source_sheet.dart';
import '../../../../core/localization/tr.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../authentication/domain/entities/vehicle_kind.dart';
import '../../../authentication/presentation/providers/driver_profile_providers.dart';
import '../../../home/presentation/providers/home_providers.dart';
import '../../../profile/presentation/providers/driver_profile_card_provider.dart';
import '../../../profile/presentation/providers/driver_profile_detail_provider.dart';
import '../../../profile/presentation/widgets/profile_subpage_header.dart';

part 'edit_vehicle_color_picker.dart';
part 'edit_vehicle_doc_tile.dart';
part 'edit_vehicle_form.dart';

/// Figma "Your vehicle" — POST /driver/vehicle.
class EditVehiclePage extends ConsumerStatefulWidget {
  const EditVehiclePage({super.key});

  @override
  ConsumerState<EditVehiclePage> createState() => _EditVehiclePageState();
}

class _EditVehiclePageState extends ConsumerState<EditVehiclePage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _model;
  late final TextEditingController _color;
  late final TextEditingController _plate;

  VehicleKind _kind = VehicleKind.motorcycle;
  bool _plateUnlocked = false;
  bool _saving = false;
  bool _hydrated = false;
  File? _document;
  File? _vehicleImage;
  File? _license;
  VehicleKind? _approvedKind;
  String? _documentUrl;

  @override
  void initState() {
    super.initState();
    _model = TextEditingController();
    _color = TextEditingController();
    _plate = TextEditingController();
  }

  @override
  void dispose() {
    _model.dispose();
    _color.dispose();
    _plate.dispose();
    super.dispose();
  }

  void _hydrate(DriverProfileDetail detail) {
    if (_hydrated) return;
    _hydrated = true;
    final v = detail.vehicle;
    if (v == null) return;
    _kind = v.transportation;
    _approvedKind = v.transportation;
    _model.text = v.model ?? '';
    _color.text = v.color ?? '';
    _plate.text = v.plateNumber ?? '';
    _documentUrl = v.documentUrl;
  }

  String _maskedPlate(String plate) {
    final t = plate.trim();
    if (t.length <= 3) return t;
    return '••• ${t.substring(t.length - 3)}';
  }

  Future<void> _replaceDocument() async {
    final file = await showImageSourceSheet(context);
    if (file == null || !mounted) return;
    setState(() => _document = file);
  }

  Future<void> _pickVehiclePhoto() async {
    final file = await showImageSourceSheet(context);
    if (file == null || !mounted) return;
    setState(() => _vehicleImage = file);
  }

  Future<void> _pickLicense() async {
    final file = await showImageSourceSheet(context);
    if (file == null || !mounted) return;
    setState(() => _license = file);
  }

  Future<void> _viewDocument() async {
    final url = _documentUrl;
    if (url == null || url.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: url));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(tr('Document link copied'))),
    );
  }

  Future<void> _changeKind(VehicleKind v) async {
    if (v == _kind) return;
    if (v == _approvedKind) {
      setState(() {
        _kind = v;
        _vehicleImage = null;
        _license = null;
      });
      return;
    }
    final photo = await showVehicleSwitchDialog(context, v);
    if (photo == null || !mounted) return;
    setState(() {
      _kind = v;
      _vehicleImage = photo;
      _plateUnlocked = true;
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final switching = _approvedKind != null && _kind != _approvedKind;
    if (switching && _vehicleImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content:
              Text(tr('Upload a vehicle photo that shows the plate number')),
        ),
      );
      return;
    }
    if (switching && _kind == VehicleKind.car && _document == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr('Upload the car registration document'))),
      );
      return;
    }
    if (switching && _kind == VehicleKind.car && _license == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr('Upload your car driving license'))),
      );
      return;
    }
    setState(() => _saving = true);

    try {
      final repo = ref.read(driverProfileRepositoryProvider);
      await repo.uploadVehicle(
        transportation: _kind.apiCode,
        model: _model.text.trim(),
        plateNumber: _plate.text.trim(),
        color: _color.text.trim(),
        vehicleImage: _vehicleImage,
        document: _document,
      );
      if (_license != null) {
        await repo.uploadDocuments(drivingLicenseFront: _license);
      }

      final reviewed =
          ref.read(driverProfileDetailProvider).valueOrNull?.verified == true;
      // Approved drivers keep their current vehicle until the admin approves.
      if (!reviewed) {
        ref.read(sharedPreferencesProvider).setString(
              StorageKeys.driverVehicleKind,
              _kind.apiCode,
            );
      }
      ref.invalidate(driverVehicleKindProvider);
      ref.invalidate(driverProfileDetailProvider);
      ref.invalidate(driverProfileCardProvider);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            reviewed
                ? tr(
                    'Sent to the admin for review. Your current vehicle stays active until approval.',
                  )
                : tr('Vehicle changes saved'),
          ),
        ),
      );
      setState(() {
        _document = null;
        _vehicleImage = null;
        _license = null;
        _plateUnlocked = false;
      });
    } on ServerException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr(e.message))),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final detailAsync = ref.watch(driverProfileDetailProvider);
    detailAsync.whenData(_hydrate);
    final bottom = MediaQuery.paddingOf(context).bottom;
    final approved = detailAsync.valueOrNull?.verified == true;
    final heroAsset = _kind == VehicleKind.motorcycle
        ? AssetPaths.homeVehicleMotorcycle
        : AssetPaths.homeVehicleCar;

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: SafeArea(
        child: detailAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Center(child: Text('$e')),
          data: (_) {
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 4, 16, 0),
                  child: ProfileSubpageHeader(title: tr('Your vehicle')),
                ),
                Expanded(
                  child: Form(
                    key: _formKey,
                    child: ListView(
                      padding: EdgeInsets.fromLTRB(20, 12, 20, 24 + bottom),
                      children: [
                        _VehicleForm(
                          heroAsset: heroAsset,
                          kind: _kind,
                          approved: approved,
                          onKindChanged: _changeKind,
                          vehiclePhotoReady: _vehicleImage != null,
                          onPickVehiclePhoto: _pickVehiclePhoto,
                          showLicense: _kind == VehicleKind.car &&
                              _approvedKind != null &&
                              _approvedKind != VehicleKind.car,
                          licenseReady: _license != null,
                          onPickLicense: _pickLicense,
                          model: _model,
                          color: _color,
                          plate: _plate,
                          plateUnlocked: _plateUnlocked,
                          onUnlockPlate: () =>
                              setState(() => _plateUnlocked = true),
                          plateHint: !_plateUnlocked && _plate.text.isNotEmpty
                              ? 'Showing ${_maskedPlate(_plate.text)} — tap pencil to edit'
                              : null,
                          documentSubtitle: _document != null
                              ? tr('New file ready to upload')
                              : (_documentUrl == null
                                  ? tr('Add registration document')
                                  : tr('On file')),
                          documentVerified: _documentUrl != null || approved,
                          onViewDocument:
                              _documentUrl == null ? null : _viewDocument,
                          onReplaceDocument: _replaceDocument,
                          saving: _saving,
                          onSave: _save,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
