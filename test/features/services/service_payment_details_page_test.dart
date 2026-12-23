import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hamro_futsal/core/helper/exception_helper.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';
import 'package:hamro_futsal/features/services/data/model/subscription_models.dart';
import 'package:hamro_futsal/features/services/data/repositories/services_repository.dart';
import 'package:hamro_futsal/features/services/presentation/pages/service_payment_details_page.dart';

Map<String, dynamic> _payment(
  String status, {
  String? reason,
  bool pdf = true,
  bool subscriptions = false,
}) => <String, dynamic>{
  'id': 12,
  'title': 'Growth plan · 2 venues',
  'package': <String, dynamic>{
    'id': 2,
    'name': 'Growth',
    'duration_label': '1 month',
  },
  'scope': 'selected',
  'venue_count': 2,
  'venues': <Map<String, dynamic>>[
    <String, dynamic>{
      'venue_id': 1,
      'venue_name': 'Dhananjay sport',
      'amount': 1099,
    },
    <String, dynamic>{
      'venue_id': 61,
      'venue_name': 'Velox futsal',
      'amount': 1099,
    },
  ],
  'unit_price': 1099,
  'amount_due': 2198,
  'amount': 2198,
  'currency': 'NPR',
  'transaction_reference': 'ESEWA-778812',
  'note': 'Paid from the shop account',
  'proof_url': pdf ? 'https://example.com/r.pdf' : '',
  'proof_is_pdf': pdf,
  'status': status,
  'status_label': null,
  'rejection_reason': reason,
  'paid_at': '2026-12-03T10:00:00+05:45',
  'reviewed_at': status == 'pending' ? null : '2026-12-04T09:00:00+05:45',
  if (subscriptions)
    'subscriptions': <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 90,
        'venue_id': 1,
        'starts_on': '2027-01-02',
        'ends_on': '2027-02-01',
      },
    ],
};

class _Repo implements ServicesRepository {
  _Repo(this.json);

  final Map<String, dynamic> json;

  @override
  Future<Either<AppException, SubscriptionPayment>> getPayment(int id) async =>
      right(SubscriptionPayment.fromResponse(<String, dynamic>{'data': json}));

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

Future<void> _pump(
  WidgetTester tester,
  Size size,
  Map<String, dynamic> json,
) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (BuildContext context, Widget? _) => MaterialApp(
        home: ServicePaymentDetailsPage(paymentId: 12, repository: _Repo(json)),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final Size size in const <Size>[
    Size(320, 2000),
    Size(390, 2000),
    Size(820, 1600),
    Size(1440, 1200),
  ]) {
    for (final String status in <String>['pending', 'verified', 'rejected']) {
      testWidgets('$status lays out at ${size.width.toInt()} px', (
        tester,
      ) async {
        await _pump(
          tester,
          size,
          _payment(status, reason: 'Reference not found', subscriptions: true),
        );
        expect(tester.takeException(), isNull);
        expect(find.byKey(const Key('service-payment-hero')), findsOneWidget);
        expect(
          find.byKey(const Key('service-payment-progress')),
          findsOneWidget,
        );
      });
    }
  }

  testWidgets('pending shows the review step and what happens next', (
    tester,
  ) async {
    await _pump(tester, const Size(390, 2000), _payment('pending'));
    expect(find.text(StringConstants.submitted), findsOneWidget);
    expect(find.text(StringConstants.underReview), findsWidgets);
    expect(
      find.text(StringConstants.servicePaymentUnderReviewHint),
      findsOneWidget,
    );
    expect(find.text(StringConstants.reviewedOn), findsNothing);
  });

  testWidgets('rejected shows the reason', (tester) async {
    await _pump(
      tester,
      const Size(390, 2000),
      _payment('rejected', reason: 'Reference not found'),
    );
    expect(
      find.text('${StringConstants.reason}: Reference not found'),
      findsOneWidget,
    );
    expect(find.text(StringConstants.rejected), findsWidgets);
  });

  testWidgets('verified shows each venue\'s new plan period', (tester) async {
    await _pump(
      tester,
      const Size(390, 2000),
      _payment('verified', subscriptions: true),
    );
    expect(find.text(StringConstants.plansCreated), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('service-payment-venue-1')),
        matching: find.byIcon(Icons.event_available_rounded),
      ),
      findsOneWidget,
    );
    // No plan was created for the other venue in this payload.
    expect(
      find.descendant(
        of: find.byKey(const Key('service-payment-venue-61')),
        matching: find.byIcon(Icons.event_available_rounded),
      ),
      findsNothing,
    );
  });

  testWidgets('the reference copies to the clipboard', (tester) async {
    final List<MethodCall> calls = <MethodCall>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (MethodCall call) async {
        calls.add(call);
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    await _pump(tester, const Size(390, 2000), _payment('pending'));
    await tester.tap(find.byKey(const Key('service-payment-copy-reference')));
    await tester.pump();
    final MethodCall copy = calls.firstWhere(
      (MethodCall c) => c.method == 'Clipboard.setData',
    );
    expect((copy.arguments as Map)['text'], 'ESEWA-778812');
    await tester.pumpAndSettle();
  });

  testWidgets('desktop puts the receipt beside the details', (tester) async {
    await _pump(tester, const Size(1440, 1200), _payment('verified'));
    final Rect hero = tester.getRect(
      find.byKey(const Key('service-payment-hero')),
    );
    final Rect receipt = tester.getRect(
      find.byKey(const Key('service-payment-receipt-pdf')),
    );
    expect(receipt.left, greaterThan(hero.right));
    expect(receipt.top, lessThan(hero.bottom));
  });

  testWidgets('phone: every detail label starts on the same left edge', (
    tester,
  ) async {
    await _pump(tester, const Size(320, 2000), _payment('verified'));
    final Finder card = find.byKey(const Key('service-payment-details-card'));
    final List<double> lefts = <double>[
      for (final String label in <String>[
        StringConstants.plan,
        StringConstants.coverage,
        StringConstants.pricePerVenue,
        StringConstants.transactionReference,
        StringConstants.paidOn,
        StringConstants.reviewedOn,
        StringConstants.note,
      ])
        tester
            .getTopLeft(find.descendant(of: card, matching: find.text(label)))
            .dx,
    ];
    expect(lefts.toSet(), hasLength(1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('tablet: details pair up in two columns', (tester) async {
    await _pump(tester, const Size(820, 1600), _payment('verified'));
    final Finder card = find.byKey(const Key('service-payment-details-card'));
    Offset at(String label) => tester.getTopLeft(
      find.descendant(of: card, matching: find.text(label)),
    );
    expect(at(StringConstants.plan).dy, at(StringConstants.coverage).dy);
    expect(
      at(StringConstants.coverage).dx,
      greaterThan(at(StringConstants.plan).dx),
    );
    // Left-column labels line up with each other.
    expect(at(StringConstants.plan).dx, at(StringConstants.pricePerVenue).dx);
    expect(tester.takeException(), isNull);
  });
}
