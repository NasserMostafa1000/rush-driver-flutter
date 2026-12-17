import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/localization/tr.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/services/phone_code_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/primary_pill_button.dart';
import '../../../authentication/presentation/providers/auth_providers.dart';
import '../../data/account_api.dart';

final _summaryProvider =
    FutureProvider.autoDispose<Map<String, dynamic>>((ref) async {
  final r = await ref.read(dioProvider).get<dynamic>(
        ApiConstants.accountDeletionSummary,
      );
  return apiData(r, 'summary');
});

/// Explains exactly what is lost, then deletes after re-verifying the user.
class DeleteAccountPage extends ConsumerStatefulWidget {
  const DeleteAccountPage({super.key});

  @override
  ConsumerState<DeleteAccountPage> createState() => _DeleteAccountPageState();
}

class _DeleteAccountPageState extends ConsumerState<DeleteAccountPage> {
  final _reason = TextEditingController();
  final _password = TextEditingController();
  final _code = TextEditingController();
  final _sms = PhoneCodeService();
  bool _understand = false;
  bool _codeSent = false;
  bool _busy = false;

  @override
  void dispose() {
    _reason.dispose();
    _password.dispose();
    _code.dispose();
    super.dispose();
  }

  void _toast(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _sendCode(String phone) async {
    setState(() => _busy = true);
    try {
      await _sms.send(phone);
      setState(() => _codeSent = true);
      _toast(tr('Code sent by SMS'));
    } catch (e) {
      _toast(apiError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete(bool needsPassword) async {
    setState(() => _busy = true);
    try {
      final body = <String, dynamic>{
        'confirm': true,
        if (_reason.text.trim().isNotEmpty) 'reason': _reason.text.trim(),
      };
      if (needsPassword) {
        body['password'] = _password.text;
      } else {
        body['otp_token'] = await _sms.tokenFor(_code.text.trim());
      }
      await ref.read(dioProvider).post<dynamic>(
            ApiConstants.accountDelete,
            data: body,
          );
      _toast(tr('Your account was deleted'));
      await ref.read(authControllerProvider.notifier).signOut();
    } catch (e) {
      _toast(apiError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final summary = ref.watch(_summaryProvider);
    return Scaffold(
      appBar: AppBar(title: Text(tr('Delete account'))),
      body: summary.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(apiError(e))),
        data: (s) => _body(s),
      ),
    );
  }

  Widget _body(Map<String, dynamic> s) {
    final needsPassword = s['needs_password'] == true;
    final canDelete = s['can_delete'] != false;
    final blockers = (s['blockers'] as List?)?.cast<String>() ?? const [];
    final phone = '${s['phone'] ?? ''}';
    String num(String k) => '${s[k] ?? 0}';
    final losses = <String>[
      '${tr('Wallet balance')}: AED ${num('wallet_balance')}',
      '${tr('Pending payouts')}: AED ${num('pending_payout')}',
      '${tr('Loyalty points')}: ${num('loyalty_points')}',
      '${tr('Delivered orders history')}: ${num('orders')}',
      tr('Your documents, vehicle and payout accounts'),
      tr('Your ratings and earnings history'),
    ];
    final ready = canDelete &&
        _understand &&
        (needsPassword
            ? _password.text.isNotEmpty
            : _codeSent && _code.text.trim().length >= 6);

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.error.withValues(alpha: .08),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.error.withValues(alpha: .3)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.warning_amber_rounded, color: AppColors.error),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  tr('Deleting your account is permanent. You will not be able to sign in again with this account, and everything below is lost.'),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(
          tr('What you will lose'),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        for (final l in losses)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                const Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: AppColors.error,
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(l)),
              ],
            ),
          ),
        if (blockers.isNotEmpty) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.orange.withValues(alpha: .1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr('You cannot delete your account yet:'),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                for (final b in blockers)
                  Text('• ${tr(
                    switch (b) {
                      'open_orders' =>
                        'Finish or hand over your active orders first',
                      'wallet_debt' => 'Settle the amount you owe Rush first',
                      'pending_payout' =>
                        'Wait for your pending payout to finish',
                      _ => b,
                    },
                  )}'),
              ],
            ),
          ),
        ],
        const SizedBox(height: 18),
        AppTextField(
          controller: _reason,
          label: tr('Why are you leaving? (optional)'),
          maxLines: 2,
        ),
        const SizedBox(height: 12),
        if (needsPassword)
          AppTextField(
            controller: _password,
            label: tr('Enter your password'),
            obscureText: true,
            onChanged: (_) => setState(() {}),
          )
        else ...[
          Text('${tr('We will send a code by SMS to')} $phone'),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  controller: _code,
                  label: tr('SMS code'),
                  keyboardType: TextInputType.number,
                  onChanged: (_) => setState(() {}),
                ),
              ),
              const SizedBox(width: 8),
              TextButton(
                onPressed: _busy || !canDelete ? null : () => _sendCode(phone),
                child: Text(_codeSent ? tr('Resend') : tr('Send code')),
              ),
            ],
          ),
        ],
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          value: _understand,
          onChanged: (v) => setState(() => _understand = v ?? false),
          controlAffinity: ListTileControlAffinity.leading,
          title: Text(tr('I understand this cannot be undone')),
        ),
        const SizedBox(height: 8),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.error,
            minimumSize: const Size.fromHeight(52),
            shape: const StadiumBorder(),
          ),
          onPressed: ready && !_busy ? () => _delete(needsPassword) : null,
          child: _busy
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(tr('Delete my account permanently')),
        ),
        const SizedBox(height: 8),
        PrimaryPillButton(
          label: tr('Keep my account'),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ],
    );
  }
}
