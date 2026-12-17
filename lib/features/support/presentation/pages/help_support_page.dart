import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/cache/smart_cache.dart';
import '../../../../core/config/env_config.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/localization/tr.dart';
import '../../../../core/network/api_response.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/json_utils.dart';
import '../../../profile/presentation/widgets/profile_subpage_header.dart';

part 'help_support_topics.dart';

class _HelpActiveOrder {
  const _HelpActiveOrder({
    required this.id,
    required this.summary,
  });

  final String id;
  final String summary;
}

final helpActiveOrderProvider =
    FutureProvider.autoDispose<_HelpActiveOrder?>((ref) async {
  keepSmartAlive(ref);
  if (EnvConfig.useMock) {
    return const _HelpActiveOrder(
      id: 'RS-2048',
      summary: 'TBS · City Stars → Mariam Hassan',
    );
  }
  final dio = ref.watch(dioProvider);
  final res = await dio.get<Map<String, dynamic>>(
    ApiConstants.driverOrders,
    queryParameters: {'scope': 'active'},
  );
  final data = ApiResponse.requireOk(res);
  final orders = Json.asList(data['orders']);
  if (orders.isEmpty) return null;
  final o = Json.asMap(orders.first);
  final id = (o['id'] ?? '').toString();
  final details = Json.asList(o['details']);
  String summary = tr('Active delivery');
  if (details.isNotEmpty) {
    final d = Json.asMap(details.first);
    final pickup = (d['pickup_name'] ??
            d['sender_name'] ??
            d['store_name'] ??
            tr('Pickup'))
        .toString();
    final drop = (d['receiver_name'] ?? tr('Customer')).toString();
    summary = '$pickup → $drop';
  }
  return _HelpActiveOrder(id: id, summary: summary);
});

/// Figma "Help & support".
class HelpSupportPage extends ConsumerStatefulWidget {
  const HelpSupportPage({super.key});

  @override
  ConsumerState<HelpSupportPage> createState() => _HelpSupportPageState();
}

class _HelpSupportPageState extends ConsumerState<HelpSupportPage> {
  bool _sending = false;

  Future<void> _openTicket({
    required String issueType,
    required String subject,
    String? orderId,
  }) async {
    setState(() => _sending = true);
    try {
      if (!EnvConfig.useMock) {
        final dio = ref.read(dioProvider);
        final res = await dio.post<Map<String, dynamic>>(
          ApiConstants.supportTickets,
          data: {
            'issue_type': issueType,
            'subject': subject,
            'description': subject,
            if (orderId != null && orderId.isNotEmpty) 'order_id': orderId,
          },
        );
        ApiResponse.requireOk(res);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(tr('Support ticket sent'))),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$e')),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final active = ref.watch(helpActiveOrderProvider);
    final bottom = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 4, 16, 0),
              child: ProfileSubpageHeader(title: tr('Help & support')),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(20, 8, 20, 24 + bottom),
                children: [
                  const Text(
                    "We're here for you",
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 27,
                      letterSpacing: -0.7,
                      color: AppColors.primaryDeep,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    tr('Find an answer or reach the RUSH team.'),
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: AppColors.grey600,
                    ),
                  ),
                  const SizedBox(height: 24),
                  active.when(
                    loading: () => const SizedBox.shrink(),
                    error: (_, __) => const SizedBox.shrink(),
                    data: (order) {
                      if (order == null) return const SizedBox.shrink();
                      return Container(
                        margin: const EdgeInsets.only(bottom: 24),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              trf('Active order · #{id}', {'id': order.id}),
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                const Icon(
                                  Icons.inventory_2_outlined,
                                  color: AppColors.primaryDeep,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        tr('Need help with this delivery?'),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.primaryDeep,
                                        ),
                                      ),
                                      Text(
                                        order.summary,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.grey600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            TextButton(
                              onPressed: _sending
                                  ? null
                                  : () => _openTicket(
                                        issueType: 'order',
                                        subject: trf(
                                            'Help with active order {id}',
                                            {'id': order.id},),
                                        orderId: order.id,
                                      ),
                              child: Text(
                                tr('Get order help →'),
                                style: const TextStyle(
                                    fontWeight: FontWeight.w700,),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  _HelpTopics(
                    sending: _sending,
                    onTicket: ({required issueType, required subject}) =>
                        _openTicket(issueType: issueType, subject: subject),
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
