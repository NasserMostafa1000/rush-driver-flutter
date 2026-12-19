import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/helpers/image_source_sheet.dart';
import '../../../../core/localization/tr.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../authentication/presentation/providers/driver_profile_providers.dart';
import '../providers/driver_profile_card_provider.dart';
import '../providers/driver_profile_detail_provider.dart';
import '../widgets/profile_subpage_header.dart';

/// Which personal document a card uploads (POST /driver/documents).
enum _DocSlot { personalPhoto, idFront, idBack, license, vehicle }

/// The driver's documents. Each one can be replaced — needed after a
/// rejection or when the admin asks for a fix. Vehicle files open the
/// vehicle page (they are sent together with the vehicle details).
class DriverDocumentsPage extends ConsumerStatefulWidget {
  const DriverDocumentsPage({super.key});

  @override
  ConsumerState<DriverDocumentsPage> createState() =>
      _DriverDocumentsPageState();
}

class _DriverDocumentsPageState extends ConsumerState<DriverDocumentsPage> {
  _DocSlot? _uploading;

  Future<void> _replace(_DocSlot slot) async {
    if (slot == _DocSlot.vehicle) {
      await context.push(RoutePaths.editVehicle);
      ref.invalidate(driverProfileDetailProvider);
      return;
    }
    final file = await showImageSourceSheet(context);
    if (file == null || !mounted) return;
    setState(() => _uploading = slot);
    try {
      await ref.read(driverProfileRepositoryProvider).uploadDocuments(
            personalPhoto: slot == _DocSlot.personalPhoto ? file : null,
            nationalIdFront: slot == _DocSlot.idFront ? file : null,
            nationalIdBack: slot == _DocSlot.idBack ? file : null,
            drivingLicenseFront: slot == _DocSlot.license ? file : null,
          );
      ref.invalidate(driverProfileDetailProvider);
      ref.invalidate(driverProfileCardProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr('Document updated'))),
      );
    } on ServerException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(tr(e.message))));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _uploading = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(driverProfileDetailProvider);
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 16, 0),
              child: ProfileSubpageHeader(title: tr('Documents')),
            ),
            Expanded(
              child: async.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text('$e')),
                data: (d) {
                  final docs = <(String, String?, _DocSlot)>[
                    (
                      tr('Personal photo'),
                      d.personalPhotoUrl,
                      _DocSlot.personalPhoto,
                    ),
                    (
                      tr('National ID (front)'),
                      d.nationalIdFrontUrl,
                      _DocSlot.idFront,
                    ),
                    (
                      tr('National ID (back)'),
                      d.nationalIdBackUrl,
                      _DocSlot.idBack,
                    ),
                    (
                      tr('Driving license'),
                      d.licenseFrontUrl,
                      _DocSlot.license,
                    ),
                    (
                      tr('Vehicle registration'),
                      d.vehicle?.documentUrl,
                      _DocSlot.vehicle,
                    ),
                    (
                      tr('Vehicle photo'),
                      d.vehicle?.vehicleImageUrl,
                      _DocSlot.vehicle,
                    ),
                  ];
                  return RefreshIndicator(
                    onRefresh: () async =>
                        ref.refresh(driverProfileDetailProvider.future),
                    child: ListView(
                      padding: EdgeInsets.fromLTRB(20, 12, 20, 24 + bottom),
                      children: [
                        for (final (label, url, slot) in docs)
                          _DocCard(
                            label: label,
                            url: url,
                            busy: _uploading == slot,
                            onReplace: _uploading == null
                                ? () => _replace(slot)
                                : null,
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DocCard extends StatelessWidget {
  const _DocCard({
    required this.label,
    required this.url,
    required this.busy,
    required this.onReplace,
  });

  final String label;
  final String? url;
  final bool busy;
  final VoidCallback? onReplace;

  @override
  Widget build(BuildContext context) {
    final has = url != null && url!.isNotEmpty;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.grey200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.black,
                  ),
                ),
              ),
              Text(
                has ? tr('Uploaded') : tr('Not uploaded'),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: has ? AppColors.primaryDeep : AppColors.grey500,
                ),
              ),
            ],
          ),
          if (has) ...[
            const SizedBox(height: 10),
            GestureDetector(
              onTap: () => showDialog<void>(
                context: context,
                builder: (_) => Dialog(
                  child: InteractiveViewer(child: Image.network(url!)),
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  url!,
                  height: 160,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    height: 60,
                    alignment: Alignment.center,
                    color: AppColors.grey200,
                    child: const Icon(Icons.description_outlined),
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onReplace,
              style: OutlinedButton.styleFrom(shape: const StadiumBorder()),
              icon: busy
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(
                      has ? Icons.refresh_rounded : Icons.upload_rounded,
                      size: 18,
                    ),
              label: Text(has ? tr('Replace') : tr('Upload')),
            ),
          ),
        ],
      ),
    );
  }
}

