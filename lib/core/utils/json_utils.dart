/// Tolerant JSON readers (Laravel returns many numerics as strings).
abstract final class Json {
  static double toDouble(Object? v, [double fallback = 0]) {
    if (v == null) return fallback;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString()) ?? fallback;
  }

  static int toInt(Object? v, [int fallback = 0]) {
    if (v == null) return fallback;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString()) ?? fallback;
  }

  static String? toStringOrNull(Object? v) => v?.toString();

  static Map<String, dynamic> asMap(Object? v) =>
      v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{};

  static List<dynamic> asList(Object? v) =>
      v is List ? List<dynamic>.from(v) : <dynamic>[];
}
