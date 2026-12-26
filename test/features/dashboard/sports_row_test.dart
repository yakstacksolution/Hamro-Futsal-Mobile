import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hamro_futsal/core/helper/exception_helper.dart';
import 'package:hamro_futsal/features/dashboard/presentation/widgets/sports_row.dart';
import 'package:hamro_futsal/features/public/data/model/public_option_model.dart';
import 'package:hamro_futsal/features/public/domain/repository/public_repository.dart';
import 'package:hamro_futsal/features/public/domain/usecase/get_court_options_use_case.dart';
import 'package:hamro_futsal/features/public/presentation/bloc/venue_types/venue_types_cubit.dart';

void main() {
  late _Repo repo;
  late VenueTypesCubit cubit;

  setUp(() {
    repo = _Repo();
    cubit = VenueTypesCubit(GetCourtOptionsUseCase(repo));
  });
  tearDown(() => cubit.close());

  Future<void> pump(
    WidgetTester tester, {
    int? selectedId,
    ValueChanged<int?>? onChanged,
    double textScale = 1,
  }) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(tester.view.reset);
    return tester.pumpWidget(
      MaterialApp(
        builder: (_, Widget? child) => MediaQuery.withClampedTextScaling(
          minScaleFactor: textScale,
          maxScaleFactor: textScale,
          child: child!,
        ),
        home: Scaffold(
          body: BlocProvider<VenueTypesCubit>.value(
            value: cubit,
            child: Column(
              children: <Widget>[
                SportsRow(
                  selectedId: selectedId,
                  onChanged: onChanged ?? (_) {},
                  horizontalPadding: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('tapping selects a sport, tapping it again clears it', (
    WidgetTester tester,
  ) async {
    final List<int?> picked = <int?>[];
    await cubit.load();
    await pump(tester, selectedId: 1, onChanged: picked.add);
    await tester.tap(find.text('Cricksal'));
    await tester.tap(find.text('Futsal'));
    expect(picked, <int?>[2, null]);
  });

  testWidgets('the first sport starts on the page margin', (
    WidgetTester tester,
  ) async {
    await cubit.load();
    await pump(tester);
    expect(tester.getRect(find.byType(AnimatedContainer).first).left, 27);
  });

  testWidgets('sports that fit end on the right page margin', (
    WidgetTester tester,
  ) async {
    repo.names = <String>['Futsal', 'Cricksal', 'Tennis', 'Golf'];
    await cubit.load();
    await pump(tester);
    expect(tester.getRect(find.byType(AnimatedContainer).last).right, 293);
  });

  testWidgets('sports that do not fit leave one half in view', (
    WidgetTester tester,
  ) async {
    await cubit.load();
    await pump(tester);
    expect(
      tester.getRect(find.byType(AnimatedContainer).at(3)).center.dx,
      closeTo(320, 0.01),
    );
  });

  testWidgets('every name is drawn at the same size', (
    WidgetTester tester,
  ) async {
    repo.names = <String>['Badminton', 'Futsal', 'Table Tennis'];
    await cubit.load();
    await pump(tester, textScale: 1.1);
    expect(
      find.ancestor(
        of: find.text('Badminton'),
        matching: find.byType(FittedBox),
      ),
      findsNothing,
    );
    expect(
      tester.getTopLeft(find.text('Badminton')).dy,
      tester.getTopLeft(find.text('Futsal')).dy,
    );
  });

  testWidgets('fits a small screen at the largest text size', (
    WidgetTester tester,
  ) async {
    await cubit.load();
    await pump(tester, textScale: 2);
    expect(tester.takeException(), isNull);
  });

  testWidgets('takes no space when the types fail or are empty', (
    WidgetTester tester,
  ) async {
    repo.fails = true;
    await cubit.load();
    await pump(tester);
    expect(tester.getSize(find.byType(SportsRow)).height, 0);

    repo
      ..fails = false
      ..names = <String>[];
    await cubit.load();
    await tester.pump();
    expect(tester.getSize(find.byType(SportsRow)).height, 0);
  });

  test('a failed refresh keeps the loaded types', () async {
    await cubit.load();
    final VenueTypesState loaded = cubit.state;
    repo.fails = true;
    await cubit.load();
    expect(cubit.state, loaded);
  });

  test('overlapping loads fetch once', () async {
    await Future.wait(<Future<void>>[cubit.load(), cubit.load()]);
    expect(repo.calls, 1);
  });
}

final class _Repo implements PublicRepository {
  bool fails = false;
  int calls = 0;
  List<String> names = <String>[
    'Futsal', 'Cricksal', 'Basketball', 'Badminton', 'Swimming', //
  ];

  @override
  Future<Either<AppException, List<PublicOptionModel>>> getVenueTypes() async {
    calls++;
    if (fails) {
      return left(DefaultException(errorMessage: 'offline', statusCode: 0));
    }
    return right(<PublicOptionModel>[
      for (final (int i, String name) in names.indexed)
        PublicOptionModel.fromJson(<String, dynamic>{
          'id': i + 1,
          'name': name,
          'slug': name.toLowerCase(),
          'icon': null,
        }),
    ]);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}
