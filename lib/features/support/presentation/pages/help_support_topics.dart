part of 'help_support_page.dart';

class _HelpTopics extends StatelessWidget {
  const _HelpTopics({
    required this.sending,
    required this.onTicket,
  });

  final bool sending;
  final void Function({required String issueType, required String subject})
      onTicket;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _MenuCard(
          children: [
            _HelpTile(
              icon: Icons.send_outlined,
              title: tr('Delivery & pickup'),
              onTap: () => _showDeliveryHelp(context),
            ),
            const SizedBox(height: 10),
            _HelpTile(
              icon: Icons.account_balance_wallet_outlined,
              title: tr('Earnings & withdrawals'),
              // Earnings is a bottom-nav tab: switch to it (push rendered blank).
              onTap: () => context.go(RoutePaths.earnings),
            ),
            const SizedBox(height: 10),
            _HelpTile(
              icon: Icons.description_outlined,
              title: tr('Account & documents'),
              onTap: () => context.push(RoutePaths.editProfile),
            ),
            const SizedBox(height: 10),
            _HelpTile(
              icon: Icons.gavel_rounded,
              title: tr('Terms of Service & Disclaimer'),
              onTap: () => context.push(RoutePaths.terms),
            ),
            const SizedBox(height: 10),
            _HelpTile(
              icon: Icons.shield_outlined,
              title: tr('Privacy Policy'),
              onTap: () => context.push(RoutePaths.privacy),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.grey200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tr('Quick answer'),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryDeep,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                tr('Customer isn’t answering?'),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.black,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                tr('Call or message through the app. If you still can’t reach them, contact order support before leaving the location.'),
                style: const TextStyle(
                  color: AppColors.grey600,
                  fontWeight: FontWeight.w600,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: sending
                    ? null
                    : () => onTicket(
                          issueType: 'support',
                          subject: tr('Contact support'),
                        ),
                icon: const Icon(Icons.headset_mic_outlined),
                label: Text(tr('Contact support')),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.white,
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(100),
                  ),
                  textStyle: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: sending
                    ? null
                    : () => onTicket(
                          issueType: 'report',
                          subject: tr('Report an issue'),
                        ),
                icon: const Icon(Icons.flag_outlined),
                label: Text(tr('Report issue')),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primaryDeep,
                  side: const BorderSide(color: AppColors.grey300),
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(100),
                  ),
                  textStyle: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _MenuCard extends StatelessWidget {
  const _MenuCard({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.grey200),
      ),
      child: Column(children: children),
    );
  }
}

class _HelpTile extends StatelessWidget {
  const _HelpTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: AppColors.primarySoft,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: AppColors.primaryDeep, size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w700,
          color: AppColors.black,
        ),
      ),
      trailing:
          const Icon(Icons.chevron_right_rounded, color: AppColors.grey400),
    );
  }
}

const List<(String, String)> _deliveryFaq = [
  (
    'I arrived and the sender is not there',
    'Call or message the sender from the order screen. Wait a few minutes; if you still cannot reach them, contact support before leaving.',
  ),
  (
    'The receiver is not answering',
    'The app starts a waiting timer when you arrive. Keep trying to call. When the timer ends you can return the package from the order screen.',
  ),
  (
    'The receiver did not get the OTP code',
    'Tap "Resend OTP" on the confirm delivery screen. The code is sent by SMS to the receiver phone on the order.',
  ),
  (
    'The package is damaged or different from the order',
    'Do not pick it up. Take a photo and contact support from this page so we can check it with the customer.',
  ),
  (
    'How do I take the delivery photo?',
    'On the delivery step tap the camera box, take a clear photo of the package at the door, then tap Confirm Delivery.',
  ),
];

void _showDeliveryHelp(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      maxChildSize: 0.92,
      builder: (ctx, scroll) => ListView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.grey300,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            tr('Delivery & pickup'),
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.primaryDeep,
            ),
          ),
          const SizedBox(height: 12),
          for (final (q, a) in _deliveryFaq)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.grey200),
              ),
              child: Theme(
                data: Theme.of(ctx).copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  title: Text(
                    tr(q),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: AppColors.black,
                    ),
                  ),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr(a),
                      style: const TextStyle(
                        color: AppColors.grey600,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
