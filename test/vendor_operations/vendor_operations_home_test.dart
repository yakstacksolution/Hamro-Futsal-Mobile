import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hamro_futsal/core/helper/share_preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:hamro_futsal/core/helper/exception_helper.dart';
import 'package:hamro_futsal/core/theme/futsal_theme.dart';
import 'package:hamro_futsal/core/utils/kathmandu_time.dart';
import 'package:hamro_futsal/features/bookings/data/model/booking_model.dart';
import 'package:hamro_futsal/features/bookings/domain/repository/booking_repository.dart';
import 'package:hamro_futsal/features/vendor_operations/data/vendor_ops_repository.dart';
import 'package:hamro_futsal/features/vendor_operations/domain/ops_models.dart';
import 'package:hamro_futsal/features/vendor_operations/presentation/pages/vendor_operations_home.dart';

class _NoBookings implements BookingRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// Two venues, three courts with different slot lengths, one booking.
class _FakeOpsRepository extends VendorOpsRepository {
  _FakeOpsRepository() : super(bookingRepository: _NoBookings());

  /// The day's one call: the courts with their schedules and the booking,
  /// no server slots — each court is drawn from its schedule.
  @override
  Future<Either<AppException, OpsDayAvailability>> loadDay(
    DateTime date,
  ) async => right(
    OpsDayAvailability(
      date: date,
      courts: _courts,
      bookings: _bookingsOn(date),
    ),
  );

  @override
  Future<Either<AppException, OpsCourtWeekAvailability>> loadCourtWeekSlots({
    required int venueId,
    required int courtId,
    required DateTime start,
    required bool includeEndDate,
    required OpsAvailabilityResponseType type,
  }) async =>
      right(OpsCourtWeekAvailability(courtId: courtId, weekStart: start));

  static const List<OpsCourt> _courts = <OpsCourt>[
    OpsCourt(
      id: 1,
      venueId: 1,
      venueName: 'Dhananjay Sport',
      name: 'Court 1',
      openMinute: 6 * 60,
      closeMinute: 22 * 60,
      basePrice: 1000,
    ),
    OpsCourt(
      id: 2,
      venueId: 1,
      venueName: 'Dhananjay Sport',
      name: 'Court 2',
      slotMinutes: 90,
      openMinute: 6 * 60,
      closeMinute: 21 * 60,
      basePrice: 1500,
    ),
    OpsCourt(
      id: 3,
      venueId: 2,
      venueName: 'Dhanawantary Sports',
      name: 'Court A',
      openMinute: 7 * 60,
      closeMinute: 20 * 60,
      basePrice: 1200,
    ),
  ];

  @override
  Future<Either<AppException, List<BookingModel>>> loadBookingsBetween(
    DateTime from,
    DateTime to,
  ) async => right(_bookingsOn(DateTime(2026, 9, 26)));

  static List<BookingModel> _bookingsOn(DateTime date) => <BookingModel>[
    BookingModel.fromJson(<String, dynamic>{
      'id': 471,
      'booking_code': 'BK-3V0CRW0R',
      'booking_date': isoDate(date),
      'start_time': '18:00:00',
      'end_time': '19:00:00',
      'booking_status': 'confirmed',
      'total_amount': 1200,
      'paid_amount': 600,
      'balance_due': 600,
      'payment_status': 'partial',
      'customer_name': 'Dibya',
      'venue': <String, dynamic>{'id': 1, 'name': 'Dhananjay Sport'},
      'court': <String, dynamic>{'id': 1, 'name': 'Court 1'},
    }),
  ];
}

