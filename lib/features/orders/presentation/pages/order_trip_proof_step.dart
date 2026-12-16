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
          borderRadius: BorderRadius.circular(26),
          child: Image.asset(
            AssetPaths.deliveryHandoff,
            height: 192,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const SizedBox(height: 8),
          ),
        ),
        const SizedBox(height: 11),
        Container(
          padding: const EdgeInsets.fromLTRB(15, 13, 15, 18),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(23),
            border: Border.all(color: const Color(0xFFF0F1EC), width: 0.7),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0A193411),
                blurRadius: 14,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 51,
                  height: 51,
                  decoration: const BoxDecoration(
                    color: Color(0xFFEAF5D8),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.photo_camera_outlined,
                    color: Color(0xFF65A30D),
                    size: 28,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                tr('Upload Delivery Proof'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 20.5,
                  height: 1.27,
                  color: Color(0xFF091D08),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                tr('Add a photo to confirm that the order has been delivered.'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13.7,
                  height: 1.5,
                  color: Color(0xFF707070),
                ),
              ),
              if (left != null) ...[
                const SizedBox(height: 10),
                Text(
                  _canCancel
                      ? tr(
                          'Wait complete — you can cancel and return the package.',)
                      : trf('Waiting for recipient: {t}', {'t': _fmt(left)}),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _canCancel ? AppColors.primary : AppColors.grey500,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              InkWell(
                onTap: widget.onCamera,
                borderRadius: BorderRadius.circular(16),
                child: CustomPaint(
                  painter: _DashedBorderPainter(color: const Color(0xFF8CCB40)),
                  child: Container(
                    height: 118,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7FAF1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    alignment: Alignment.center,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.add_photo_alternate_outlined,
                          color: Color(0xFF65A30D),
                          size: 30,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          tr('Tap to take a photo'),
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14.6,
                            color: Color(0xFF245B0D),
                          ),
                        ),
                        GestureDetector(
                          onTap: widget.onGallery,
                          child: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              tr('or choose from gallery'),
                              style: const TextStyle(
                                fontSize: 11.9,
                                color: Color(0xFF355F25),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (hasProof) ...[
                const SizedBox(height: 15),
                Center(
                  child: Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.file(
                          File(widget.trip.proofPath!),
                          width: 183,
                          height: 128,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned(
                        top: 5,
                        right: 5,
                        child: GestureDetector(
                          onTap: widget.onClear,
                          child: Container(
                            width: 20,
                            height: 20,
                            decoration: const BoxDecoration(
                              color: AppColors.white,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close_rounded,
                              size: 14,
                              color: Color(0xFF10210D),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 18),
              ElevatedButton.icon(
                onPressed: hasProof ? widget.onConfirm : null,
                icon: const Icon(Icons.check_rounded, color: AppColors.white),
                label: Text(
                  tr('Confirm Delivery'),
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16.5,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6B9608),
                  foregroundColor: AppColors.white,
                  disabledBackgroundColor: AppColors.grey300,
                  minimumSize: const Size.fromHeight(46),
                  elevation: 0,
                  shape: const StadiumBorder(),
                ),
              ),
            ],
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
