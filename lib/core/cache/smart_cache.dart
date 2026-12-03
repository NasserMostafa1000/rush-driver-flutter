import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Soft keep-alive used by Orders / Earnings tabs.
///
/// While the provider is watched it stays hot. After the last listener leaves,
/// the cached value survives [ttl] before disposal — so switching filters does
/// not refetch immediately.
void keepSmartAlive(
  Ref ref, {
  Duration ttl = const Duration(seconds: 60),
}) {
  final link = ref.keepAlive();
  Timer? disposeTimer;
  ref.onCancel(() {
    disposeTimer?.cancel();
    disposeTimer = Timer(ttl, link.close);
  });
  ref.onResume(() => disposeTimer?.cancel());
  ref.onDispose(() => disposeTimer?.cancel());
}
