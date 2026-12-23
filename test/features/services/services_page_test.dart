import 'dart:typed_data';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hamro_futsal/core/date_time/app_date_format.dart';
import 'package:hamro_futsal/core/helper/exception_helper.dart';
import 'package:hamro_futsal/core/helper/subscription_required_signal.dart';
import 'package:hamro_futsal/core/routers/notification_redirection.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';
import 'package:hamro_futsal/core/utils/upload_attachment.dart';
import 'package:hamro_futsal/core/widgets/custom_button.dart';
import 'package:hamro_futsal/features/services/data/model/subscription_models.dart';
import 'package:hamro_futsal/features/services/data/repositories/services_repository.dart';
import 'package:hamro_futsal/features/services/presentation/pages/service_payment_history_page.dart';
import 'package:hamro_futsal/features/services/presentation/pages/service_payment_page.dart';
import 'package:hamro_futsal/features/services/presentation/pages/services_page.dart';

// Shaped like the API doc's examples.
const Map<String, dynamic> _packagesJson = <String, dynamic>{
  'status': true,
  'data': <String, dynamic>{
    'packages': <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 1,
        'name': '1 Month',
        'monthly_price': 1000,
        'duration_months': 1,
        'duration_label': '1 month',
        'gross_price': 1000,
        'final_price': 1000,
        'discount_amount': 0,
        'discount_percent': 0,
        'effective_monthly_price': 1000,
        'save_percent': 0,
        'badge': null,
        'is_popular': false,
      },
      <String, dynamic>{
        'id': 2,
        'name': '6 Months',
        'monthly_price': 1000,
        'duration_months': 6,
        'duration_label': '6 months',
        'gross_price': 6000,
        'final_price': 5400,
        'discount_amount': 600,
        'discount_percent': 10,
        'effective_monthly_price': 900,
        'save_percent': 10,
        'badge': 'Most popular',
        'is_popular': true,
      },
    ],
  },
};

Map<String, dynamic> _venue(
  int id,
  String name,
  String status, {
  bool pending = false,
  int daysLeft = 0,
}) => <String, dynamic>{
  'venue': <String, dynamic>{'id': id, 'name': name, 'slug': 'v$id'},
  'status': status,
  'status_label': null,
  'is_covered': status == 'trial' || status == 'active',
  'days_left': daysLeft,
  'covered_until': '2026-12-20',
  'current_subscription': null,
  'next_subscription': null,
  'ended_on': status == 'expired' ? '2026-11-22' : null,
  'has_pending_payment': pending,
};

Map<String, dynamic> _overviewJson({
  bool pendingOnArena = false,
}) => <String, dynamic>{
  'status': true,
  'data': <String, dynamic>{
    'is_exempt': false,
    'summary': <String, dynamic>{
      'state': 'trial',
      'state_label': 'Free trial',
      'venue': <String, dynamic>{'id': 7, 'name': 'Goal Arena'},
      'type': 'trial',
      'starts_on': '2026-11-20',
      'ends_on': '2026-12-20',
      'covered_until': '2026-12-20',
      'days_left': 18,
      'total_days': 30,
      'progress_percent': 40,
      'venues_covered': 2,
      'venues_total': 3,
      'needs_renewal': true,
      'message': 'Renew Kick Off to keep taking bookings.',
    },
    'counts': <String, int>{
      'trial': 1,
      'active': 1,
      'expired': 1,
      'scheduled': 0,
      'none': 0,
    },
    'payments': <String, int>{'count': 2, 'pending_count': 0},
    'venues': <Map<String, dynamic>>[
      _venue(7, 'Goal Arena', 'trial', daysLeft: 18, pending: pendingOnArena),
      _venue(8, 'Strike Zone', 'active', daysLeft: 120),
      _venue(9, 'Kick Off', 'expired'),
    ],
  },
};

Map<String, dynamic> _checkoutJson(List<int> ids) => <String, dynamic>{
  'status': true,
  'data': <String, dynamic>{
    'package': <String, dynamic>{'id': 2, 'name': '6 Months'},
    'title': '6 Months plan · ${ids.length} venues',
    'currency': 'NPR',
    'unit_price': 5400,
    'venue_count': ids.length,
    'items': <Map<String, dynamic>>[
      for (final int id in ids)
        <String, dynamic>{
          'venue_id': id,
          'venue_name': 'Venue $id',
          'status': 'trial',
          'status_label': 'Free trial',
          'amount': 5400,
          'starts_on': '2026-12-03',
          'ends_on': '2027-06-20',
          'bonus_days': id == 7 ? 17 : 0,
        },
    ],
    'total': 5400 * ids.length,
    'pay_to': <String, dynamic>{
      'name': 'Hamro Futsal',
      'qr_image': null,
      'qr_codes': <dynamic>[],
    },
  },
};

