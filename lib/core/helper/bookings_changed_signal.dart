import 'dart:async';

import 'package:hamro_futsal/core/api/api_client/result.dart';

/// Says that this device made or changed a booking.
///
/// Raised by the API layer once the server has accepted it, whichever page
/// asked; answered by every page that shows bookings, so none of them keeps
/// what it read before.
final class BookingsChangedSignal {
  BookingsChangedSignal._();

  static final BookingsChangedSignal instance = BookingsChangedSignal._();

  final StreamController<void> _controller = StreamController<void>.broadcast();

  Stream<void> get stream => _controller.stream;

  void raise() => _controller.add(null);

  /// Passes on what [request] answers, raising the signal when it succeeded.
  Future<Result> after(Future<Result> request) async {
    final Result result = await request;
    if (result.isSuccess()) raise();
    return result;
  }
}
