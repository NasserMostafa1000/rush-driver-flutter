import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/helpers/uae_banks.dart';
import '../../../../core/localization/tr.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../authentication/presentation/providers/driver_profile_providers.dart';
import '../../../profile/presentation/providers/driver_profile_detail_provider.dart';

/// Add / edit a payout destination: bank transfer (IBAN) or Ziina link.
/// Saved on the driver profile (`PATCH /driver/profile`).
class PayoutAccountPage extends ConsumerStatefulWidget {
  const PayoutAccountPage({super.key, required this.ziina});

  final bool ziina;

  @override
  ConsumerState<PayoutAccountPage> createState() => _PayoutAccountPageState();
}

class _PayoutAccountPageState extends ConsumerState<PayoutAccountPage> {
  final _form = GlobalKey<FormState>();
  final _iban = TextEditingController();
  final _bank = TextEditingController();
  final _ziina = TextEditingController();
  bool _saving = false;
  bool _filled = false;

  @override
  void dispose() {
    _iban.dispose();
    _bank.dispose();
    _ziina.dispose();
    super.dispose();
  }

  void _fill(DriverProfileDetail d) {
    if (_filled) return;
    _filled = true;
    _bank.text = d.bankName ?? '';
    _iban.text = d.iban ?? '';
    _ziina.text = d.ziinaPaymentLink ?? '';
  }

  Future<void> _save() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    try {
      final repo = ref.read(driverProfileRepositoryProvider);
      if (widget.ziina) {
        await repo.updateProfile(ziinaPaymentLink: _ziina.text.trim());
      } else {
        await repo.updateProfile(
          bankName: _bank.text.trim(),
          iban: _iban.text.replaceAll(' ', '').toUpperCase(),
        );
      }
      ref.invalidate(driverProfileDetailProvider);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(tr('Saved'))));
      context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('$e')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final detail = ref.watch(driverProfileDetailProvider).valueOrNull;
    if (detail != null) _fill(detail);
    final title =
        widget.ziina ? tr('Add Ziina Account') : tr('Add Bank Account');
    return Scaffold(
      backgroundColor: AppColors.lightBackground,
      body: Form(
        key: _form,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Container(
              color: AppColors.lightBackground,
              padding: EdgeInsets.fromLTRB(
                20,
                MediaQuery.paddingOf(context).top + 16,
                20,
                40,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _CircleBtn(
                    icon: Icons.arrow_back_rounded,
                    onTap: () => context.pop(),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF171717),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 32, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.ziina)
                    _Field(
                      label: tr('Ziina payment link'),
                      hint: 'https://pay.ziina.com/…',
                      icon: Icons.link_rounded,
                      controller: _ziina,
                      keyboard: TextInputType.url,
                      validator: (v) {
                        final t = (v ?? '').trim();
                        if (t.isEmpty) return context.l10n.fieldRequired;
                        if (!t.contains('ziina')) {
                          return tr('Enter a valid Ziina link');
                        }
                        return null;
                      },
                    )
                  else ...[
                    _Field(
                      label: 'IBAN',
                      hint: 'AE** **** **** ****',
                      icon: Icons.credit_card_rounded,
                      controller: _iban,
                      validator: (v) {
                        final t = (v ?? '').replaceAll(' ', '');
                        if (t.isEmpty) return context.l10n.fieldRequired;
                        if (!isValidIban(t)) {
                          return tr(
                            'Enter a valid IBAN (UAE: AE followed by 21 digits)',
                          );
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    _BankField(controller: _bank),
                  ],
                  const SizedBox(height: 32),
                  SizedBox(
                    height: 48,
                    child: FilledButton(
                      onPressed: _saving ? null : _save,
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF6B9608),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _saving
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.4,
                                color: AppColors.white,
                              ),
                            )
                          : Text(
                              widget.ziina
                                  ? tr('Save Ziina Details')
                                  : tr('Save Bank Details'),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5FAEE),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          size: 18,
                          color: Color(0xFF6B9608),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            tr(
                              'Your payouts will be transferred manually to the account provided. Please make sure your details are correct to avoid delays.',
                            ),
                            style: const TextStyle(
                              fontSize: 12,
                              height: 1.4,
                              color: AppColors.primaryDeep,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.label,
    required this.hint,
    required this.icon,
    required this.controller,
    this.keyboard,
    this.validator,
  });

  final String label;
  final String hint;
  final IconData icon;
  final TextEditingController controller;
  final TextInputType? keyboard;
  final String? Function(String?)? validator;

  @override
  Widget build(BuildContext context) {
    const border = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(10)),
      borderSide: BorderSide(color: Color(0xFFE5E7E2)),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Color(0xFF171717),
          ),
        ),
        const SizedBox(height: 5),
        TextFormField(
          controller: controller,
          keyboardType: keyboard,
          validator: validator,
          style: const TextStyle(fontSize: 14, color: Color(0xFF171717)),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF898989)),
            prefixIcon: Icon(icon, size: 20, color: const Color(0xFF6B9608)),
            filled: true,
            fillColor: AppColors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 15,
            ),
            border: border,
            enabledBorder: border,
            focusedBorder: border.copyWith(
              borderSide: const BorderSide(color: Color(0xFF6B9608)),
            ),
          ),
        ),
      ],
    );
  }
}

