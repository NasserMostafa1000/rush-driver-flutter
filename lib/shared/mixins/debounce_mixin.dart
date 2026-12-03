import 'dart:async';

/// Simple debounce helper for search / location updates.
mixin DebounceMixin {
  Timer? _debounce;

  void debounce(
    Duration duration,
    void Function() action,
  ) {
    _debounce?.cancel();
    _debounce = Timer(duration, action);
  }

  void cancelDebounce() {
    _debounce?.cancel();
    _debounce = null;
  }
}
