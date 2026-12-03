part of 'order_trip_page.dart';

class _ProofStep extends StatelessWidget {
  const _ProofStep({
    required this.trip,
    required this.onCamera,
    required this.onGallery,
    required this.onClear,
    required this.onConfirm,
  });

  final OrderTripState trip;
  final VoidCallback onCamera;
  final VoidCallback onGallery;
  final VoidCallback onClear;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    final hasProof = proofFileExists(trip.proofPath);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Image.asset(
            AssetPaths.deliveryHandoff,
            height: 140,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const SizedBox(height: 8),
          ),
        ),
        const SizedBox(height: 16),
        const Icon(
          Icons.photo_camera_rounded,
          color: AppColors.primary,
          size: 36,
        ),
        const SizedBox(height: 8),
        const Text(
          'Upload Delivery Proof',
          textAlign: TextAlign.center,
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20),
        ),
        const SizedBox(height: 4),
        const Text(
          'Add a photo to confirm that the order has been delivered.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.grey500),
        ),
        const SizedBox(height: 16),
        InkWell(
          onTap: onCamera,
          borderRadius: BorderRadius.circular(16),
          child: CustomPaint(
            painter: _DashedBorderPainter(color: AppColors.primary),
            child: Container(
              height: 120,
              alignment: Alignment.center,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.add_photo_alternate_outlined,
                    color: AppColors.primary,
                    size: 32,
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Tap to take a photo',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                  TextButton(
                    onPressed: onGallery,
                    child: const Text('or choose from gallery'),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (hasProof) ...[
          const SizedBox(height: 12),
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  File(trip.proofPath!),
                  height: 120,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              Positioned(
                top: 6,
                right: 6,
                child: IconButton.filled(
                  onPressed: onClear,
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.white,
                    foregroundColor: AppColors.grey800,
                    padding: const EdgeInsets.all(4),
                    minimumSize: const Size(32, 32),
                  ),
                  icon: const Icon(Icons.close, size: 18),
                ),
              ),
            ],
          ),
        ],
        const SizedBox(height: 18),
        ElevatedButton.icon(
          onPressed: hasProof ? onConfirm : null,
          icon: const Icon(Icons.check_rounded, color: AppColors.white),
          label: const Text(
            'Confirm Delivery',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.white,
            disabledBackgroundColor: AppColors.grey300,
            minimumSize: const Size.fromHeight(52),
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(28),
            ),
          ),
        ),
      ],
    );
  }
}
