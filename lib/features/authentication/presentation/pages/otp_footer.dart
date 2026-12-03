part of 'otp_page.dart';

class _OtpFooter extends StatelessWidget {
  const _OtpFooter({
    required this.seconds,
    required this.timerLabel,
    required this.onResend,
    required this.loading,
    required this.canVerify,
    required this.onVerify,
    this.showDemoHint = false,
  });

  final int seconds;
  final String timerLabel;
  final VoidCallback? onResend;
  final bool loading;
  final bool canVerify;
  final VoidCallback onVerify;
  final bool showDemoHint;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final waiting = seconds > 0;

    return Column(
      children: [
        Text(
          l10n.otpValidFor,
          style: const TextStyle(
            color: AppColors.grey500,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 10),
        InkWell(
          onTap: onResend,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(
              waiting ? l10n.resendIn(timerLabel) : l10n.resendCode,
              style: TextStyle(
                color: waiting ? AppColors.grey700 : AppColors.primary,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        InkWell(
          onTap: onResend,
          borderRadius: BorderRadius.circular(8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l10n.otpDidntReceive,
                  style: const TextStyle(
                    color: AppColors.grey500,
                    fontSize: 13,
                  ),
                ),
              ),
              Icon(
                Icons.refresh_rounded,
                color: waiting ? AppColors.grey300 : AppColors.primary,
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        InfoBanner(message: l10n.otpNeverShare),
        if (showDemoHint) ...[
          const SizedBox(height: 12),
          Text(
            l10n.otpDemoHint,
            style: const TextStyle(
              color: AppColors.grey500,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
        const SizedBox(height: 28),
        PrimaryPillButton(
          label: l10n.verify,
          loading: loading,
          onPressed: canVerify ? onVerify : null,
        ),
      ],
    );
  }
}
