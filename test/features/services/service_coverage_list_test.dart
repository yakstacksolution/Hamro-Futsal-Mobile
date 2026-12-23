import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';
import 'package:hamro_futsal/features/services/data/model/subscription_models.dart';
import 'package:hamro_futsal/features/services/presentation/widgets/services_widgets.dart';

VenueCoverage _venue(
  int id,
  String status, {
  int daysLeft = 0,
  bool pending = false,
  Map<String, dynamic>? next,
}) => VenueCoverage.maybeFrom(<String, dynamic>{
  'venue': <String, dynamic>{'id': id, 'name': 'Venue $id'},
  'status': status,
  'status_label': null,
  'days_left': daysLeft,
  'covered_until': status == 'trial' || status == 'active'
      ? '2027-01-01'
      : null,
  'current_subscription': status == 'trial' || status == 'active'
      ? <String, dynamic>{
          'id': id,
          'type': status,
          'package': 'Growth',
          'starts_on': '2026-12-02',
          'ends_on': '2027-01-01',
          'days_left': daysLeft,
          'total_days': 31,
          'progress_percent': 40,
        }
      : null,
  'next_subscription': next,
  'ended_on': status == 'expired' ? '2026-11-22' : null,
  'has_pending_payment': pending,
})!;

Future<void> _pump(
  WidgetTester tester,
  List<VenueCoverage> venues, {
  double width = 390,
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 3000);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (BuildContext context, Widget? _) => MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: ServiceCoverageList(venues: venues),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('each state shows what matters for it', (tester) async {
    await _pump(tester, <VenueCoverage>[
      _venue(1, 'trial', daysLeft: 29),
      _venue(2, 'active', daysLeft: 3),
      _venue(3, 'expired'),
      _venue(4, 'none'),
      _venue(
        5,
        'active',
        daysLeft: 20,
        next: <String, dynamic>{'id': 9, 'starts_on': '2027-01-02'},
      ),
    ], width: 320);
    expect(tester.takeException(), isNull);
    // Covered venues: plan, progress, days left.
    expect(find.text('Growth'), findsNWidgets(3));
    expect(find.byType(LinearProgressIndicator), findsNWidgets(3));
    expect(find.text(StringConstants.daysLeft(29)), findsOneWidget);
    // Three days left is flagged.
    expect(find.text(StringConstants.endingSoon), findsOneWidget);
    expect(find.text(StringConstants.noPlanForVenueYet), findsOneWidget);
    expect(
      find.textContaining(StringConstants.renewalStartsOn('')),
      findsOneWidget,
    );
  });

  testWidgets('needs-attention venues come first', (tester) async {
    await _pump(tester, <VenueCoverage>[
      _venue(1, 'trial', daysLeft: 29),
      _venue(2, 'expired'),
      _venue(3, 'active', daysLeft: 2),
    ]);
    double top(int id) =>
        tester.getTopLeft(find.byKey(Key('service-coverage-$id'))).dy;
    expect(top(2), lessThan(top(3)));
    expect(top(3), lessThan(top(1)));
  });

  testWidgets('a long list collapses behind "Show all"', (tester) async {
    await _pump(tester, <VenueCoverage>[
      for (int i = 1; i <= 8; i++) _venue(i, 'trial', daysLeft: 29),
    ]);
    expect(find.byKey(const Key('service-coverage-8')), findsNothing);
    expect(find.text(StringConstants.showAllCount(8)), findsOneWidget);
    await tester.tap(find.byKey(const Key('service-coverage-toggle')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('service-coverage-8')), findsOneWidget);
    expect(find.text(StringConstants.showLess), findsOneWidget);
  });

  testWidgets('a pending payment is called out', (tester) async {
    await _pump(tester, <VenueCoverage>[
      _venue(1, 'trial', daysLeft: 29, pending: true),
    ]);
    expect(find.text(StringConstants.paymentUnderReview), findsOneWidget);
  });
}
