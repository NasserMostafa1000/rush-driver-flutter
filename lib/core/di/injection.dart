import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Riverpod is the DI mechanism for this project.
///
/// Feature-specific providers live inside each feature module.
/// Core providers: dioProvider, appRouterProvider, themeModeProvider,
/// localeProvider, storageServiceProvider.
abstract final class Injection {
  static List<Override> testingOverrides({
    List<Override> extra = const [],
  }) {
    return [...extra];
  }
}
