import 'dart:async';

import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hamro_futsal/core/helper/exception_helper.dart';
import 'package:hamro_futsal/features/opponent_match/data/model/opponent_match_model.dart';
import 'package:hamro_futsal/features/opponent_match/domain/repository/opponent_match_repository.dart';
import 'package:hamro_futsal/features/opponent_match/domain/usecase/opponent_match_usecase.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/bloc/opponent_match_bloc/opponent_match_bloc.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/pages/create_opponent_request_page.dart';

import 'opponent_simple_flow_test.dart' as flow;

class _Repo implements OpponentMatchRepository {
  final Completer<Either<AppException, List<TeamModel>>> reply =
      Completer<Either<AppException, List<TeamModel>>>();
  final List<String> created = <String>[];

  @override
  Future<Either<AppException, List<TeamModel>>> createTeam(String name) {
    created.add(name);
    return reply.future;
  }

  /// Nothing else is called while a team is being created.
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// The team row whose radio is on.
Finder _selected(String team) => find.ancestor(
  of: find.byIcon(Icons.radio_button_checked_rounded),
  matching: find.ancestor(of: find.text(team), matching: find.byType(Row)),
);

void main() {
  setUpAll(flow.initSettings);

  Future<_Repo> createTeam(WidgetTester tester, String name) async {
    final _Repo repo = _Repo();
    final OpponentMatchBloc bloc = OpponentMatchBloc(
      OpponentMatchUseCase(repo),
    );
    addTearDown(bloc.close);
    // ignore: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
    bloc.emit(flow.stateWith(teams: const <TeamModel>[flow.velox, flow.kings]));
    await flow.show(tester, bloc, const CreateOpponentRequestPage());
    await tester.tap(find.text('Kings'));
    await tester.pump();
    expect(_selected('Kings'), findsOneWidget);

    await tester.tap(find.text('Create new team'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.enterText(find.byType(TextField).last, name);
    await tester.pump();
    await tester.tap(find.text('Create Team').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(repo.created, <String>[name]);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    return repo;
  }

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('a team created beside existing ones is selected', (
    WidgetTester tester,
  ) async {
    // Same name as an existing team: the new one still has to win.
    final _Repo repo = await createTeam(tester, 'Velox FC');
    repo.reply.complete(
      right(const <TeamModel>[
        flow.velox,
        flow.kings,
        TeamModel(id: '9', name: 'Velox FC'),
      ]),
    );
    await settle(tester);

    expect(find.text('Velox FC'), findsNWidgets(2));
    expect(_selected('Kings'), findsNothing);
    expect(
      find.descendant(
        of: find
            .ancestor(
              of: find.text('Velox FC').last,
              matching: find.byType(AnimatedContainer),
            )
            .first,
        matching: find.byIcon(Icons.radio_button_checked_rounded),
      ),
      findsOneWidget,
    );
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('a failed create keeps the team already chosen', (
    WidgetTester tester,
  ) async {
    final _Repo repo = await createTeam(tester, 'Tigers');
    repo.reply.complete(
      left(ServerException(errorMessage: 'Name taken', statusCode: 422)),
    );
    await settle(tester);

    expect(find.text('Name taken'), findsOneWidget);
    expect(_selected('Kings'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    await tester.pump(const Duration(seconds: 6));
  });
}
