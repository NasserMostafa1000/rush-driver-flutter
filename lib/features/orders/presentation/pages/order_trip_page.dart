import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/asset_paths.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/helpers/formatters.dart';
import '../../../../core/helpers/name_helpers.dart';
import '../../../../core/localization/api_messages.dart';
import '../../../../core/localization/tr.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../shared/widgets/primary_button.dart';
import '../../../../shared/widgets/rush_map.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../../availability/presentation/providers/driver_live_position.dart';
import '../../../navigation/presentation/driver_street_route.dart';
import '../../../navigation/presentation/in_app_navigation_page.dart';
import '../../domain/entities/driver_order.dart';
import '../../domain/entities/trip_stop.dart';
import '../providers/driver_orders_providers.dart';
import '../providers/order_trip_providers.dart';
import '../widgets/trip_progress_bar.dart';

part 'order_trip_chrome.dart';
part 'order_trip_complete_step.dart';
part 'order_trip_confirm_step.dart';
part 'order_trip_header.dart';
part 'order_trip_info_card.dart';
part 'order_trip_nav_step.dart';
part 'order_trip_offer_step.dart';
part 'order_trip_otp_step.dart';
part 'order_trip_proof_step.dart';

class OrderTripPage extends ConsumerStatefulWidget {
  const OrderTripPage({
    super.key,
    required this.orderId,
    this.fromOffer = false,
  });

  final String orderId;
  final bool fromOffer;

  @override
  ConsumerState<OrderTripPage> createState() => _OrderTripPageState();
}

class _OrderTripPageState extends ConsumerState<OrderTripPage> {
  final _otp = List.generate(6, (_) => TextEditingController());
  final _otpFocus = List.generate(6, (_) => FocusNode());

  ({String orderId, bool fromOffer}) get _arg =>
      (orderId: widget.orderId, fromOffer: widget.fromOffer);

  @override
  void dispose() {
    for (final c in _otp) {
      c.dispose();
    }
    for (final f in _otpFocus) {
      f.dispose();
    }
    super.dispose();
  }

