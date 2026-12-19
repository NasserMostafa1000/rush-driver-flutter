import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/localization/tr.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../authentication/data/datasources/driver_status_remote_data_source.dart';
import '../../../profile/presentation/providers/driver_profile_detail_provider.dart';

/// Shows the admin's decision on the driver's details: a change request with
/// its reason, a rejection, or edits waiting for approval.
class HomeVerificationBanner extends ConsumerWidget {
  const HomeVerificationBanner({super.key});

  static const _labels = {
    'name': 'Name',
    'national_id_number': 'Emirates ID number',
    'national_id_front': 'Emirates ID (front)',
    'national_id_back': 'Emirates ID (back)',
    'personal_photo': 'Personal photo',
    'driving_license': 'Driving license',
    'vehicle': 'Vehicle details',
    'vehicle_image': 'Vehicle photo',
    'vehicle_document': 'Vehicle registration',
    'emergency_contact': 'Emergency contact',
    'bank': 'Bank details',
  };

  static const _vehicleFields = {
    'vehicle',
    'vehicle_image',
    'vehicle_document',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final d = ref.watch(driverProfileDetailProvider).valueOrNull;
    if (d == null) return const SizedBox.shrink();

    if (d.status == 'changes_requested' || d.status == 'rejected') {
      final vehicleOnly = d.requestedFields.isNotEmpty &&
          d.requestedFields.every(_vehicleFields.contains);
      return _Card(
        color: const Color(0xFFFFF4E5),
        border: const Color(0xFFF5C98B),
        icon: Icons.edit_note_rounded,
        iconColor: const Color(0xFFB45309),
        title: d.status == 'rejected'
            ? tr('Your account was not approved')
            : tr('Please update your details'),
        children: [
          if ((d.verificationNote ?? '').trim().isNotEmpty)
            Text(
              '${tr('Reason')}: ${d.verificationNote!.trim()}',
              style: const TextStyle(fontSize: 13, color: Color(0xFF183A17)),
            ),
          if (d.requestedFields.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              tr('What needs to be fixed'),
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Color(0xFF183A17),
              ),
            ),
            const SizedBox(height: 4),
            for (final f in d.requestedFields)
              Text(
                '• ${tr(_labels[f] ?? f)}',
                style: const TextStyle(fontSize: 12, color: Color(0xFF71806B)),
              ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => context.push(_updateRoute(d.requestedFields, vehicleOnly)),
                  style: OutlinedButton.styleFrom(shape: const StadiumBorder()),
                  child: Text(tr('Update details')),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton(
                  onPressed: () => _resubmit(context, ref),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF6B9608),
                    shape: const StadiumBorder(),
                  ),
                  child: Text(tr('Send for review')),
                ),
              ),
            ],
          ),
        ],
      );
    }

    if (d.hasPendingChanges) {
      return _Card(
        color: const Color(0xFFF0F6E7),
        border: const Color(0xFFE3EBDD),
        icon: Icons.hourglass_top_rounded,
        iconColor: const Color(0xFF245501),
        title: tr('Your changes are under review'),
        children: [
          Text(
            tr('Your current details stay active until the admin approves the changes.'),
            style: const TextStyle(fontSize: 12, color: Color(0xFF71806B)),
          ),
        ],
      );
    }

    if (d.status == 'under_review') {
      return _Card(
        color: const Color(0xFFF0F6E7),
        border: const Color(0xFFE3EBDD),
        icon: Icons.hourglass_top_rounded,
        iconColor: const Color(0xFF245501),
        title: tr('Waiting for approval'),
        children: [
          Text(
            tr('We will notify you once your account is approved.'),
            style: const TextStyle(fontSize: 12, color: Color(0xFF71806B)),
          ),
        ],
      );
    }

    return const SizedBox.shrink();
  }

  static const _profileFields = {
    'name',
    'national_id_number',
    'emergency_contact',
    'bank',
  };

  /// Documents page when files must be redone (or no field was named, as in
  /// a plain rejection); vehicle or profile page when only those changed.
  static String _updateRoute(List<String> fields, bool vehicleOnly) {
    if (vehicleOnly) return RoutePaths.editVehicle;
    if (fields.isNotEmpty && fields.every(_profileFields.contains)) {
      return RoutePaths.editProfile;
    }
    return RoutePaths.documents;
  }

  Future<void> _resubmit(BuildContext context, WidgetRef ref) async {
    try {
      final res = await ref.read(driverStatusRemoteProvider).submit();
      ApiResponse.requireOk(res);
      ref.invalidate(driverProfileDetailProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr('Sent for review'))),
        );
      }
    } on Object catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.color,
    required this.border,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.children,
  });

  final Color color;
  final Color border;
  final IconData icon;
  final Color iconColor;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF183A17),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }
}
