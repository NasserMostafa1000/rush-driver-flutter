part of 'order_trip_page.dart';

class _TripMap extends StatelessWidget {
  const _TripMap({
    required this.order,
    required this.phase,
    this.dropoffIndex = 0,
  });

  final DriverOrder order;
  final TripStep phase;
  final int dropoffIndex;

  @override
  Widget build(BuildContext context) {
    final first = order.details.isEmpty ? null : order.details.first;
    final drop = order.details.isEmpty
        ? null
        : order.details[dropoffIndex.clamp(0, order.details.length - 1)];

    final pickup = (first?.pickupLat != null && first?.pickupLng != null)
        ? LatLng(first!.pickupLat!, first.pickupLng!)
        : const LatLng(25.0805, 55.1403);
    final dropPt = (drop?.dropoffLat != null && drop?.dropoffLng != null)
        ? LatLng(drop!.dropoffLat!, drop.dropoffLng!)
        : LatLng(pickup.latitude + 0.02, pickup.longitude + 0.02);

    final markers = <RushMapMarker>[
      RushMapMarker(point: pickup, icon: Icons.storefront_rounded),
      for (var i = 0; i < order.details.length; i++)
        if (order.details[i].dropoffLat != null &&
            order.details[i].dropoffLng != null)
          RushMapMarker(
            point: LatLng(
              order.details[i].dropoffLat!,
              order.details[i].dropoffLng!,
            ),
            icon: Icons.location_on_rounded,
            color: i == dropoffIndex
                ? AppColors.primaryDark
                : AppColors.primaryLight,
          ),
    ];

    final route = <LatLng>[
      pickup,
      for (final d in order.details)
        if (d.dropoffLat != null && d.dropoffLng != null)
          LatLng(d.dropoffLat!, d.dropoffLng!),
    ];

    final badge = phase == TripStep.toDropoff
        ? 'To ${drop?.dropoffAddress.split(',').first ?? 'drop-off'}'
        : 'To ${first?.storeName ?? first?.pickupAddress.split(',').first ?? 'pickup'}';

    return RushMap(
      center: phase == TripStep.toDropoff ? dropPt : pickup,
      height: 200,
      markers: markers,
      route: route.length >= 2 ? route : [pickup, dropPt],
      badge: badge,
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
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.grey200),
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
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppColors.primaryDeep, size: 20),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              Text(
                subtitle,
                style: const TextStyle(color: AppColors.grey500, fontSize: 13),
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