Future<void> pumpHome(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: FutsalTheme.lightTheme,
      home: Scaffold(
        body: VendorOperationsHome(
          repository: _FakeOpsRepository(),
          demo: false,
        ),
      ),
    ),
  );
  // The day's one call, then the first frame of the board.
  for (int i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    await AppSettings().init(
      SharedPreferencesWrapper(await SharedPreferences.getInstance()),
    );
  });
  setUp(() {
    // 17:30 in Kathmandu on 26 Sep 2026.
    KathmanduClock.debugSetUtcNow(() => DateTime.utc(2026, 9, 26, 11, 45));
  });
  tearDown(() => KathmanduClock.debugSetUtcNow(null));

  testWidgets('phone: court cards, then a court\'s week to book from', (
    tester,
  ) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    await pumpHome(tester, const Size(390, 844));
    expect(tester.takeException(), isNull);

    expect(find.text('Saturday, Sep 26, 2026'), findsOneWidget);
    // The day's card: Dibya paid Rs 600 of 1,200.
    expect(find.text('1 booking'), findsOneWidget);
    expect(find.text('Rs 600 of Rs 1,200 received'), findsOneWidget);
    expect(find.text('Rs 600 due'), findsWidgets);

    // Day view: a card per court.
    expect(find.text('Day'), findsOneWidget);
    expect(find.text('Week'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Dibya'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Court 1 · 1 hour slots'), findsOneWidget);
    expect(find.text('3 of 4 available'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
    expect(find.text('Rs 600 due'), findsWidgets);

    // The day's slots are on the card: Dibya's booking and free slots.
    expect(
      find.bySemanticsLabel(RegExp(r'^Court 1, 6:00 PM, Confirmed, Dibya')),
      findsOneWidget,
    );
    final Finder slot = find.bySemanticsLabel(
      RegExp(r'^Court 1, 7:00 PM, available'),
    );
    await tester.ensureVisible(slot);
    await tester.pump();
    await tester.tap(slot);
    await tester.pump();
    expect(find.textContaining('1 slot · 1 court-h'), findsOneWidget);
    expect(find.text('Review'), findsOneWidget);
    expect(find.text('1 court · Est. NPR 1,000'), findsOneWidget);

    // A 90-minute slot on a second court, then clear — quietly, no snackbar.
    final Finder other = find.bySemanticsLabel(
      RegExp(r'^Court 2, .*available'),
    );
    await tester.scrollUntilVisible(
      other.first,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.ensureVisible(other.first);
    await tester.pump();
    await tester.tap(other.first);
    await tester.pump();
    expect(find.textContaining('2 slots · 2.5 court-h'), findsOneWidget);
    expect(find.text('2 courts · Est. NPR 2,500'), findsOneWidget);

    await tester.tap(find.byTooltip('Clear selection'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Review'), findsNothing);
    expect(find.byType(SnackBar), findsNothing);
    expect(find.text('Undo'), findsNothing);

    // The Week tab shows a court's whole week as a table.
    await tester.ensureVisible(find.text('Week').first);
    await tester.pump();
    await tester.tap(find.text('Week').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('ops-week-table')), findsOneWidget);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('desktop: court cards and the side booking panel', (
    tester,
  ) async {
    final SemanticsHandle semantics = tester.ensureSemantics();
    await pumpHome(tester, const Size(1440, 1200));
    expect(tester.takeException(), isNull);

    expect(find.text('Dibya'), findsOneWidget);

    // Picking a free slot on a court card opens the panel beside it.
    final Finder slot = find.bySemanticsLabel(
      RegExp(r'^Court 1, 8:00 PM, available'),
    );
    await tester.ensureVisible(slot);
    await tester.pump();
    await tester.tap(slot);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Continue'), findsOneWidget);
    expect(find.textContaining('1 slot · 1 court-h'), findsOneWidget);

    // The top of a card opens that court's week.
    await tester.ensureVisible(find.text('Court 1 · 1 hour slots'));
    await tester.pump();
    await tester.tap(find.text('Court 1 · 1 hour slots'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('ops-week-table')), findsOneWidget);
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  for (final Size size in const <Size>[
    Size(320, 640),
    Size(600, 960),
    Size(800, 1280),
    Size(1024, 768),
  ]) {
    testWidgets('lays out without errors at ${size.width.toInt()} px', (
      tester,
    ) async {
      await pumpHome(tester, size);
      expect(tester.takeException(), isNull);
      // The court cards can sit below the fold on short screens.
      await tester.scrollUntilVisible(
        find.textContaining('Court 2 · '),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.textContaining('Court 2 · '), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a card narrows to its booked, free or unpaid slots', (
    tester,
  ) async {
    await pumpHome(tester, const Size(390, 1600));
    final Finder card = find.ancestor(
      of: find.text('Court 1 · 1 hour slots'),
      matching: find.byType(RepaintBoundary),
    );
    Finder inCard(String text) => find
        .descendant(of: card.first, matching: find.textContaining(text))
        .first;
    Finder books = find.descendant(of: card.first, matching: find.text('Book'));
    expect(books, findsNWidgets(3));

    await tester.tap(inCard('Booked 1'));
    await tester.pump();
    expect(books, findsNothing);
    expect(find.text('Dibya'), findsOneWidget);

    await tester.tap(inCard('Available 3'));
    await tester.pump();
    expect(books, findsNWidgets(3));
    expect(find.text('Dibya'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the days run from today, and a long day opens short', (
    tester,
  ) async {
    await pumpHome(tester, const Size(390, 1600));
    expect(find.text('Sep 26 – Oct 2, 2026'), findsOneWidget);
    expect(find.text('Today'), findsNothing);

    // Tomorrow: all 16 hours of Court 1 but Dibya's are free.
    await tester.tap(find.text('27'));
    for (int i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.text('Sep 26 – Oct 2, 2026'), findsOneWidget);
    expect(find.text('Sun, Sep 27'), findsOneWidget);
    expect(find.text('15 of 16 available'), findsOneWidget);
    // His 6 PM is past the first six slots.
    expect(find.text('Dibya'), findsNothing);
    await tester.tap(find.text('Show all (16)'));
    await tester.pump();
    expect(find.text('Dibya'), findsOneWidget);

    await tester.tap(find.byTooltip('Next week'));
    for (int i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.text('Oct 3 – 9, 2026'), findsOneWidget);
    await tester.tap(find.text('Today'));
    for (int i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.text('1 booking'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the summary follows Day and Week, and the court chosen', (
    tester,
  ) async {
    await pumpHome(tester, const Size(320, 1600));

    /// The number beside [label].
    String over(String label) {
      final Finder line = find
          .ancestor(
            of: find.descendant(
              of: find.byKey(const Key('ops-summary')),
              matching: find.text(label),
            ),
            matching: find.byType(Row),
          )
          .first;
      return tester
          .widget<Text>(
            find.descendant(of: line, matching: find.byType(Text)).first,
          )
          .data!;
    }

    expect(find.text('All courts'), findsOneWidget);
    expect(over('Booked'), '1');
    expect(over('Paid'), '0');
    expect(over('Partial'), '1');
    expect(over('Unpaid'), '0');
    expect(find.text('Rs 600 of Rs 1,200 received'), findsOneWidget);
    // Small: the days and the first court stay in reach.
    expect(
      tester.getSize(find.byKey(const Key('ops-summary'))).height,
      lessThan(190),
    );
    final int today = int.parse(over('Available'));
    expect(today, greaterThan(3));

    await tester.tap(find.text('Week').first);
    for (int i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    final Finder summary = find.byKey(const Key('ops-summary'));
    Finder inSummary(String text) =>
        find.descendant(of: summary, matching: find.textContaining(text));
    expect(inSummary('Sep 26 – Oct 2'), findsOneWidget);
    expect(inSummary('Court 1'), findsOneWidget);
    final String first = over('Available');
    expect(int.parse(first), greaterThan(0));

    await tester.tap(find.text('Court 2').last);
    for (int i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(inSummary('Court 2'), findsOneWidget);
    expect(over('Available'), isNot(first));
    expect(over('Booked'), '0');

    await tester.tap(find.text('Day').first);
    await tester.pump(const Duration(milliseconds: 300));
    expect(over('Available'), '$today');
    expect(tester.takeException(), isNull);
  });
}
