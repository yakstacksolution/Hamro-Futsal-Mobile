import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hamro_futsal/core/helper/exception_helper.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';
import 'package:hamro_futsal/features/public/data/model/public_option_model.dart';
import 'package:hamro_futsal/features/public/domain/repository/public_repository.dart';
import 'package:hamro_futsal/features/public/domain/usecase/get_court_options_use_case.dart';
import 'package:hamro_futsal/features/public/presentation/models/venue_filter.dart';
import 'package:hamro_futsal/features/public/presentation/pages/venue_filter_page.dart';
import 'package:hamro_futsal/features/public/presentation/widgets/venue_type_icon.dart';

void main() {
  test('the venue type is sent, counted and clearable', () {
    const VenueFilter filter = VenueFilter(venueTypeId: 2);
    expect(filter.toVenueListPayload()['venue_type_id'], 2);
    expect(filter.activeCount, 1);
    expect(filter.isEmpty, isFalse);
    expect(filter, isNot(VenueFilter.empty));
    expect(filter.copyWith(search: 'a').venueTypeId, 2);
    expect(filter.copyWith(clearVenueTypeId: true), VenueFilter.empty);
    expect(
      VenueFilter.empty.toVenueListPayload().containsKey('venue_type_id'),
      isFalse,
    );
  });

  test('icons fall back by sport', () {
    IconData icon(String slug) => VenueTypeIcon.fallbackFor(
      PublicOptionModel.fromJson(<String, dynamic>{
        'id': 1,
        'name': slug,
        'slug': slug,
        'icon': null,
      }),
    );
    expect(icon('futsal'), Icons.sports_soccer_rounded);
    expect(icon('cricksal'), Icons.sports_cricket_rounded);
    expect(icon('table-tennis'), isNot(icon('tennis')));
    expect(icon('something-new'), Icons.stadium_rounded);
  });

  Future<VenueFilter? Function()> open(
    WidgetTester tester, {
    required _Repo repo,
    VenueFilter initial = VenueFilter.empty,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(411, 2400);
    addTearDown(tester.view.reset);
    VenueFilter? result;
    await tester.pumpWidget(
      ScreenUtilInit(
        designSize: const Size(375, 812),
        builder: (_, _) => MaterialApp(
          home: Builder(
            builder: (BuildContext context) => TextButton(
              onPressed: () async =>
                  result = await Navigator.of(context).push<VenueFilter>(
                    MaterialPageRoute<VenueFilter>(
                      builder: (_) => VenueFilterPage(
                        initialFilter: initial,
                        useCase: GetCourtOptionsUseCase(repo),
                      ),
                    ),
                  ),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    return () => result;
  }

  // The button reads differently when no filter is selected.
  Future<void> apply(WidgetTester tester, {bool noFilters = false}) async {
    await tester.tap(
      find.text(
        noFilters ? StringConstants.showCourts : StringConstants.applyFilters,
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('picking a type returns it', (WidgetTester tester) async {
    final VenueFilter? Function() result = await open(tester, repo: _Repo());
    await tester.tap(find.text('Cricket'));
    await tester.pumpAndSettle();
    await apply(tester);
    expect(result()?.venueTypeId, 2);
  });

  testWidgets('tapping the selected type clears it', (
    WidgetTester tester,
  ) async {
    final VenueFilter? Function() result = await open(
      tester,
      repo: _Repo(),
      initial: const VenueFilter(venueTypeId: 2),
    );
    await tester.tap(find.text('Cricket'));
    await tester.pumpAndSettle();
    await apply(tester, noFilters: true);
    expect(result(), VenueFilter.empty);
  });

  testWidgets('a failed load leaves the other filters and can be retried', (
    WidgetTester tester,
  ) async {
    await open(tester, repo: _Repo(failures: 1));
    expect(find.text(StringConstants.couldNotLoadVenueTypes), findsOneWidget);
    expect(find.text('5v5'), findsOneWidget);
    await tester.tap(find.text(StringConstants.retry));
    await tester.pumpAndSettle();
    expect(find.text('Cricket'), findsOneWidget);
  });
}

PublicOptionModel _option(int id, String name) =>
    PublicOptionModel.fromJson(<String, dynamic>{'id': id, 'name': name});

final class _Repo implements PublicRepository {
  _Repo({this.failures = 0});

  int failures;

  @override
  Future<Either<AppException, List<PublicOptionModel>>> getVenueTypes() async {
    if (failures-- > 0) {
      return left(DefaultException(errorMessage: 'offline', statusCode: 0));
    }
    return right(<PublicOptionModel>[
      _option(1, 'Futsal'),
      _option(2, 'Cricket'),
    ]);
  }

  @override
  Future<Either<AppException, List<PublicOptionModel>>>
  getMatchFormats() async => right(<PublicOptionModel>[_option(1, '5v5')]);

  @override
  Future<Either<AppException, List<PublicOptionModel>>> getCourtTypes() async =>
      right(<PublicOptionModel>[_option(1, 'Indoor')]);

  @override
  Future<Either<AppException, List<PublicOptionModel>>> getAmenities() async =>
      right(const <PublicOptionModel>[]);

  @override
  Future<Either<AppException, List<PublicOptionModel>>> getFacilities() async =>
      right(const <PublicOptionModel>[]);

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}
