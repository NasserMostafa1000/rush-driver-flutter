part of 'edit_profile_page.dart';

class _ProfileFields extends StatelessWidget {
  const _ProfileFields({
    required this.name,
    required this.phone,
    required this.email,
    required this.emergencyName,
    required this.emergencyPhone,
    required this.phoneUnlocked,
    required this.onUnlockPhone,
    required this.savedBanner,
    required this.saving,
    required this.onSave,
  });

  final TextEditingController name;
  final TextEditingController phone;
  final TextEditingController email;
  final TextEditingController emergencyName;
  final TextEditingController emergencyPhone;
  final bool phoneUnlocked;
  final VoidCallback onUnlockPhone;
  final bool savedBanner;
  final bool saving;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      children: [
        AppTextField(
          controller: name,
          label: tr('Full name'),
          required: true,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 16),
        AppTextField(
          controller: phone,
          label: tr('Phone number'),
          required: true,
          readOnly: !phoneUnlocked,
          keyboardType: TextInputType.phone,
          prefixText: '+971',
          inputFormatters: const [UaeMobileInputFormatter()],
          textInputAction: TextInputAction.next,
          suffix: IconButton(
            icon: const Icon(Icons.edit_outlined, size: 20),
            onPressed: onUnlockPhone,
          ),
          validator: (v) {
            if (v == null || v.trim().isEmpty) return l10n.fieldRequired;
            if (phoneUnlocked && !Formatters.isValidUaeMobile(v)) {
              return l10n.invalidPhone;
            }
            return null;
          },
        ),
        const SizedBox(height: 4),
        Text(
          tr('Changing your number requires verification'),
          style: const TextStyle(
            color: AppColors.grey500,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        AppTextField(
          controller: email,
          label: tr('Email'),
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          suffix: const Icon(
            Icons.mail_outline_rounded,
            size: 20,
            color: AppColors.grey500,
          ),
        ),
        const SizedBox(height: 16),
        AppTextField(
          controller: emergencyName,
          label: tr('Emergency contact name (optional)'),
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 16),
        AppTextField(
          controller: emergencyPhone,
          label: tr('Emergency contact phone (optional)'),
          keyboardType: TextInputType.phone,
          prefixText: '+971',
          hint: '5X XXX XXXX',
          inputFormatters: const [UaeMobileInputFormatter()],
          validator: (v) =>
              (v == null || v.isEmpty || Formatters.isValidUaeMobile(v))
                  ? null
                  : l10n.invalidPhone,
          textInputAction: TextInputAction.done,
          suffix: const Icon(
            Icons.phone_outlined,
            size: 20,
            color: AppColors.grey500,
          ),
        ),
        if (savedBanner) ...[
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    tr('Your latest changes were saved successfully.'),
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryDeep,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 22),
        FilledButton(
          onPressed: saving ? null : onSave,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.white,
            minimumSize: const Size.fromHeight(54),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(100),
            ),
            textStyle: const TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
          child: saving
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    color: AppColors.white,
                  ),
                )
              : Text(tr('Save changes')),
        ),
      ],
    );
  }
}
