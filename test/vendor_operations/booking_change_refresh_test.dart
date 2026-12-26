import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:hamro_futsal/core/api/api_client/result.dart';
import 'package:hamro_futsal/core/helper/bookings_changed_signal.dart';
import 'package:hamro_futsal/core/utils/kathmandu_time.dart';
import 'package:hamro_futsal/features/bookings/domain/repository/booking_repository.dart';
import 'package:hamro_futsal/features/vendor_operations/data/data_source/vendor_ops_remote_data_source.dart';
import 'package:hamro_futsal/features/vendor_operations/data/service/vendor_ops_socket_service.dart';
import 'package:hamro_futsal/features/vendor_operations/data/vendor_ops_repository.dart';
import 'package:hamro_futsal/features/vendor_operations/presentation/bloc/vendor_ops_bloc.dart';

const String _today = '2026-12-25';

/// Two courts as staging sends them; [paid] is what booking 644 has paid, and
/// [booked] whether court 14 has booking 637.
class _Server implements VendorOpsRemoteDataSource {
  double paid = 900;
  bool booked = false;
  final List<String> asked = <String>[];
  Completer<void>? gate;

  Map<String, dynamic> _slot(
    int venue,
    int court,
    String from,
    String to, {
    int? id,
    double total = 1200,
    double paid = 0,
    List<(String, String)> times = const <(String, String)>[],
  }) {
    final Map<String, dynamic>? booking = id == null
        ? null
        : <String, dynamic>{
            'id': id,
            'booking_code': 'BK-$id',
            'booking_status': 'confirmed',
            'payment_status': 'partial',
            'customer_name': 'Raj',
            'booking_date': _today,
            'start_time': times.first.$1,
            'end_time': times.last.$2,
            'total_amount': total,
            'paid_amount': paid,
            'balance_due': total - paid,
            'slots': <Map<String, dynamic>>[
              for (final (String s, String e) in times)
                <String, dynamic>{
                  'id': s.hashCode,
                  'date': _today,
                  'start_time': s,
                  'end_time': e,
                  'price': 1200,
                  'status': 'confirmed',
                },
            ],
          };
    // Slots that have started are "past" whether or not they were booked.
    return <String, dynamic>{
      'venue_id': venue,
      'court_id': court,
      'date': _today,
      'start_time': from,
      'end_time': to,
      'status': 'unavailable',
      'reason': 'past_slot_not_bookable',
      'cell_type': 'past',
      'booking': booking,
      'booking_detail': booking,
    };
  }

  @override
  Future<Result> getCourtAvailabilitySlots({
    int? venueId,
    int? courtId,
    required String startDate,
    String? endDate,
    String type = 'week',
  }) async {
    asked.add(type);
    const List<(String, String)> times = <(String, String)>[
      ('18:00:00', '19:00:00'),
      ('20:33:00', '21:33:00'),
    ];
    Map<String, dynamic> court(int venue, int id, List<dynamic> slots) =>
        <String, dynamic>{
          'id': venue,
          'name': 'Venue $venue',
          'courts': <dynamic>[
            <String, dynamic>{
              'id': id,
              'venue_id': venue,
              'name': 'Court $id',
              'days': <dynamic>[
                <String, dynamic>{'date': _today, 'slots': slots},
              ],
            },
          ],
        };
    final dynamic body = <String, dynamic>{
      'data': <String, dynamic>{
        'venues': <dynamic>[
          if (courtId == null || courtId == 6)
            court(1, 6, <dynamic>[
              _slot(1, 6, '06:00:00', '07:00:00'),
              for (final (String s, String e) in times)
                _slot(
                  1,
                  6,
                  s,
                  e,
                  id: 644,
                  total: 2475,
                  paid: paid,
                  times: times,
                ),
            ]),
          if (courtId == null || courtId == 14)
            court(2, 14, <dynamic>[
              _slot(
                2,
                14,
                '09:00:00',
                '10:00:00',
                id: booked ? 637 : null,
                paid: 300,
                times: const <(String, String)>[('09:00:00', '10:00:00')],
              ),
            ]),
        ],
      },
    };
    await gate?.future;
    if (type == 'week') {
      // One court's week comes as its days alone.
      final dynamic only =
          // ignore: avoid_dynamic_calls
          body['data']['venues'][0]['courts'][0]['days'];
      return Result<dynamic, dynamic>.success(<String, dynamic>{
        'data': <String, dynamic>{'days': only},
      });
    }
    return Result<dynamic, dynamic>.success(body);
  }
}