  Future<void> _snack(String? err) async {
    if (err == null || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(localizeApiMessage(context.l10n, err))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final trip = ref.watch(orderTripProvider(_arg));
    // Taken by another driver, cancelled or expired while on this screen.
    ref.listen(endedOfferProvider, (_, ended) {
      if (!ended.contains(widget.orderId)) return;
      final step = ref.read(orderTripProvider(_arg))?.step;
      if (step != null && step != TripStep.offer) return;
      _snack('order_unavailable');
      context.go(RoutePaths.home);
    });
    if (trip == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FBF6),
      body: SafeArea(
        child: Column(
          children: [
            _Header(
              title: _title(trip),
              onBack: () => context.pop(),
              progress: trip.step,
              stop: trip.stop,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  if (_queuedPlace(trip) case final place?)
                    _QueuedNotice(place: place)
                  else
                    switch (trip.step) {
                      TripStep.offer => _OfferStep(
                          trip: trip,
                          busy: trip.busy,
                          onAccept: () async {
                            final err = await ref
                                .read(orderTripProvider(_arg).notifier)
                                .accept();
                            // An ended offer already closes the page with its message.
                            if (err != 'order_unavailable') await _snack(err);
                          },
                          onDecline: () async {
                            final err = await ref
                                .read(orderTripProvider(_arg).notifier)
                                .reject();
                            if (err != null) {
                              await _snack(err);
                            } else if (context.mounted) {
                              context.go(RoutePaths.home);
                            }
                          },
                        ),
                      TripStep.toPickup => _NavStep(
                          trip: trip,
                          toPickup: true,
                          onArrived: () async {
                            final err = await ref
                                .read(orderTripProvider(_arg).notifier)
                                .arrivedPickup();
                            await _snack(err);
                            if (err == null && context.mounted) {
                              await _showCollectCashAlert(
                                context,
                                trip.order,
                                trip.stop,
                              );
                            }
                          },
                        ),
                      TripStep.confirmPickup => _ConfirmPickupStep(
                          trip: trip,
                          onToggle: (i) => ref
                              .read(orderTripProvider(_arg).notifier)
                              .toggleCheck(i),
                          onContinue: () async {
                            await _snack(
                              await ref
                                  .read(orderTripProvider(_arg).notifier)
                                  .continueToDelivery(),
                            );
                          },
                        ),
                      TripStep.toDropoff => _NavStep(
                          trip: trip,
                          toPickup: false,
                          onArrived: () async {
                            final err = await ref
                                .read(orderTripProvider(_arg).notifier)
                                .arrivedDropoff();
                            await _snack(err);
                            if (err == null && context.mounted) {
                              await _showCollectCashAlert(
                                context,
                                trip.order,
                                trip.stop,
                              );
                            }
                          },
                        ),
                      TripStep.uploadProof => _ProofStep(
                          trip: trip,
                          onCamera: () => ref
                              .read(orderTripProvider(_arg).notifier)
                              .pickProof(camera: true),
                          onGallery: () => ref
                              .read(orderTripProvider(_arg).notifier)
                              .pickProof(camera: false),
                          onClear: () => ref
                              .read(orderTripProvider(_arg).notifier)
                              .clearProof(),
                          onConfirm: () => ref
                              .read(orderTripProvider(_arg).notifier)
                              .goConfirmOtp(),
                          onCancelOrder: () async {
                            final err = await ref
                                .read(orderTripProvider(_arg).notifier)
                                .cancelAfterWait();
                            if (err != null &&
                                err.startsWith('cancelled_with_fee:')) {
                              final fee = err.split(':').last;
                              await _snack(
                                trf(
                                  'Order cancelled. Return fee: AED {fee}',
                                  {'fee': fee},
                                ),
                              );
                              if (context.mounted) context.go(RoutePaths.home);
                              return;
                            }
                            await _snack(err);
                            if (err == null && context.mounted) {
                              context.go(RoutePaths.home);
                            }
                          },
                        ),
                      TripStep.confirmOtp => _OtpStep(
                          trip: trip,
                          controllers: _otp,
                          focusNodes: _otpFocus,
                          onResend: () async => _snack(
                            await ref
                                .read(orderTripProvider(_arg).notifier)
                                .sendCode(),
                          ),
                          onConfirm: () async {
                            final code = _otp.map((c) => c.text).join();
                            final err = await ref
                                .read(orderTripProvider(_arg).notifier)
                                .confirmDelivery(code);
                            await _snack(err);
                            if (err == null && mounted) {
                              for (final c in _otp) {
                                c.clear();
                              }
                            }
                          },
                        ),
                      TripStep.complete => _CompleteStep(
                          trip: trip,
                          driverName: NameHelpers.firstName(
                            ref.watch(currentUserProvider)?.name ??
                                tr('Captain'),
                          ),
                          onHome: () => context.go(RoutePaths.home),
                        ),
                    },
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Place in the queue (2, 3, ...) while this order waits behind the
  /// current trip; null when it is the current trip or an offer.
  int? _queuedPlace(OrderTripState trip) {
    if (trip.step == TripStep.offer || !trip.order.isActive) return null;
    final queued = ref.watch(homeOrdersProvider).queued;
    final i = queued.indexWhere((o) => o.id == trip.order.id);
    return i < 0 ? null : i + 2;
  }

  String _title(OrderTripState trip) {
    return switch (trip.step) {
      TripStep.offer => 'Order #${trip.order.id}',
      TripStep.toPickup => tr('Head to pickup'),
      TripStep.confirmPickup => tr('Confirm pickup'),
      TripStep.toDropoff || TripStep.uploadProof => 'Deliver #${trip.order.id}',
      TripStep.confirmOtp => tr('Confirm the order'),
      TripStep.complete => tr('Delivery complete'),
    };
  }
}

class _QueuedNotice extends StatelessWidget {
  const _QueuedNotice({required this.place});

  final int place;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primarySoft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const Icon(Icons.hourglass_top_rounded, color: AppColors.primaryDeep),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  trf('In your queue: #{place}', {'place': place}),
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                    color: AppColors.grey900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  tr('Finish the orders before it first. It starts automatically when its turn comes.'),
                  style:
                      const TextStyle(color: AppColors.grey600, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
