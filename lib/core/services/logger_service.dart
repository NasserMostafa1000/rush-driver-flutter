import 'package:logger/logger.dart';

/// App-wide logger wrapper.
abstract final class LoggerService {
  static final Logger instance = Logger(
    printer: PrettyPrinter(
      methodCount: 0,
      errorMethodCount: 5,
      lineLength: 80,
      colors: false,
    ),
  );

  static void d(String message) => instance.d(message);
  static void i(String message) => instance.i(message);
  static void w(String message) => instance.w(message);
  static void e(String message, [Object? error, StackTrace? stack]) =>
      instance.e(message, error: error, stackTrace: stack);
}
