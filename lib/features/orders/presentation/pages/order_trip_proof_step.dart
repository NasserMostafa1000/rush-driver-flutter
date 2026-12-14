part of 'order_trip_page.dart';

class _ProofStep extends StatefulWidget {
  const _ProofStep({
    required this.trip,
    required this.onCamera,
    required this.onGallery,
    required this.onClear,
    required this.onConfirm,
    this.onCancelOrder,
  });

  final OrderTripState trip;
  final VoidCallback onCamera;
  final VoidCallback onGallery;
  final VoidCallback onClear;
  final VoidCallback onConfirm;
  final VoidCallback? onCancelOrder;

  @override
  State<_ProofStep> createState() => _ProofStepState();
}

class _ProofStepState extends State<_ProofStep> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Duration? get _remaining {
    final started = widget.trip.order.dropoffWaitStartedAt;
    if (started == null) return null;
    final ends = started.add(
      Duration(minutes: widget.trip.order.dropoffWaitMinutes),
    );
    final left = ends.difference(DateTime.now());
    return left.isNegative ? Duration.zero : left;
  }

  bool get _canCancel {
    if (widget.trip.order.canDriverCancel) return true;
    final left = _remaining;
    return left != null && left == Duration.zero;
  }

  String _fmt(Duration d) {
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    final h = d.inHours;
    if (h > 0) return '$h:$m:$s';
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final hasProof = proofFileExists(widget.trip.proofPath);
    final left = _remaining;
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
        Text(
          tr('Upload Delivery Proof'),
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 20),
        ),
        const SizedBox(height: 4),
        Text(
          tr('Add a photo to confirm that the order has been delivered.'),
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.grey500),
        ),
        if (left != null) ...[
          const SizedBox(height: 12),
          Text(
            _canCancel
                ? tr('Wait complete — you can cancel and return the package.')
                : trf('Waiting for recipient: {t}', {'t': _fmt(left)}),
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _canCancel ? AppColors.primary : AppColors.grey500,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
        const SizedBox(height: 16),
        InkWell(
          onTap: widget.onCamera,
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
                  Text(
                    tr('Tap to take a photo'),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                  TextButton(
                    onPressed: widget.onGallery,
                    child: Text(tr('or choose from gallery')),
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
                  File(widget.trip.proofPath!),
                  height: 120,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              Positioned(
                top: 6,
                right: 6,
                child: IconButton.filled(
                  onPressed: widget.onClear,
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
          onPressed: hasProof ? widget.onConfirm : null,
          icon: const Icon(Icons.check_rounded, color: AppColors.white),
          label: Text(
            tr('Confirm Delivery'),
            style: const TextStyle(fontWeight: FontWeight.w800),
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
        if (widget.onCancelOrder != null) ...[
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed:
                _canCancel && !widget.trip.busy ? widget.onCancelOrder : null,
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red.shade700,
              minimumSize: const Size.fromHeight(48),
              side: BorderSide(
                color: _canCancel ? Colors.red.shade300 : AppColors.grey300,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
            ),
            child: Text(
              tr('Cancel order (return package)'),
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ],
    );
  }
}
