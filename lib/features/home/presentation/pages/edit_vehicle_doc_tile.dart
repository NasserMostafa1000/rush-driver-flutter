part of 'edit_vehicle_page.dart';

class _DocTile extends StatelessWidget {
  const _DocTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.verified,
    this.onView,
    required this.onReplace,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool verified;
  final VoidCallback? onView;
  final VoidCallback onReplace;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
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
        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
      ),
      subtitle: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(
            subtitle,
            style: const TextStyle(color: AppColors.grey500, fontSize: 12),
          ),
          if (onView != null) ...[
            const Text(' · ', style: TextStyle(color: AppColors.grey400)),
            GestureDetector(
              onTap: onView,
              child: Text(
                tr('View'),
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ),
          ],
          const Text(' · ', style: TextStyle(color: AppColors.grey400)),
          GestureDetector(
            onTap: onReplace,
            child: const Text(
              'replace',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
          ),
        ],
      ),
      trailing: verified
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.primarySoft,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                tr('Verified'),
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 11,
                  color: AppColors.primaryDeep,
                ),
              ),
            )
          : null,
    );
  }
}
