part of 'order_trip_page.dart';

class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.onBack,
    required this.progress,
    required this.dropoffs,
    required this.dropoffIndex,
  });

  final String title;
  final VoidCallback onBack;
  final TripStep progress;
  final int dropoffs;
  final int dropoffIndex;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 16, 4),
      child: Column(
        children: [
          Row(
            children: [
              IconButton.filledTonal(
                onPressed: onBack,
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.white,
                  foregroundColor: AppColors.grey900,
                ),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 18,
                    color: AppColors.grey900,
                  ),
                ),
              ),
            ],
          ),
          if (progress != TripStep.offer && progress != TripStep.complete) ...[
            const SizedBox(height: 8),
            TripProgressBar(
              step: progress,
              dropoffCount: dropoffs,
              dropoffIndex: dropoffIndex,
            ),
          ],
        ],
      ),
    );
  }
}
