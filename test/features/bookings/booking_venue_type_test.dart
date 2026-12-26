import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hamro_futsal/features/bookings/data/model/booking_model.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/booking_shared_widgets.dart';

BookingModel _booking([
  Map<String, dynamic> extra = const <String, dynamic>{},
]) => BookingModel.fromJson(<String, dynamic>{
  'id': 1,
  'booking_ref': 'BK-1',
  'booking_date': '2026-12-24',
  'start_time': '06:00',
  'end_time': '07:00',
  'booking_status': 'confirmed',
  ...extra,
});

void main() {
  const Map<String, dynamic> cricksal = <String, dynamic>{
    'id': 2,
    'name': 'Cricksal',
  };

  test('reads the type wherever the API puts it', () {
    for (final Map<String, dynamic> json in <Map<String, dynamic>>[
      <String, dynamic>{'venue_type': cricksal},
      <String, dynamic>{'venue_type': 'Cricksal'},
      <String, dynamic>{'venue_type_name': 'Cricksal'},
      <String, dynamic>{
        'venue': <String, dynamic>{'id': 34, 'venue_type': cricksal},
      },
      <String, dynamic>{
        'court': <String, dynamic>{
          'venue': <String, dynamic>{'id': 34, 'venue_type': cricksal},
        },
      },
    ]) {
      expect(_booking(json).displayVenueType, 'Cricksal', reason: '$json');
    }
  });

  test('is Futsal when null, missing or blank', () {
    expect(_booking().displayVenueType, 'Futsal');
    expect(
      _booking(<String, dynamic>{'venue_type': null}).displayVenueType,
      'Futsal',
    );
    expect(
      _booking(<String, dynamic>{'venue_type': ''}).displayVenueType,
      'Futsal',
    );
  });

  test('survives the cache', () {
    final BookingModel booking = _booking(<String, dynamic>{
      'venue_type': cricksal,
    });
    expect(BookingModel.fromJson(booking.toJson()).venueType, 'Cricksal');
    expect(BookingModel.fromJson(_booking().toJson()).venueType, isNull);
  });

  testWidgets('the list card shows it', (WidgetTester tester) async {
    for (final (BookingModel booking, String name) in <(BookingModel, String)>[
      (_booking(), 'Futsal'),
      (_booking(<String, dynamic>{'venue_type': cricksal}), 'Cricksal'),
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: BookingCard(booking: booking)),
          ),
        ),
      );
      expect(find.text('Venue Type: $name'), findsOneWidget);
    }
  });
}
