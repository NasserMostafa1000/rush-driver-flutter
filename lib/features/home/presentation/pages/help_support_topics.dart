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
              onTap: () => onTicket(
                issueType: 'delivery',
                subject: tr('Delivery & pickup help'),
              ),
            ),
            const Divider(height: 1, color: AppColors.grey200),
            _HelpTile(
              icon: Icons.account_balance_wallet_outlined,
              title: tr('Earnings & withdrawals'),
              onTap: () => context.push(RoutePaths.earnings),
            ),
            const Divider(height: 1, color: AppColors.grey200),
            _HelpTile(
              icon: Icons.description_outlined,
              title: tr('Account & documents'),
              onTap: () => context.push(RoutePaths.editProfile),
            ),
            const Divider(height: 1, color: AppColors.grey200),
            _HelpTile(
              icon: Icons.gavel_rounded,
              title: tr('Terms of Service & Disclaimer'),
              onTap: () => context.push(RoutePaths.terms),
            ),
            const Divider(height: 1, color: AppColors.grey200),
            _HelpTile(
              icon: Icons.shield_outlined,
              title: tr('Privacy Policy'),
              onTap: () => context.push(RoutePaths.privacy),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.grey200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tr('Quick answer'),
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  color: AppColors.primaryDeep,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                tr('Customer isn’t answering?'),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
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
        const SizedBox(height: 18),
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
                label: const Text('Contact support'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.white,
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                  textStyle: const TextStyle(fontWeight: FontWeight.w800),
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
                label: const Text('Report issue'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primaryDeep,
                  side: const BorderSide(color: AppColors.grey300),
                  minimumSize: const Size.fromHeight(50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                  textStyle: const TextStyle(fontWeight: FontWeight.w800),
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
        borderRadius: BorderRadius.circular(18),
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
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: AppColors.primarySoft,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: AppColors.primaryDeep, size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w800,
          color: AppColors.black,
        ),
      ),
      trailing:
          const Icon(Icons.chevron_right_rounded, color: AppColors.grey400),
    );
  }
}
