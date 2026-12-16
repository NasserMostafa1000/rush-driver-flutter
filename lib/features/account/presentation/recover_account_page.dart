import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/api_constants.dart';
import '../../../core/helpers/image_pick_helper.dart';
import '../../../core/localization/tr.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/services/phone_code_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/primary_pill_button.dart';
import 'account_api.dart';

/// "Lost access to your account?": prove who you are, then ask the admin to
/// move the account to a new phone number.
class RecoverAccountPage extends ConsumerStatefulWidget {
  const RecoverAccountPage({super.key});

  @override
  ConsumerState<RecoverAccountPage> createState() => _RecoverAccountPageState();
}

class _RecoverAccountPageState extends ConsumerState<RecoverAccountPage> {
  int _step = 0; // 0 old phone, 1 method, 2 proof, 3 new phone, 4 done
  bool _busy = false;
  Map<String, dynamic>? _options;
  String? _method;

  final _oldPhone = TextEditingController();
  final _emailCode = TextEditingController();
  final _emergencyPhone = TextEditingController();
  final _emergencyCode = TextEditingController();
  final _emiratesId = TextEditingController();
  final _newPhone = TextEditingController();
  final _newCode = TextEditingController();
  final _contactEmail = TextEditingController();
  final _emergencySms = PhoneCodeService();
  final _newSms = PhoneCodeService();
  bool _emailSent = false;
  bool _emergencySent = false;
  bool _newSent = false;
  String? _emergencyToken;
  File? _idFront;
  File? _selfie;

  @override
  void dispose() {
    for (final c in [
      _oldPhone,
      _emailCode,
      _emergencyPhone,
      _emergencyCode,
      _emiratesId,
      _newPhone,
      _newCode,
      _contactEmail,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _toast(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _run(Future<void> Function() job) async {
    setState(() => _busy = true);
    try {
      await job();
    } catch (e) {
      _toast(apiError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Dio get _dio => ref.read(dioProvider);

  Future<void> _loadOptions() => _run(() async {
        final r = await _dio.post<dynamic>(
          ApiConstants.recoveryOptions,
          data: {'old_phone': _oldPhone.text.trim()},
        );
        _options = apiData(r, 'options');
        setState(() => _step = 1);
      });

  Future<void> _sendEmailCode() => _run(() async {
        await _dio.post<dynamic>(
          ApiConstants.recoveryEmailCode,
          data: {'old_phone': _oldPhone.text.trim()},
        );
        setState(() => _emailSent = true);
        _toast(tr('We emailed you a 6-digit code'));
      });

  Future<void> _sendEmergency() => _run(() async {
        await _emergencySms.send(_emergencyPhone.text.trim());
        setState(() => _emergencySent = true);
        _toast(tr('Code sent by SMS'));
      });

  Future<void> _sendNew() => _run(() async {
        await _newSms.send(_newPhone.text.trim());
        setState(() => _newSent = true);
        _toast(tr('Code sent by SMS'));
      });

  Future<void> _proofDone() => _run(() async {
        if (_method == 'emergency_phone') {
          _emergencyToken =
              await _emergencySms.tokenFor(_emergencyCode.text.trim());
        }
        setState(() => _step = 3);
      });

  Future<void> _submit() => _run(() async {
        final token = await _newSms.tokenFor(_newCode.text.trim());
        final form = FormData.fromMap({
          'old_phone': _oldPhone.text.trim(),
          'new_phone': _newPhone.text.trim(),
          'new_phone_token': token,
          'method': _method,
          if (_contactEmail.text.trim().isNotEmpty)
            'contact_email': _contactEmail.text.trim(),
          if (_method == 'email') 'email_code': _emailCode.text.trim(),
          if (_method == 'emergency_phone') 'emergency_token': _emergencyToken,
          if (_method == 'identity') ...{
            'emirates_id': _emiratesId.text.trim(),
            'id_front': await MultipartFile.fromFile(_idFront!.path),
            'selfie': await MultipartFile.fromFile(_selfie!.path),
          },
        });
        await _dio.post<dynamic>(ApiConstants.recovery, data: form);
        setState(() => _step = 4);
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(tr('Recover your account'))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (_step < 4) _progress(),
            const SizedBox(height: 20),
            ...switch (_step) {
              0 => _oldPhoneStep(),
              1 => _methodStep(),
              2 => _proofStep(),
              3 => _newPhoneStep(),
              _ => _doneStep(),
            },
          ],
        ),
      ),
    );
  }

  Widget _progress() => Row(
        children: [
          for (var i = 0; i < 4; i++)
            Expanded(
              child: Container(
                height: 4,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  color: i <= _step ? AppColors.primary : AppColors.grey200,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
        ],
      );

  Widget _title(String t, String sub) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(sub, style: const TextStyle(color: AppColors.grey600)),
          const SizedBox(height: 18),
        ],
      );

  List<Widget> _oldPhoneStep() => [
        _title(
          tr('Lost access to your number?'),
          tr('Enter the phone number your account is registered with.'),
        ),
        AppTextField(
          controller: _oldPhone,
          label: tr('Old phone number'),
          hint: '05X XXX XXXX',
          keyboardType: TextInputType.phone,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 20),
        PrimaryPillButton(
          label: tr('Continue'),
          loading: _busy,
          onPressed: _oldPhone.text.trim().length >= 9 ? _loadOptions : null,
        ),
      ];

  List<Widget> _methodStep() {
    final o = _options ?? const {};
    if (o['pending'] == true) {
      return [
        _title(
          tr('Request under review'),
          tr('You already have a recovery request waiting for the admin. We will email you the decision.'),
        ),
      ];
    }
    Widget card(String id, IconData icon, String title, String sub) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => setState(() {
              _method = id;
              _step = 2;
            }),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.grey200),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: .1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: AppColors.primary),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          sub,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.grey600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
          ),
        );
    return [
      _title(
        tr('How do you want to verify?'),
        tr('Choose one way to prove the account is yours.'),
      ),
      if (o['email'] != null)
        card(
          'email',
          Icons.mail_outline_rounded,
          tr('By email'),
          '${tr('Code to')} ${o['email']}',
        ),
      if (o['emergency_phone'] != null)
        card(
          'emergency_phone',
          Icons.phone_in_talk_outlined,
          tr('By emergency phone'),
          '${tr('SMS to')} ${o['emergency_phone']}',
        ),
      card(
        'identity',
        Icons.badge_outlined,
        tr('By Emirates ID and selfie'),
        tr('Photo of your ID and a live photo of your face'),
      ),
    ];
  }

