import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/localization/tr.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/routing/route_paths.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/primary_pill_button.dart';
import '../../data/account_api.dart';
import '../../data/datasources/recovery_pending_store.dart';

/// Stays on screen (even after the app is closed and opened again) until the
/// admin decides on the identity recovery request.
class RecoveryPendingPage extends ConsumerStatefulWidget {
  const RecoveryPendingPage({super.key});

  @override
  ConsumerState<RecoveryPendingPage> createState() =>
      _RecoveryPendingPageState();
}

class _RecoveryPendingPageState extends ConsumerState<RecoveryPendingPage>
    with WidgetsBindingObserver {
  Timer? _timer;
  String _status = 'pending';
  String? _note;
  bool _checking = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _check();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) => _check());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _check();
  }

  PendingRecovery? get _pending =>
      PendingRecovery.read(ref.read(sharedPreferencesProvider));

  Future<void> _check() async {
    final p = _pending;
    if (p == null || _checking) return;
    setState(() => _checking = true);
    try {
      final r = await ref.read(dioProvider).post<dynamic>(
        ApiConstants.recoveryStatus,
        data: {'id': p.id, 'status_token': p.token},
      );
      final data = apiData(r, 'request');
      if (!mounted) return;
      setState(() {
        _status = '${data['status'] ?? 'pending'}';
        _note = data['admin_note'] as String?;
      });
    } catch (_) {
      // Offline or server busy: keep showing the last known state.
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  Future<void> _finish({required bool newRequest}) async {
    await PendingRecovery.clear(ref.read(sharedPreferencesProvider));
    if (!mounted) return;
    context.go(RoutePaths.login);
    if (newRequest) context.push(RoutePaths.recoverAccount);
  }

  @override
  Widget build(BuildContext context) {
    final phone = _pending?.newPhone ?? '';
    final (icon, color, title, body) = switch (_status) {
      'approved' => (
          Icons.verified_rounded,
          AppColors.primary,
          tr('Your number was changed'),
          '${tr('Your account now uses the number')} $phone. ${tr('Sign in now with your new number.')}',
        ),
      'rejected' => (
          Icons.cancel_rounded,
          AppColors.error,
          tr('Request not approved'),
          tr('The admin could not approve your request.'),
        ),
      _ => (
          Icons.hourglass_top_rounded,
          Colors.orange,
          tr('Your request is under review'),
          tr('The admin is checking your ID and selfie. This can take up to one day. Keep this screen; it updates by itself.'),
        ),
    };

    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const Spacer(),
                Container(
                  width: 96,
                  height: 96,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: .12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 52),
                ),
                const SizedBox(height: 20),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  body,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.grey600, height: 1.4),
                ),
                if (_status == 'rejected' && (_note ?? '').isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.error.withValues(alpha: .06),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: AppColors.error.withValues(alpha: .25),
                      ),
                    ),
                    child: Text(
                      '${tr('Reason')}: $_note',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
                if (_status == 'pending' && phone.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Text(
                    '${tr('New number')}: $phone',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
                const Spacer(),
                if (_status == 'pending')
                  OutlinedButton.icon(
                    onPressed: _checking ? null : _check,
                    icon: _checking
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.refresh_rounded),
                    label: Text(tr('Check now')),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(50),
                      shape: const StadiumBorder(),
                    ),
                  )
                else if (_status == 'approved')
                  PrimaryPillButton(
                    label: tr('Go to sign in'),
                    onPressed: () => _finish(newRequest: false),
                  )
                else ...[
                  PrimaryPillButton(
                    label: tr('Send a new request'),
                    onPressed: () => _finish(newRequest: true),
                  ),
                  TextButton(
                    onPressed: () => _finish(newRequest: false),
                    child: Text(tr('Back to sign in')),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
