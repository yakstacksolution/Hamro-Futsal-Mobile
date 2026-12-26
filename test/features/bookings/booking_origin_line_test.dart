import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hamro_futsal/features/bookings/data/model/booking_model.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/booking_list_card.dart';

BookingModel _booking({
  String? type = 'manual',
  bool recurring = false,
  String? createdAt = '2020-12-24 19:17:47',
}) => BookingModel.fromJson(<String, dynamic>{
  'id': 625,
  'booking_code': 'BK-UEOV1DP0',
  'booking_type': type,
  'is_recurring': recurring,
  'recurrence_type': recurring ? 'custom' : null,
  'booking_date': '2026-12-25',
  'start_time': '06:00:00',
  'end_time': '07:00:00',
  'total_amount': 1300,
  'booking_status': 'confirmed',
  'customer_name': 'Rakesh',
  'created_at': createdAt,
  'venue': <String, dynamic>{'id': 61, 'name': 'Green Turf'},
  'court': <String, dynamic>{'id': 14, 'name': 'Court A'},
});

Future<void> _pump(
  WidgetTester tester,
  BookingModel booking, {
  double width = 390,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 700);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: <Widget>[
            BookingListCard(booking: booking, forVendor: true),
          ],
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('the day of play and the day of booking are both there', (
    WidgetTester tester,
  ) async {
    await _pump(tester, _booking());
    expect(find.text('Dec 25, 2026 · 1 h · Futsal'), findsOneWidget);
    expect(find.text('Booked on Dec 24, 2020, 7:17 PM'), findsOneWidget);
    expect(find.text('Walk-in'), findsOneWidget);
  });

  testWidgets('a repeating booking says so', (WidgetTester tester) async {
    await _pump(tester, _booking(type: 'regular', recurring: true));
    expect(find.text('Regular · Recurring'), findsOneWidget);
    expect(find.textContaining('Custom'), findsNothing);
  });

  testWidgets('nothing is made up when the server sends neither', (
    WidgetTester tester,
  ) async {
    await _pump(tester, _booking(type: null, createdAt: null));
    expect(find.textContaining('Booked on'), findsNothing);
    expect(find.text('Walk-in'), findsNothing);
  });

  testWidgets('both fit on a small phone', (WidgetTester tester) async {
    await _pump(tester, _booking(recurring: true), width: 320);
    expect(find.text('Walk-in · Recurring'), findsOneWidget);
    expect(find.text('Booked on Dec 24, 2020, 7:17 PM'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('this year goes without saying, and all is on one line', (
    WidgetTester tester,
  ) async {
    final int year = DateTime.now().year;
    await _pump(
      tester,
      _booking(recurring: true, createdAt: '$year-01-05 19:17:47'),
    );
    expect(find.text('Booked on Jan 05, 7:17 PM'), findsOneWidget);
  });

  testWidgets('the booking ID is across from the day, or below it', (
    WidgetTester tester,
  ) async {
    final Finder id = find.text('BK-UEOV1DP0');
    final Finder day = find.text('Dec 25, 2026 · 1 h · Futsal');
    final Finder card = find.byType(BookingListCard);
    // Test letters are far wider than real ones, hence the width.
    await _pump(tester, _booking(), width: 700);
    expect(tester.getTopLeft(id).dy, tester.getTopLeft(day).dy);
    expect(tester.getTopRight(id).dx, tester.getTopRight(card).dx - 16);
    await _pump(tester, _booking(), width: 320);
    expect(id, findsOneWidget);
    expect(
      tester.getTopLeft(id).dy,
      greaterThanOrEqualTo(tester.getBottomLeft(day).dy),
    );
    expect(tester.takeException(), isNull);
  });
}
