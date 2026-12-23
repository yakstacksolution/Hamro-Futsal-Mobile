import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';
import 'package:hamro_futsal/features/bookings/presentation/pages/manual_booking_page.dart';
import 'package:hamro_futsal/features/courts/data/model/venue_court_model.dart';
import 'package:hamro_futsal/features/vendor/presentation/models/vendor_onboarding_drafts.dart';

/// Phone: one list, full-width button. Tablet: a centred column with name
/// and phone paired. Desktop: venue and customer left, payment right.
void main() {
  final List<VenueCourtModel> venues = <VenueCourtModel>[
    VenueCourtModel(
      id: 1,
      title: 'Goal Arena',
      address: 'Kathmandu',
      phone: '9800000000',
      status: 'active',
      courts: const <CourtDraft>[],
    ),
  ];

  Future<void> pump(WidgetTester tester, Size size) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (BuildContext context, Widget? _) => MaterialApp(
          home: ManualBookingPage(
            initialVenues: venues,
            loadCandidatesOnStart: false,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Rect rectOf(WidgetTester tester, String text) =>
      tester.getRect(find.textContaining(text, findRichText: true).first);

  testWidgets('phone keeps the single list', (tester) async {
    await pump(tester, const Size(390, 2000));
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('manual-booking-left-column')), findsNothing);
    expect(find.byKey(const Key('manual-booking-continue')), findsNothing);
    // Name above phone.
    expect(
      rectOf(tester, StringConstants.customerName).top,
      lessThan(rectOf(tester, StringConstants.phoneNumberSentenceCase).top),
    );
  });

  testWidgets('tablet centres one column and pairs name with phone', (
    tester,
  ) async {
    await pump(tester, const Size(820, 4000));
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('manual-booking-left-column')), findsNothing);
    final Rect name = rectOf(tester, StringConstants.customerName);
    final Rect phone = rectOf(tester, StringConstants.phoneNumberSentenceCase);
    expect(name.top, moreOrLessEquals(phone.top, epsilon: 2));
    expect(name.right, lessThan(phone.left));
    // The column is centred, not stretched across the window.
    final Rect venue = rectOf(tester, StringConstants.customerDetails);
    expect(venue.left, greaterThan(60));
    expect(
      tester.getSize(find.byType(ListView).first).height,
      greaterThan(400),
    );
    expect(find.byKey(const Key('manual-booking-continue')), findsOneWidget);
  });

  testWidgets('desktop: venue and customer left, payment right', (
    tester,
  ) async {
    await pump(tester, const Size(1440, 1000));
    expect(tester.takeException(), isNull);
    final Rect left = tester.getRect(
      find.byKey(const Key('manual-booking-left-column')),
    );
    final Rect right = tester.getRect(
      find.byKey(const Key('manual-booking-right-column')),
    );
    expect(left.right, lessThan(right.left));
    // The form fills the window above the action bar, not squeezed out.
    expect(
      tester.getSize(find.byType(SingleChildScrollView).first).height,
      greaterThan(400),
    );
    expect(
      rectOf(tester, StringConstants.customerDetails).right,
      lessThanOrEqualTo(left.right),
    );
    expect(
      rectOf(tester, StringConstants.bookingDetailsSentenceCase).left,
      greaterThanOrEqualTo(right.left),
    );
    // The button is a sensible size, at the right of the bar.
    final Rect button = tester.getRect(
      find.byKey(const Key('manual-booking-continue')),
    );
    expect(button.width, 300);
    expect(button.right, moreOrLessEquals(right.right, epsilon: 1));
  });
}