Map<String, dynamic> _paymentJson(int id, String status, {String? reason}) =>
    <String, dynamic>{
      'id': id,
      'title': '6 Months plan · 2 venues',
      'package': <String, dynamic>{'id': 2, 'name': '6 Months'},
      'scope': 'selected',
      'venue_count': 2,
      'venues': <Map<String, dynamic>>[
        <String, dynamic>{
          'venue_id': 7,
          'venue_name': 'Goal Arena',
          'amount': 5400,
        },
      ],
      'unit_price': 5400,
      'amount_due': 10800,
      'amount': 10800,
      'currency': 'NPR',
      'transaction_reference': 'TXN$id',
      'note': null,
      'proof_url': 'https://example.com/p.jpg',
      'proof_is_pdf': false,
      'status': status,
      'status_label': null,
      'rejection_reason': reason,
      'paid_at': '2026-12-02T10:00:00+05:45',
      'reviewed_at': null,
    };

class _FakeRepository implements ServicesRepository {
  _FakeRepository({this.failOverview = false, this.pendingOnArena = false});

  bool failOverview;
  final bool pendingOnArena;
  SubscriptionOrder? lastCheckout;
  SubscriptionPaymentSubmission? lastSubmission;
  Either<AppException, SubscriptionPayment>? submitResult;
  final List<SubscriptionPaymentStatus?> paymentQueries =
      <SubscriptionPaymentStatus?>[];

  @override
  Future<Either<AppException, List<ServicePackage>>> getPackages() async =>
      right(ServicePackage.listFrom(_packagesJson));

  @override
  Future<Either<AppException, SubscriptionOverview>> getOverview() async {
    if (failOverview) {
      return left(DefaultException(errorMessage: 'Offline', statusCode: 0));
    }
    return right(
      SubscriptionOverview.fromResponse(
        _overviewJson(pendingOnArena: pendingOnArena),
      ),
    );
  }

  @override
  Future<Either<AppException, SubscriptionCheckout>> checkout(
    SubscriptionOrder order,
  ) async {
    lastCheckout = order;
    return right(
      SubscriptionCheckout.fromResponse(
        _checkoutJson(
          order.scope == CheckoutScope.all ? <int>[7, 8, 9] : order.venueIds,
        ),
      ),
    );
  }

  @override
  Future<Either<AppException, SubscriptionPayment>> submitPayment(
    SubscriptionPaymentSubmission submission,
  ) async {
    lastSubmission = submission;
    return submitResult ??
        right(SubscriptionPayment.fromJson(_paymentJson(31, 'pending')));
  }

  @override
  Future<Either<AppException, SubscriptionPaymentPage>> getPayments({
    int page = 1,
    int perPage = 20,
    SubscriptionPaymentStatus? status,
  }) async {
    paymentQueries.add(status);
    return right(
      SubscriptionPaymentPage.fromResponse(<String, dynamic>{
        'data': <String, dynamic>{
          'items': <Map<String, dynamic>>[
            if (status == null || status == SubscriptionPaymentStatus.pending)
              _paymentJson(31, 'pending'),
            if (status == null || status == SubscriptionPaymentStatus.rejected)
              _paymentJson(30, 'rejected', reason: 'Reference not found'),
          ],
          'pagination': <String, dynamic>{
            'current_page': 1,
            'last_page': 1,
            'has_more_pages': false,
          },
        },
      }),
    );
  }

  @override
  Future<Either<AppException, SubscriptionPayment>> getPayment(int id) async =>
      right(SubscriptionPayment.fromJson(_paymentJson(id, 'pending')));
}

Future<void> _pump(WidgetTester tester, Size size, Widget home) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (BuildContext context, Widget? _) => MaterialApp(home: home),
    ),
  );
  await tester.pumpAndSettle();
}

/// Tall enough that every row is built, so nothing needs scrolling.
const Size _tallPhone = Size(390, 3200);

CustomButton _continueButton(WidgetTester tester) => tester
    .widget<CustomButton>(find.byKey(const Key('service-continue-button')));