  List<Widget> _proofStep() {
    switch (_method) {
      case 'email':
        return [
          _title(
            tr('Verify by email'),
            '${tr('We will send a code to')} ${_options?['email']}',
          ),
          if (!_emailSent)
            PrimaryPillButton(
              label: tr('Send code'),
              loading: _busy,
              onPressed: _sendEmailCode,
            )
          else ...[
            AppTextField(
              controller: _emailCode,
              label: tr('Email code'),
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 20),
            PrimaryPillButton(
              label: tr('Continue'),
              onPressed: _emailCode.text.trim().length == 6
                  ? () => setState(() => _step = 3)
                  : null,
            ),
          ],
        ];
      case 'emergency_phone':
        return [
          _title(
            tr('Verify by emergency phone'),
            '${tr('Type the full emergency number that ends like')} ${_options?['emergency_phone']}',
          ),
          AppTextField(
            controller: _emergencyPhone,
            label: tr('Emergency phone number'),
            keyboardType: TextInputType.phone,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          if (_emergencySent)
            AppTextField(
              controller: _emergencyCode,
              label: tr('SMS code'),
              keyboardType: TextInputType.number,
              onChanged: (_) => setState(() {}),
            ),
          const SizedBox(height: 20),
          PrimaryPillButton(
            label: _emergencySent ? tr('Continue') : tr('Send code'),
            loading: _busy,
            onPressed: !_emergencySent
                ? (_emergencyPhone.text.trim().length >= 9
                    ? _sendEmergency
                    : null)
                : (_emergencyCode.text.trim().length >= 6 ? _proofDone : null),
          ),
        ];
      default:
        final idOk = RegExp(r'^784\d{12}$')
            .hasMatch(_emiratesId.text.replaceAll(RegExp(r'[\s-]'), ''));
        return [
          _title(
            tr('Verify your identity'),
            tr('The admin compares these with the documents on your account.'),
          ),
          AppTextField(
            controller: _emiratesId,
            label: tr('Emirates ID number'),
            hint: '784-XXXX-XXXXXXX-X',
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 14),
          _photo(
            tr('Front of your Emirates ID'),
            _idFront,
            Icons.badge_outlined,
            () async {
              final f = await ImagePickHelper.fromCamera();
              if (f != null) setState(() => _idFront = f);
            },
          ),
          const SizedBox(height: 12),
          _photo(
            tr('Take a live selfie (camera only)'),
            _selfie,
            Icons.face_retouching_natural_outlined,
            () async {
              final f = await ImagePickHelper.selfie();
              if (f != null) setState(() => _selfie = f);
            },
          ),
          const SizedBox(height: 20),
          PrimaryPillButton(
            label: tr('Continue'),
            onPressed: idOk && _idFront != null && _selfie != null
                ? () => setState(() => _step = 3)
                : null,
          ),
        ];
    }
  }

  Widget _photo(String label, File? file, IconData icon, VoidCallback onTap) =>
      InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          height: 120,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: .05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.primary.withValues(alpha: .3)),
          ),
          clipBehavior: Clip.antiAlias,
          child: file != null
              ? Image.file(file, fit: BoxFit.cover, width: double.infinity)
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, color: AppColors.primary, size: 32),
                    const SizedBox(height: 6),
                    Text(label),
                  ],
                ),
        ),
      );

  List<Widget> _newPhoneStep() => [
        _title(
          tr('Your new phone number'),
          tr('If the admin approves, your account moves to this number.'),
        ),
        AppTextField(
          controller: _newPhone,
          label: tr('New phone number'),
          keyboardType: TextInputType.phone,
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        if (_newSent)
          AppTextField(
            controller: _newCode,
            label: tr('SMS code'),
            keyboardType: TextInputType.number,
            onChanged: (_) => setState(() {}),
          ),
        const SizedBox(height: 12),
        AppTextField(
          controller: _contactEmail,
          label: tr('Email for the decision (optional)'),
          keyboardType: TextInputType.emailAddress,
        ),
        const SizedBox(height: 20),
        PrimaryPillButton(
          label: _newSent ? tr('Send request') : tr('Send code'),
          loading: _busy,
          onPressed: !_newSent
              ? (_newPhone.text.trim().length >= 9 ? _sendNew : null)
              : (_newCode.text.trim().length >= 6 ? _submit : null),
        ),
      ];

  List<Widget> _doneStep() => [
        const Icon(Icons.verified_rounded, color: AppColors.primary, size: 72),
        const SizedBox(height: 12),
        Text(
          tr('Request sent'),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Text(
          tr('The admin will review it and we will email you the decision. After approval, sign in with your new number.'),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        PrimaryPillButton(
          label: tr('Back to sign in'),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ];
}
