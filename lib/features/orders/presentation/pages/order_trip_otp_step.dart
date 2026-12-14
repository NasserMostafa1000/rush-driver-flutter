part of 'order_trip_page.dart';

class _OtpStep extends StatelessWidget {
  const _OtpStep({
    required this.trip,
    required this.controllers,
    required this.focusNodes,
    required this.onConfirm,
    required this.onResend,
  });

  final OrderTripState trip;
  final List<TextEditingController> controllers;
  final List<FocusNode> focusNodes;
  final VoidCallback onConfirm;
  final VoidCallback onResend;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Image.asset(
          AssetPaths.iconConfirmSecure,
          height: 140,
          errorBuilder: (_, __, ___) => const Icon(
            Icons.verified_user_rounded,
            size: 88,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          tr('Confirm Delivery'),
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 22),
        ),
        const SizedBox(height: 6),
        Text(
          trip.codeSent
              ? trf(
                  'We sent a 6-digit code by SMS to {name} ({phone}). Ask them for it.',
                  {
                      'name': trip.stop.name,
                      'phone': _masked(trip.stop.phone),
                    })
              : (trip.busy
                  ? trf('Sending the code to {name}…', {'name': trip.stop.name})
                  : tr('The code could not be sent. Tap Resend.')),
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.grey500),
        ),
        if (trip.error != null) ...[
          const SizedBox(height: 6),
          Text(
            trip.error!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.error, fontSize: 12),
          ),
        ],
        const SizedBox(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < 6; i++) ...[
              SizedBox(
                width: 44,
                child: TextField(
                  controller: controllers[i],
                  focusNode: focusNodes[i],
                  textAlign: TextAlign.center,
                  cursorColor: AppColors.primary,
                  style: AppTextStyles.input,
                  keyboardType: TextInputType.number,
                  maxLength: 1,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    counterText: '',
                    filled: true,
                    fillColor: AppColors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: AppColors.grey300),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide:
                          const BorderSide(color: AppColors.primary, width: 2),
                    ),
                  ),
                  onChanged: (v) {
                    if (v.isNotEmpty && i < 5) {
                      focusNodes[i + 1].requestFocus();
                    }
                  },
                ),
              ),
              if (i < 5) const SizedBox(width: 6),
            ],
          ],
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "Didn't receive the code?",
              style: TextStyle(color: AppColors.grey500),
            ),
            TextButton(
              onPressed: trip.busy ? null : onResend,
              child: Text(
                tr('Resend'),
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        PrimaryButton(
          label: trip.isLastStop
              ? tr('Confirm Delivery')
              : trf('Confirm drop-off {i}', {'i': trip.stop.index}),
          onPressed: trip.busy || !trip.codeSent ? null : onConfirm,
          isLoading: trip.busy,
        ),
      ],
    );
  }
}

String _masked(String? phone) {
  final digits = (phone ?? '').replaceAll(RegExp(r'\D'), '');
  return digits.length < 4
      ? '—'
      : '•••• ${digits.substring(digits.length - 4)}';
}