void main() {
  group('models', () {
    test('packages read price, monthly figure, saving and badge', () {
      final List<ServicePackage> plans = ServicePackage.listFrom(_packagesJson);
      expect(plans, hasLength(2));
      expect(plans[1].finalPrice, 5400);
      expect(plans[1].monthlyFigure, 900);
      expect(plans[1].savePercent, 10);
      expect(plans[1].badge, 'Most popular');
      expect(plans[0].badge, isNull);
    });

    test('overview reads summary, counts and venues', () {
      final SubscriptionOverview o = SubscriptionOverview.fromResponse(
        _overviewJson(pendingOnArena: true),
      );
      expect(o.summary.state, CoverageStatus.trial);
      expect(o.summary.daysLeft, 18);
      expect(o.summary.endsOn, DateTime(2026, 12, 20));
      expect(o.counts.notCovered, 1);
      expect(o.venues.map((VenueCoverage v) => v.status), <CoverageStatus>[
        CoverageStatus.trial,
        CoverageStatus.active,
        CoverageStatus.expired,
      ]);
      expect(o.venues.first.hasPendingPayment, isTrue);
      expect(o.venues.last.endedOn, DateTime(2026, 11, 22));
    });

    test('a null summary venue is fine', () {
      final Map<String, dynamic> json = _overviewJson();
      (json['data']['summary'] as Map<String, dynamic>)['venue'] = null;
      expect(SubscriptionOverview.fromResponse(json).summary.venue, isNull);
    });

    test('checkout without QR codes has none; bonus days are read', () {
      final SubscriptionCheckout c = SubscriptionCheckout.fromResponse(
        _checkoutJson(<int>[7, 9]),
      );
      expect(c.total, 10800);
      expect(c.qrCodes, isEmpty);
      expect(c.items.first.bonusDays, 17);
      expect(c.payToName, 'Hamro Futsal');
    });

    test('order body sends venue_ids only for selected', () {
      expect(
        const SubscriptionOrder(
          packageId: 2,
          scope: CheckoutScope.all,
          venueIds: <int>[1],
        ).toJson(),
        <String, dynamic>{'package_id': 2, 'scope': 'all'},
      );
      expect(
        const SubscriptionOrder(
          packageId: 2,
          scope: CheckoutScope.selected,
          venueIds: <int>[7, 9],
        ).toJson()['venue_ids'],
        <int>[7, 9],
      );
    });

    test('payment form writes venue_ids[] entries and the proof', () {
      final FormData form = buildSubscriptionPaymentForm(
        SubscriptionPaymentSubmission(
          order: const SubscriptionOrder(
            packageId: 2,
            scope: CheckoutScope.selected,
            venueIds: <int>[7, 9],
          ),
          amount: 10800,
          transactionReference: ' TXN1 ',
          proof: UploadAttachment(
            filename: 'r.png',
            bytes: Uint8List.fromList(<int>[1, 2, 3]),
          ),
        ),
      );
      final Map<String, List<String>> fields = <String, List<String>>{};
      for (final MapEntry<String, String> e in form.fields) {
        fields.putIfAbsent(e.key, () => <String>[]).add(e.value);
      }
      expect(fields['venue_ids[]'], <String>['7', '9']);
      expect(fields['amount'], <String>['10800']);
      expect(fields['transaction_reference'], <String>['TXN1']);
      expect(fields.containsKey('note'), isFalse);
      expect(form.files.single.key, 'payment_proof');
    });

    test('subscription_required bodies are recognised', () {
      final SubscriptionRequired? event = SubscriptionRequiredSignal.parse(
        <String, dynamic>{
          'status': false,
          'code': 'subscription_required',
          'message': 'Renew Kick Off.',
          'venue_ids': <int>[9],
        },
      );
      expect(event?.venueIds, <int>[9]);
      expect(
        SubscriptionRequiredSignal.parse(<String, dynamic>{'message': 'x'}),
        isNull,
      );
    });

    test('subscription_payment notifications name their payment', () {
      expect(
        servicePaymentIdFromPayload(<String, dynamic>{'payment_id': 31}),
        31,
      );
      expect(
        servicePaymentIdFromPayload(<String, dynamic>{
          'action_target': '/vendor/subscription/payments/12',
        }),
        12,
      );
      expect(servicePaymentIdFromPayload(<String, dynamic>{}), isNull);
      expect(
        isSupportedNotificationPayload(<String, dynamic>{
          'action_type': 'subscription_payment',
        }),
        isTrue,
      );
    });
  });

  for (final Size size in const <Size>[
    Size(320, 700),
    Size(390, 844),
    Size(820, 1180),
    Size(1440, 1000),
  ]) {
    testWidgets('lays out without errors at ${size.width.toInt()} px', (
      tester,
    ) async {
      await _pump(tester, size, ServicesPage(repository: _FakeRepository()));
      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(const Key('service-upgrade-button')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('service-plan-2')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('service-plan-2')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('shows the server summary, counts and coverage', (tester) async {
    await _pump(
      tester,
      _tallPhone,
      ServicesPage(repository: _FakeRepository()),
    );
    expect(find.text('Free trial'), findsWidgets);
    expect(
      find.descendant(
        of: find.byKey(const Key('service-status-card')),
        matching: find.text(StringConstants.daysLeft(18)),
      ),
      findsOneWidget,
    );
    expect(
      find.textContaining(StringConstants.venuesCoveredCount(2, 3)),
      findsOneWidget,
    );
    expect(
      find.text('Renew Kick Off to keep taking bookings.'),
      findsOneWidget,
    );
    expect(find.text('Kick Off'), findsOneWidget);
    // Venues and checkout wait for a plan.
    expect(find.byKey(const Key('service-continue-button')), findsNothing);
  });

  testWidgets('a failed load offers retry', (tester) async {
    final _FakeRepository repo = _FakeRepository(failOverview: true);
    await _pump(tester, _tallPhone, ServicesPage(repository: repo));
    expect(find.text(StringConstants.couldNotLoadServices), findsOneWidget);
    repo.failOverview = false;
    await tester.tap(find.text(StringConstants.retry));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('service-status-card')), findsOneWidget);
  });

  testWidgets('plans show the API price, monthly figure and saving', (
    tester,
  ) async {
    await _pump(
      tester,
      _tallPhone,
      ServicesPage(repository: _FakeRepository()),
    );
    expect(find.text('Most popular'), findsOneWidget);
    expect(
      find.textContaining(StringConstants.savePercent(10)),
      findsOneWidget,
    );
  });

  testWidgets('checkout sends the picked venues and opens the pay page', (
    tester,
  ) async {
    final _FakeRepository repo = _FakeRepository();
    await _pump(tester, _tallPhone, ServicesPage(repository: repo));
    await tester.tap(find.byKey(const Key('service-plan-2')));
    await tester.pumpAndSettle();
    // Not on a paid plan → picked by default: Goal Arena and Kick Off.
    await tester.tap(find.byKey(const Key('service-continue-button')));
    await tester.pumpAndSettle();
    expect(repo.lastCheckout?.packageId, 2);
    expect(repo.lastCheckout?.scope, CheckoutScope.selected);
    expect(repo.lastCheckout?.venueIds, <int>[7, 9]);
    expect(find.byType(ServicePaymentPage), findsOneWidget);
    // The checkout's own breakdown, carried trial days and QR fallback.
    expect(find.textContaining(StringConstants.bonusDays(17)), findsOneWidget);
    expect(find.text(StringConstants.qrUnavailable), findsOneWidget);
  });

  testWidgets('venues with a payment under review cannot be picked', (
    tester,
  ) async {
    final _FakeRepository repo = _FakeRepository(pendingOnArena: true);
    await _pump(tester, _tallPhone, ServicesPage(repository: repo));
    await tester.tap(find.byKey(const Key('service-plan-2')));
    await tester.pumpAndSettle();
    expect(find.text(StringConstants.paymentUnderReview), findsWidgets);
    await tester.tap(find.byKey(const Key('service-venue-7')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('service-continue-button')));
    await tester.pumpAndSettle();
    expect(repo.lastCheckout?.venueIds, <int>[9]);
  });

  testWidgets('"All at once" is blocked while a venue is under review', (
    tester,
  ) async {
    await _pump(
      tester,
      _tallPhone,
      ServicesPage(repository: _FakeRepository(pendingOnArena: true)),
    );
    await tester.tap(find.byKey(const Key('service-plan-2')));
    await tester.pumpAndSettle();
    await tester.tap(find.text(StringConstants.payAllAtOnce));
    await tester.pumpAndSettle();
    expect(_continueButton(tester).onPressed, isNull);
    expect(find.text(StringConstants.paymentPendingForVenues), findsOneWidget);
  });

  group('pay page', () {
    late _FakeRepository repo;
    const SubscriptionOrder order = SubscriptionOrder(
      packageId: 2,
      scope: CheckoutScope.selected,
      venueIds: <int>[7, 9],
    );

    Widget page({Future<UploadAttachment?> Function()? pick}) =>
        ServicePaymentPage(
          checkout: SubscriptionCheckout.fromResponse(
            _checkoutJson(<int>[7, 9]),
          ),
          order: order,
          repository: repo,
          pickProof:
              pick ??
              () async => UploadAttachment(
                filename: 'receipt.png',
                bytes: Uint8List.fromList(<int>[1, 2, 3]),
              ),
        );

    setUp(() => repo = _FakeRepository());

    testWidgets('asks for the reference and the receipt', (tester) async {
      await _pump(tester, _tallPhone, page());
      await tester.tap(find.byKey(const Key('service-submit-button')));
      await tester.pumpAndSettle();
      expect(
        find.text(StringConstants.enterPaymentTransactionReference),
        findsOneWidget,
      );
      expect(
        find.text(StringConstants.uploadReceiptBeforeSubmitting),
        findsOneWidget,
      );
      expect(repo.lastSubmission, isNull);
    });

    testWidgets('submits the checkout total with the receipt', (tester) async {
      await _pump(tester, _tallPhone, page());
      await tester.enterText(
        find.descendant(
          of: find.byKey(const Key('service-reference-field')),
          matching: find.byType(EditableText),
        ),
        'TXN-77',
      );
      await tester.tap(find.byKey(const Key('service-proof-picker')));
      await tester.pumpAndSettle();
      expect(find.text('receipt.png'), findsOneWidget);
      await tester.tap(find.byKey(const Key('service-submit-button')));
      await tester.pumpAndSettle();
      expect(repo.lastSubmission?.amount, 10800);
      expect(repo.lastSubmission?.transactionReference, 'TXN-77');
      expect(repo.lastSubmission?.order.venueIds, <int>[7, 9]);
    });

    testWidgets('shows the server\'s field errors', (tester) async {
      repo.submitResult = left(
        ValidationException(
          errorMessage: 'Invalid',
          statusCode: 422,
          fieldErrors: const <String, List<String>>{
            'transaction_reference': <String>['This reference was used.'],
          },
        ),
      );
      await _pump(tester, _tallPhone, page());
      await tester.enterText(
        find.descendant(
          of: find.byKey(const Key('service-reference-field')),
          matching: find.byType(EditableText),
        ),
        'TXN-1',
      );
      await tester.tap(find.byKey(const Key('service-proof-picker')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('service-submit-button')));
      await tester.pumpAndSettle();
      expect(find.text('This reference was used.'), findsOneWidget);
      expect(find.byType(ServicePaymentPage), findsOneWidget);
    });

    testWidgets('a bad receipt shows why', (tester) async {
      await _pump(
        tester,
        _tallPhone,
        page(
          pick: () async => throw UploadValidationException(
            UploadValidationCode.fileTooLarge,
            'Too large',
          ),
        ),
      );
      await tester.tap(find.byKey(const Key('service-proof-picker')));
      await tester.pumpAndSettle();
      expect(find.text('Too large'), findsOneWidget);
    });
  });

  testWidgets('history filters by status and shows rejection reasons', (
    tester,
  ) async {
    final _FakeRepository repo = _FakeRepository();
    await _pump(
      tester,
      _tallPhone,
      ServicePaymentHistoryPage(repository: repo),
    );
    expect(find.text('TXN31'), findsOneWidget);
    expect(find.textContaining('Reference not found'), findsOneWidget);
    // Grouped under the month they were paid in.
    expect(
      find.text(AppDateFormat.monthYear(DateTime(2026, 12, 2)).toUpperCase()),
      findsOneWidget,
    );
    // The chips scroll sideways; on a narrow phone "Rejected" starts
    // off-screen.
    final Finder rejected = find.byKey(
      const Key('service-history-filter-rejected'),
    );
    await tester.ensureVisible(rejected);
    await tester.pumpAndSettle();
    await tester.tap(rejected);
    await tester.pumpAndSettle();
    expect(repo.paymentQueries.last, SubscriptionPaymentStatus.rejected);
    expect(find.textContaining('TXN31'), findsNothing);
    expect(find.textContaining('TXN30'), findsOneWidget);
  });
}
