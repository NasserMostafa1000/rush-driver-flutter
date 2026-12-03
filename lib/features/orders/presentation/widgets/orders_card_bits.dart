part of 'orders_list_cards.dart';

class _MiniMap extends StatelessWidget {
  const _MiniMap({required this.order});
  final DriverOrder order;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final pick = order.pickupStop;
    final center = (pick?.pickupLat != null && pick?.pickupLng != null)
        ? LatLng(pick!.pickupLat!, pick.pickupLng!)
        : const LatLng(25.0805, 55.1403);
    final markers = <RushMapMarker>[
      RushMapMarker(point: center, icon: Icons.storefront_rounded),
      for (final d in order.details)
        if (d.dropoffLat != null && d.dropoffLng != null)
          RushMapMarker(
            point: LatLng(d.dropoffLat!, d.dropoffLng!),
            icon: Icons.location_on_rounded,
            color: AppColors.primaryDark,
          ),
    ];
    return RushMap(
      center: center,
      height: 140,
      markers: markers,
      badge: order.receiverCount > 1
          ? l10n.ordersDropOffsCount(order.receiverCount)
          : l10n.ordersLiveMap,
    );
  }
}

class _Stop extends StatelessWidget {
  const _Stop({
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
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: AppColors.primarySoft,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: AppColors.primaryDeep),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
              Text(
                subtitle,
                style: const TextStyle(color: AppColors.grey500, fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.done,
    required this.title,
    required this.subtitle,
    this.current = false,
  });

  final bool done;
  final bool current;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            done
                ? Icons.check_circle
                : current
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
            size: 18,
            color: done || current ? AppColors.primary : AppColors.grey300,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
                Text(
                  subtitle,
                  style: const TextStyle(color: AppColors.grey500, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.color,
    this.textColor = AppColors.primaryDeep,
  });

  final String label;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontWeight: FontWeight.w800,
          fontSize: 11,
          color: textColor,
        ),
      ),
    );
  }
}

BoxDecoration _cardDeco() => BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: AppColors.grey200),
      boxShadow: [
        BoxShadow(
          color: AppColors.black.withValues(alpha: 0.04),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ],
    );