class _CircleBtn extends StatelessWidget {
  const _CircleBtn({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: AppColors.white,
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFE5E7E2)),
        ),
        child: Icon(icon, size: 20, color: AppColors.grey900),
      ),
    );
  }
}

/// Bank name with live suggestions (logo + name) for UAE banks.
class _BankField extends StatefulWidget {
  const _BankField({required this.controller});

  final TextEditingController controller;

  @override
  State<_BankField> createState() => _BankFieldState();
}

class _BankFieldState extends State<_BankField> {
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const border = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(10)),
      borderSide: BorderSide(color: Color(0xFFE5E7E2)),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tr('Bank Name'),
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Color(0xFF171717),
          ),
        ),
        const SizedBox(height: 5),
        LayoutBuilder(
          builder: (context, box) => RawAutocomplete<UaeBank>(
            textEditingController: widget.controller,
            focusNode: _focus,
            displayStringForOption: (b) => b.name,
            optionsBuilder: (value) {
              final q = value.text.trim().toLowerCase();
              if (q.isEmpty) return kUaeBanks.take(6);
              return kUaeBanks.where(
                (b) =>
                    b.name.toLowerCase().contains(q) ||
                    b.domain.toLowerCase().contains(q),
              );
            },
            fieldViewBuilder: (context, ctrl, focus, onSubmit) {
              final match = kUaeBanks
                  .where((b) => b.name == ctrl.text.trim())
                  .firstOrNull;
              return TextFormField(
                controller: ctrl,
                focusNode: focus,
                validator: (v) => (v ?? '').trim().isEmpty
                    ? context.l10n.fieldRequired
                    : null,
                style: const TextStyle(fontSize: 14, color: Color(0xFF171717)),
                decoration: InputDecoration(
                  hintText: tr('Start typing your bank name'),
                  hintStyle:
                      const TextStyle(fontSize: 12, color: Color(0xFF898989)),
                  prefixIcon: match == null
                      ? const Icon(
                          Icons.account_balance_outlined,
                          size: 20,
                          color: Color(0xFF6B9608),
                        )
                      : Padding(
                          padding: const EdgeInsets.all(12),
                          child: _BankLogo(bank: match, size: 22),
                        ),
                  filled: true,
                  fillColor: AppColors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 15,
                  ),
                  border: border,
                  enabledBorder: border,
                  focusedBorder: border.copyWith(
                    borderSide: const BorderSide(color: Color(0xFF6B9608)),
                  ),
                ),
              );
            },
            optionsViewBuilder: (context, onSelected, options) => Align(
              alignment: AlignmentDirectional.topStart,
              child: Material(
                elevation: 6,
                borderRadius: BorderRadius.circular(12),
                color: AppColors.white,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: 260,
                    maxWidth: box.maxWidth,
                  ),
                  child: ListView(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    shrinkWrap: true,
                    children: [
                      for (final b in options)
                        ListTile(
                          dense: true,
                          leading: _BankLogo(bank: b, size: 28),
                          title: Text(
                            b.name,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          onTap: () => onSelected(b),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BankLogo extends StatelessWidget {
  const _BankLogo({required this.bank, required this.size});

  final UaeBank bank;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: Image.network(
        bank.logoUrl,
        width: size,
        height: size,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => Icon(
          Icons.account_balance_outlined,
          size: size * 0.8,
          color: const Color(0xFF6B9608),
        ),
      ),
    );
  }
}
