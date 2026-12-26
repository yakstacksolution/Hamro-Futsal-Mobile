import 'package:flutter/foundation.dart';

abstract final class OtpPurpose {
  static const String registration = 'registration';
  static const String passwordReset = 'password_reset';
}

/// Remembers how long the server refuses to send another code to an email.
///
/// Kept outside the screens so that leaving one and coming back does not offer
/// a button the server is certain to reject. Another email is not held back:
/// if that one is limited too, the server says so and it is remembered as well.
abstract final class OtpRequestLimit {
  static final Map<String, DateTime> _blockedUntil = <String, DateTime>{};

  /// Replaced only by tests.
  static DateTime Function() now = DateTime.now;

  @visibleForTesting
  static void reset() {
    _blockedUntil.clear();
    now = DateTime.now;
  }

  static String _key(String email, String purpose) =>
      '$purpose|${email.trim().toLowerCase()}';

  static void block({
    required String email,
    required String purpose,
    required Duration duration,
  }) {
    _blockedUntil[_key(email, purpose)] = now().add(duration);
  }

  /// When [email] may ask again, or null when it is not held back.
  static DateTime? blockedUntil({
    required String email,
    required String purpose,
  }) {
    final String key = _key(email, purpose);
    final DateTime? until = _blockedUntil[key];
    if (until == null) return null;
    if (until.isAfter(now())) return until;
    _blockedUntil.remove(key);
    return null;
  }
}
