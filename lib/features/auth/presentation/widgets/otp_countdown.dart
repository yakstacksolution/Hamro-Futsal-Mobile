import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';
import 'package:hamro_futsal/features/auth/domain/otp_request_limit.dart';

/// Seconds left before another code may be requested; 0 when it may.
///
/// Counts towards a point in time instead of ticking a number down, so it is
/// still right after the app has been in the background.
class OtpCountdown extends ValueNotifier<int> {
  OtpCountdown() : super(0);

  /// The usual pause between two codes.
  static const Duration resendDelay = Duration(seconds: 30);

  Timer? _timer;

  /// Waits [resendDelay], or longer when the server asked for longer.
  void startResendDelay({required String email, required String purpose}) {
    final DateTime usual = OtpRequestLimit.now().add(resendDelay);
    final DateTime? blocked = OtpRequestLimit.blockedUntil(
      email: email,
      purpose: purpose,
    );
    _countTo(blocked != null && blocked.isAfter(usual) ? blocked : usual);
  }

  /// Follows only the wait the server asked for; 0 when there is none.
  void followLimit({required String email, required String purpose}) {
    _countTo(OtpRequestLimit.blockedUntil(email: email, purpose: purpose));
  }

  void _countTo(DateTime? until) {
    _timer?.cancel();
    if (until == null) {
      value = 0;
      return;
    }
    void update() {
      final int milliseconds = until
          .difference(OtpRequestLimit.now())
          .inMilliseconds;
      value = milliseconds <= 0 ? 0 : (milliseconds / 1000).ceil();
      if (value == 0) _timer?.cancel();
    }

    _timer = Timer.periodic(const Duration(seconds: 1), (_) => update());
    update();
  }

  /// "Resend code in 25s", or "Resend code in 59:30" for a long wait.
  static String resendLabel(int seconds) => seconds < 60
      ? StringConstants.resendCodeIn(seconds)
      : StringConstants.resendCodeInTime(clock(seconds));

  /// 59:30, or 1:05:00 from an hour up.
  static String clock(int seconds) {
    String two(int value) => value.toString().padLeft(2, '0');
    final int hours = seconds ~/ 3600;
    final int minutes = seconds ~/ 60 % 60;
    final String rest = two(seconds % 60);
    return hours > 0 ? '$hours:${two(minutes)}:$rest' : '$minutes:$rest';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
