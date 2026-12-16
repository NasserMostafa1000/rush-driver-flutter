part of 'order_trip_page.dart';

String _paymentLabel(DriverOrder o) => o.cashToCollect == null
    ? tr('Prepaid · No cash to collect')
    : '${tr('Collect')} ${Formatters.money(o.cashToCollect!)} ${tr('in cash')}';

/// Full written address of a stop, opened by tapping its map icon.
void _showStopInfo(BuildContext context, TripStop s) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.white,
    builder: (_) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.isPickup ? tr('Pickup') : tr('Drop-off'),
              style: const TextStyle(color: AppColors.grey500),
            ),
            const SizedBox(height: 6),
            Text(
              s.name,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.black,
              ),
            ),
            const SizedBox(height: 6),
            Text(s.address, style: const TextStyle(color: AppColors.black)),
            if (s.notes?.trim().isNotEmpty ?? false) ...[
              const SizedBox(height: 10),
              Text(
                s.notes!,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppColors.primaryDeep,
                ),
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

/// All stops, with the line running through the ones still to visit.
class _TripMap extends ConsumerWidget {
  const _TripMap({required this.order, required this.target});

  final DriverOrder order;
  final TripStop target;

  static LatLng? _point(TripStop s) =>
      s.lat == null || s.lng == null ? null : LatLng(s.lat!, s.lng!);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The driver's own car/motorcycle, live, so the map moves with the trip.
    final me = ref.watch(driverLivePositionProvider).valueOrNull;
    final markers = <RushMapMarker>[
      if (me != null)
        RushMapMarker(
          point: me,
          icon: Icons.navigation_rounded,
          color: AppColors.primary,
          kind: ref.watch(driverMarkerKindProvider),
        ),
      for (final s in order.stops)
        if (_point(s) != null)
          RushMapMarker(
            point: _point(s)!,
            icon: s.isPickup && order.pickupIsStore
                ? Icons.storefront_rounded
                : Icons.location_on_rounded,
            color: s == target ? AppColors.primaryDark : AppColors.primaryLight,
            kind: s.isPickup && order.pickupIsStore
                ? MapMarkerKind.store
                : MapMarkerKind.person,
            onTap: () => _showStopInfo(context, s),
          ),
    ];
    // Street route from the driver to the stop he is heading to.
    final route = driverStreetLine(ref, me, _point(target));

    return RushMap(
      heading: ref.watch(driverHeadingProvider).valueOrNull,
      // Follow the driver; before the first GPS fix show the next stop.
      center: me ?? _point(target) ?? const LatLng(25.0805, 55.1403),
      height: 290,
      markers: markers,
      route: route.length >= 2 ? route : const [],
      badge: '${tr('To')} ${target.name}',
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE3EBDD)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0A244700),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _AddrRow extends StatelessWidget {
  const _AddrRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: const Color(0xFFF0F6E7),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: const Color(0xFF245501), size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  height: 1.4,
                  color: Color(0xFF183A17),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: const TextStyle(
                  color: Color(0xFF71806B),
                  fontSize: 11,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  _DashedBorderPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    const dash = 7.0;
    const gap = 5.0;
    final path = ui.Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          const Radius.circular(16),
        ),
      );
    for (final metric in path.computeMetrics()) {
      var dist = 0.0;
      while (dist < metric.length) {
        final next = dist + dash;
        canvas.drawPath(metric.extractPath(dist, next), paint);
        dist = next + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
