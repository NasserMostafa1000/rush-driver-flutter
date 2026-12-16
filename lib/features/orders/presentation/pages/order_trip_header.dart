part of 'order_trip_page.dart';

class _Header extends StatelessWidget {
  const _Header({
    required this.title,
    required this.onBack,
    required this.progress,
    required this.stop,
  });

  final String title;
  final VoidCallback onBack;
  final TripStep progress;
  final TripStop stop;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
      child: Column(
        children: [
          Row(
            children: [
              Material(
                color: AppColors.white,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onBack,
                  child: const SizedBox(
                    width: 34,
                    height: 34,
                    child: Icon(
                      Icons.arrow_back_rounded,
                      size: 19,
                      color: Color(0xFF183A17),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    color: Color(0xFF183A17),
                  ),
                ),
              ),
            ],
          ),
          if (progress != TripStep.offer && progress != TripStep.complete) ...[
            const SizedBox(height: 8),
            TripProgressBar(
              step: progress,
              stop: stop,
            ),
          ],
        ],
      ),
    );
  }
}
