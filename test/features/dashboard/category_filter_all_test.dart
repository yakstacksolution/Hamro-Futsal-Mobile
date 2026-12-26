import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hamro_futsal/features/dashboard/presentation/widgets/category_filter_widget.dart';
import 'package:hamro_futsal/features/public/data/model/category_filter_model.dart';
import 'package:hamro_futsal/features/public/domain/repository/public_repository.dart';
import 'package:hamro_futsal/features/public/domain/usecase/get_category_filter_use_case.dart';
import 'package:hamro_futsal/features/public/presentation/bloc/category_filter/category_filter_bloc.dart';

void main() {
  testWidgets('"All" clears the categories and is never sent itself', (
    WidgetTester tester,
  ) async {
    final List<Set<int>> sent = <Set<int>>[];
    final _Bloc bloc = _Bloc();
    addTearDown(bloc.close);

    Future<void> pump(Set<int> selected) => tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BlocProvider<CategoryFilterBloc>.value(
            value: bloc,
            child: CategoryFilterWidget(
              selectedFilterIds: selected,
              onSelectionChanged: sent.add,
            ),
          ),
        ),
      ),
    );

    await pump(<int>{});
    await tester.tap(find.text('All')); // Already selected.
    await tester.tap(find.text('Indoor'));
    await pump(<int>{3});
    await tester.tap(find.text('All'));
    expect(sent, <Set<int>>[
      <int>{3},
      <int>{},
    ]);
  });
}

class _Bloc extends CategoryFilterBloc {
  _Bloc() : super(GetCategoryFilterUseCase(_Repo())) {
    // ignore: invalid_use_of_visible_for_testing_member
    emit(
      const CategoryFilterState(
        status: CategoryFilterStatus.success,
        filters: <CategoryFilterModel>[
          CategoryFilterModel(
            id: '1',
            title: 'All',
            slug: 'all',
            status: 1,
            raw: <String, dynamic>{},
          ),
          CategoryFilterModel(
            id: '3',
            title: 'Indoor',
            slug: 'indoor',
            status: 1,
            raw: <String, dynamic>{},
          ),
        ],
      ),
    );
  }
}

final class _Repo implements PublicRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError(invocation.memberName.toString());
}
