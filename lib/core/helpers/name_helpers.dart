/// Display helpers for person names (greetings, avatar initials).
abstract final class NameHelpers {
  static String firstName(String fullName, {String fallback = 'Captain'}) {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return fallback;
    return parts.first;
  }

  static String initials(String fullName, {String fallback = 'R'}) {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return fallback;
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }
}
