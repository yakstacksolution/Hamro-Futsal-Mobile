import 'package:flutter_test/flutter_test.dart';
import 'package:hamro_futsal/features/bookings/data/model/booking_model.dart';
import 'package:hamro_futsal/features/bookings/presentation/utils/booking_search.dart';

void main() {
  final BookingModel booking = BookingModel.fromJson(<String, dynamic>{
    'id': 7,
    'booking_code': 'BK-9BSUCLB3',
    'booking_date': '2026-08-12',
    'start_time': '18:00:00',
    'end_time': '19:00:00',
    'booking_status': 'pending',
    'payment_status': 'partial',
    'customer_name': 'Dilli Bhandari',
    'customer_phone': '9800000000',
    'venue': <String, dynamic>{
      'name': 'Dhananjay Sports',
      'address': 'Kathmandu',
    },
    'court': <String, dynamic>{'name': 'Court A'},
  });

  test('matches booking identity, venue and customer values', () {
    expect(bookingMatchesSearch(booking, '9bsuclb3'), isTrue);
    expect(bookingMatchesSearch(booking, 'dhananjay'), isTrue);
    expect(bookingMatchesSearch(booking, 'court a'), isTrue);
    expect(bookingMatchesSearch(booking, 'dilli'), isTrue);
    expect(bookingMatchesSearch(booking, '9800000000'), isTrue);
  });

  test('matches status, date and display time', () {
    expect(bookingMatchesSearch(booking, 'pending'), isTrue);
    expect(bookingMatchesSearch(booking, '12/08/2026'), isTrue);
    expect(bookingMatchesSearch(booking, '6:00 pm'), isTrue);
  });

  test('matches words in any order, spaced numbers and a # code', () {
    for (final String query in <String>[
      'court a dilli',
      'dhananjay  dilli',
      '980-000 0000',
      '+977 9800000000',
      '#BK-9BSUCLB3',
      '7',
      ' Aug 12 ',
    ]) {
      expect(bookingMatchesSearch(booking, query), isTrue, reason: query);
    }
    expect(bookingMatchesSearch(booking, 'dilli court b'), isFalse);
    expect(bookingMatchesSearch(booking, 'dilli pokhara'), isFalse);
  });

  test('returns false when no searchable value matches', () {
    expect(bookingMatchesSearch(booking, 'pokhara'), isFalse);
  });

  test('includes both boundaries of a selected date range', () {
    expect(
      bookingFallsWithinDateRange(
        booking,
        fromDate: DateTime(2026, 8, 12),
        toDate: DateTime(2026, 8, 12),
      ),
      isTrue,
    );
    expect(
      bookingFallsWithinDateRange(booking, fromDate: DateTime(2026, 8, 13)),
      isFalse,
    );
    expect(
      bookingFallsWithinDateRange(booking, toDate: DateTime(2026, 8, 11)),
      isFalse,
    );
  });

  test('sorts bookings by date in ascending and descending order', () {
    final BookingModel earlier = BookingModel.fromJson(<String, dynamic>{
      'id': 1,
      'booking_date': '2026-07-01',
      'start_time': '10:00:00',
      'booking_status': 'pending',
    });
    final BookingModel later = BookingModel.fromJson(<String, dynamic>{
      'id': 2,
      'booking_date': '2026-09-01',
      'start_time': '08:00:00',
      'booking_status': 'confirmed',
    });

    expect(
      sortBookingsByDate(<BookingModel>[
        later,
        earlier,
      ], BookingDateOrder.ascending).map((BookingModel item) => item.id),
      <int>[1, 2],
    );
    expect(
      sortBookingsByDate(<BookingModel>[
        earlier,
        later,
      ], BookingDateOrder.descending).map((BookingModel item) => item.id),
      <int>[2, 1],
    );
  });

  test('nearest first: next, further ahead, then what is over', () {
    BookingModel at(int id, String date, String start, String end) =>
        BookingModel.fromJson(<String, dynamic>{
          'id': id,
          'booking_date': date,
          'start_time': start,
          'end_time': end,
          'booking_status': 'confirmed',
        });
    final List<BookingModel> rows = <BookingModel>[
      at(1, '2027-01-20', '06:00:00', '07:00:00'),
      at(2, '2026-12-27', '06:00 PM', '07:00 PM'),
      at(3, '2026-12-27', '10:00 AM', '11:00 AM'),
      at(4, '2026-12-26', '20:00:00', '21:00:00'),
      // Being played now.
      at(5, '2026-12-26', '14:00:00', '15:00:00'),
      // Over, earlier today and before.
      at(6, '2026-12-26', '06:00:00', '07:00:00'),
      at(7, '2026-12-20', '06:00:00', '07:00:00'),
      at(8, '2026-12-25', '06:00:00', '07:00:00'),
      // Past midnight.
      at(9, '2026-12-26', '23:00:00', '00:00:00'),
    ];
    List<int> sorted(BookingDateOrder order) => sortBookingsByDate(
      rows,
      order,
      now: DateTime(2026, 12, 26, 14, 30),
    ).map((BookingModel b) => b.id).toList();
    expect(sorted(BookingDateOrder.descending), <int>[
      5, 4, 9, 3, 2, 1, 6, 8, 7, //
    ]);
    expect(sorted(BookingDateOrder.ascending), <int>[
      7, 8, 6, 5, 4, 9, 3, 2, 1, //
    ]);
  });
}
