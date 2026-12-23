import 'dart:async';

/// A vendor booking action refused because a venue's service plan is not
/// active (`403` with `code: subscription_required`).
class SubscriptionRequired {
  const SubscriptionRequired({required this.message, this.venueIds = const []});

  final String message;
  final List<int> venueIds;
}

/// Raised by the API layer, answered by the app shell, which sends the vendor
/// to the Services screen to renew.
final class SubscriptionRequiredSignal {
  SubscriptionRequiredSignal._();

  static final SubscriptionRequiredSignal instance =
      SubscriptionRequiredSignal._();

  final StreamController<SubscriptionRequired> _controller =
      StreamController<SubscriptionRequired>.broadcast();

  Stream<SubscriptionRequired> get stream => _controller.stream;

  /// Reports [body] when it is a `subscription_required` refusal; any other
  /// error body is ignored. Returns whether it was one.
  bool reportIfRequired(dynamic body) {
    final SubscriptionRequired? event = parse(body);
    if (event == null) return false;
    _controller.add(event);
    return true;
  }

  static SubscriptionRequired? parse(dynamic body) {
    if (body is! Map) return null;
    if (body['code']?.toString() != 'subscription_required') return null;
    final dynamic ids = body['venue_ids'];
    return SubscriptionRequired(
      message: body['message']?.toString().trim() ?? '',
      venueIds: ids is List
          ? ids
                .map((dynamic id) => int.tryParse(id.toString()))
                .whereType<int>()
                .toList(growable: false)
          : const <int>[],
    );
  }
}
