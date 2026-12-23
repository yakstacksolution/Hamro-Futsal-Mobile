import 'dart:convert';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hamro_futsal/core/helper/exception_helper.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';
import 'package:hamro_futsal/features/services/data/model/subscription_models.dart';
import 'package:hamro_futsal/features/services/data/repositories/services_repository.dart';
import 'package:hamro_futsal/features/services/presentation/pages/services_page.dart';

/// The staging responses of `/auth/vendor/subscription` and `/auth/packages`
/// (8 venues on trial, one "Growth" plan) read and shown as they come.
dynamic _fixture(String name) => jsonDecode(
  File('test/features/services/fixtures/$name.json').readAsStringSync(),
);

class _Repo implements ServicesRepository {
  SubscriptionOrder? lastCheckout;

  @override
  Future<Either<AppException, SubscriptionOverview>> getOverview() async =>
      right(
        SubscriptionOverview.fromResponse(_fixture('subscription_overview')),
      );

  @override
  Future<Either<AppException, List<ServicePackage>>> getPackages() async =>
      right(ServicePackage.listFrom(_fixture('packages')));

  @override
  Future<Either<AppException, SubscriptionCheckout>> checkout(
    SubscriptionOrder order,
  ) async {
    lastCheckout = order;
    return left(DefaultException(errorMessage: 'stop', statusCode: 0));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}

void main() {
  test('overview reads the staging response', () {
    final SubscriptionOverview o = SubscriptionOverview.fromResponse(
      _fixture('subscription_overview'),
    );
    expect(o.summary.state, CoverageStatus.trial);
    expect(o.summary.daysLeft, 29);
    expect(o.summary.message, isNull);
    expect(o.summary.venue?.name, 'Dhananjay sport');
    expect(o.summary.endsOn, DateTime(2027, 1, 1));
    expect(o.counts.trial, 8);
    expect(o.counts.notCovered, 0);
    expect(o.venues, hasLength(8));
    // `package` is a bare name here, not an object.
    expect(o.venues.first.current?.packageName, 'Growth');
    expect(o.venues.first.current?.totalDays, 31);
  });

  test('packages read the staging response', () {
    final ServicePackage p = ServicePackage.listFrom(
      _fixture('packages'),
    ).single;
    expect(p.id, 2);
    expect(p.name, 'Growth');
    expect(p.finalPrice, 1099);
    expect(p.durationLabel, '1 month');
    expect(p.badge, 'Most popular');
    expect(p.discountLabel, isNull);
    expect(p.description, 'Balanced package for growing venues.');
    expect(p.hasTrial, isTrue);
    expect(p.trialMonths, 3);
  });

  for (final Size size in const <Size>[Size(390, 3200), Size(1440, 1400)]) {
    testWidgets('renders at ${size.width.toInt()} px and checks out all 8', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
      final _Repo repo = _Repo();
      await tester.pumpWidget(
        ScreenUtilInit(
          designSize: const Size(375, 812),
          minTextAdapt: true,
          splitScreenMode: true,
          builder: (BuildContext context, Widget? _) =>
              MaterialApp(home: ServicesPage(repository: repo)),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        find.descendant(
          of: find.byKey(const Key('service-status-card')),
          matching: find.text(StringConstants.daysLeft(29)),
        ),
        findsOneWidget,
      );
      expect(
        find.textContaining(StringConstants.venuesCoveredCount(8, 8)),
        findsOneWidget,
      );
      // The plan card; coverage rows name it too.
      expect(
        find.descendant(
          of: find.byKey(const Key('service-plan-2')),
          matching: find.text('Growth'),
        ),
        findsOneWidget,
      );
      expect(find.text('1 month'), findsOneWidget);
      expect(find.text('Balanced package for growing venues.'), findsOneWidget);
      // 8 venues: the first 5 show until "Show all".
      expect(find.text(StringConstants.showAllCount(8)), findsOneWidget);
      await tester.ensureVisible(
        find.byKey(const Key('service-coverage-toggle')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('service-coverage-toggle')));
      await tester.pumpAndSettle();
      expect(find.text('Velox futsal'), findsOneWidget);

      await tester.tap(find.byKey(const Key('service-plan-2')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(
        find.byKey(const Key('service-continue-button')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('service-continue-button')));
      await tester.pumpAndSettle();
      // Trial venues are all picked by default.
      expect(repo.lastCheckout?.packageId, 2);
      expect(repo.lastCheckout?.venueIds, <int>[1, 2, 57, 58, 60, 61, 64, 66]);
      expect(tester.takeException(), isNull);
    });
  }
}
