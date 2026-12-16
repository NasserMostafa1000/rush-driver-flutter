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
          width: 196,
          height: 202,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => const Icon(
            Icons.verified_user_rounded,
            size: 88,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 24),
        Text(
          tr('Confirm Delivery'),
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 24,
            color: AppColors.black,
          ),
        ),
        const SizedBox(height: 8),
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
          style: const TextStyle(
            fontSize: 13,
            height: 1.55,
            color: AppColors.black,
          ),
        ),
        if (trip.error != null) ...[
          const SizedBox(height: 6),
          Text(
            trip.error!,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.error, fontSize: 12),
          ),
        ],
        const SizedBox(height: 32),
        Row(
          children: [
            for (var i = 0; i < 6; i++) ...[
              Expanded(
                child: TextField(
                  controller: controllers[i],
                  focusNode: focusNodes[i],
                  textAlign: TextAlign.center,
                  cursorColor: AppColors.primary,
                  style: const TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.w500,
                    color: AppColors.black,
                  ),
                  keyboardType: TextInputType.number,
                  maxLength: 1,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    counterText: '',
                    filled: true,
                    fillColor: AppColors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 13),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(
                        color: Color(0xFFE5E7E2),
                        width: 1.5,
                      ),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(
                        color: Color(0xFFE5E7E2),
                        width: 1.5,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(
                        color: Color(0xFF65A30D),
                        width: 1.5,
                      ),
                    ),
                  ),
                  onChanged: (v) {
                    if (v.isNotEmpty && i < 5) {
                      focusNodes[i + 1].requestFocus();
                    }
                  },
                ),
              ),
              if (i < 5) const SizedBox(width: 8),
            ],
          ],
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${tr("Didn't receive the code?")} ',
              style: const TextStyle(fontSize: 13, color: AppColors.black),
            ),
            GestureDetector(
              onTap: trip.busy ? null : onResend,
              child: Text(
                tr('Resend OTP'),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF6B9608),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 56),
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