class _NoBookings implements BookingRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw StateError('Unexpected bookings call: ${invocation.memberName}');
}

void main() {
  // 25 Dec 2026, 21:45 in Kathmandu.
  DateTime utc = DateTime.utc(2026, 12, 25, 16);
  late _Server server;
  late VendorOpsBloc bloc;

  setUp(() async {
    utc = DateTime.utc(2026, 12, 25, 16);
    KathmanduClock.debugSetUtcNow(() => utc);
    server = _Server();
    bloc = VendorOpsBloc(
      repository: VendorOpsRepository(
        bookingRepository: _NoBookings(),
        remoteDataSource: server,
      ),
      socket: const NoopVendorOpsSocketService(),
    )..add(const VendorOpsStarted());
    await pumpEventQueue();
    server.asked.clear();
  });
  tearDown(() async {
    await bloc.close();
    KathmanduClock.debugSetUtcNow(null);
  });

  Future<void> settle() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    await pumpEventQueue();
  }

  test('bookings count although their slots are past', () {
    expect(bloc.state.summary.bookingCount, 1);
    expect(bloc.state.summary.bookedMinutes, 120);
    expect(bloc.state.summary.bookingValue, 2475);
    expect(bloc.state.summary.paidValue, 900);
  });

  test('a change made on any page shows, for one request', () async {
    server
      ..paid = 2475
      ..booked = true;
    BookingsChangedSignal.instance
      ..raise()
      ..raise();
    await settle();
    expect(server.asked, <String>['day']);
    expect(bloc.state.summary.bookingCount, 2);
    expect(bloc.state.summary.paidValue, 2775);
    expect(bloc.state.summary.outstanding, 900);
  });

  test('the booking panel refreshing as well is not a second one', () async {
    BookingsChangedSignal.instance.raise();
    bloc.add(const VendorOpsRefreshed(silent: true));
    await settle();
    expect(server.asked, <String>['day']);
  });

  test('changed while on Week, the day is read again', () async {
    bloc.add(const VendorOpsViewChanged(OpsAvailabilityView.week));
    await pumpEventQueue();
    server.asked.clear();
    // Another court's booking: the week on screen stays the same.
    server.booked = true;
    BookingsChangedSignal.instance.raise();
    await settle();
    expect(server.asked, <String>['week']);
    bloc.add(const VendorOpsViewChanged(OpsAvailabilityView.day));
    await pumpEventQueue();
    expect(server.asked, <String>['week', 'day']);
    expect(bloc.state.summary.bookingCount, 2);
  });

  test('an answer from before the change does not stay', () async {
    bloc.add(const VendorOpsViewChanged(OpsAvailabilityView.week));
    await pumpEventQueue();
    server.asked.clear();
    final Completer<void> slow = server.gate = Completer<void>();
    bloc.add(const VendorOpsRefreshed(silent: true, background: true));
    await pumpEventQueue();
    server
      ..gate = null
      ..paid = 2475;
    BookingsChangedSignal.instance.raise();
    await settle();
    slow.complete();
    await pumpEventQueue();
    expect(server.asked, <String>['week', 'week']);
    expect(bloc.state.weekBookings.single.paidAmount, 2475);
  });

  test('coming back asks only when it has been a while', () async {
    bloc.add(const VendorOpsShown());
    await pumpEventQueue();
    expect(server.asked, isEmpty);
    utc = utc.add(const Duration(seconds: 40));
    server.booked = true;
    bloc.add(const VendorOpsShown());
    await pumpEventQueue();
    expect(server.asked, <String>['day']);
    expect(bloc.state.summary.bookingCount, 2);
  });

  test('only a request that worked says so', () async {
    int raised = 0;
    final StreamSubscription<void> heard = BookingsChangedSignal.instance.stream
        .listen((_) => raised++);
    addTearDown(heard.cancel);
    await BookingsChangedSignal.instance.after(
      Future<Result>.value(
        Result<dynamic, dynamic>.error(DataError('', 0, null)),
      ),
    );
    await pumpEventQueue();
    expect(raised, 0);
    await BookingsChangedSignal.instance.after(
      Future<Result>.value(
        Result<dynamic, dynamic>.success(const <String, dynamic>{}),
      ),
    );
    await pumpEventQueue();
    expect(raised, 1);
  });
}
