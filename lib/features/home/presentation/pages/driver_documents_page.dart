import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/tr.dart';
import '../../../../core/theme/app_colors.dart';
import '../providers/driver_profile_detail_provider.dart';
import '../widgets/profile_subpage_header.dart';

/// Read-only list of the documents the driver submitted at sign-up.
class DriverDocumentsPage extends ConsumerWidget {
  const DriverDocumentsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                  final docs = <(String, String?)>[
                    (tr('Personal photo'), d.personalPhotoUrl),
                    (tr('National ID (front)'), d.nationalIdFrontUrl),
                    (tr('National ID (back)'), d.nationalIdBackUrl),
                    (tr('Driving license'), d.licenseFrontUrl),
                    (tr('Vehicle registration'), d.vehicle?.documentUrl),
                    (tr('Vehicle photo'), d.vehicle?.vehicleImageUrl),
                  ];
                  return RefreshIndicator(
                    onRefresh: () async =>
                        ref.refresh(driverProfileDetailProvider.future),
                    child: ListView(
                      padding: EdgeInsets.fromLTRB(20, 12, 20, 24 + bottom),
                      children: [
                        for (final (label, url) in docs)
                          _DocCard(label: label, url: url),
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
  const _DocCard({required this.label, required this.url});

  final String label;
  final String? url;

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
        ],
      ),
    );
  }
}
