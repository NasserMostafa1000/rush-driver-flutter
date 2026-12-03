part of 'order_trip_page.dart';

class _OtpStep extends StatelessWidget {
  const _OtpStep({
    required this.trip,
    required this.controllers,
    required this.focusNodes,
    required this.onConfirm,
  });

  final OrderTripState trip;
  final List<TextEditingController> controllers;
  final List<FocusNode> focusNodes;
  final VoidCallback onConfirm;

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
        const Text(
          'Confirm Delivery',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 22),
        ),
        const SizedBox(height: 6),
        const Text(
          'Enter the 6-digit code provided by the customer to confirm that the order has been successfully delivered.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.grey500),
        ),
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
        Text.rich(
          TextSpan(
            text: "Didn't receive the code? ",
            style: const TextStyle(color: AppColors.grey500),
            children: [
              TextSpan(
                text: 'Resend OTP',
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        PrimaryButton(
          label: trip.isLastDropoff
              ? 'Confirm Delivery'
              : 'Confirm drop-off ${trip.dropoffIndex + 1}',
          onPressed: trip.busy ? null : onConfirm,
          isLoading: trip.busy,
        ),
      ],
    );
  }
}
