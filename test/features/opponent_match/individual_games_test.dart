import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hamro_futsal/core/helper/exception_helper.dart';
import 'package:hamro_futsal/features/opponent_match/data/model/individual_game_model.dart';
import 'package:hamro_futsal/features/opponent_match/data/model/opponent_match_model.dart';
import 'package:hamro_futsal/features/opponent_match/data/repositories/preview_individual_game_repository.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/bloc/individual_games_cubit/individual_games_cubit.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/bloc/opponent_match_bloc/opponent_match_bloc.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/pages/create_opponent_request_page.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/pages/opponent_match_screen.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/widgets/individual_game_widgets.dart';
import 'package:hamro_futsal/features/public/data/model/public_option_model.dart';
import 'package:hamro_futsal/features/public/domain/repository/public_repository.dart';

import 'opponent_simple_flow_test.dart' as flow;

class MatchTypes implements PublicRepository {
  @override
  Future<Either<AppException, List<PublicOptionModel>>>
  getMatchFormats() async => right(const <PublicOptionModel>[
    PublicOptionModel(
      id: '1',
      name: '5v5',
      slug: '5v5',
      raw: <String, dynamic>{},
    ),
    PublicOptionModel(
      id: '2',
      name: '7v7',
      slug: '7v7',
      raw: <String, dynamic>{},
    ),
  ]);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> openIndividual(
  WidgetTester tester, {
  Size size = const Size(384, 832),
}) async {
  final OpponentMatchBloc bloc = flow.blocWith(flow.stateWith());
  await flow.show(
    tester,
    bloc,
    OpponentMatchScreen(
      bloc: bloc,
      individualGames: PreviewIndividualGameRepository(),
    ),
    size: size,
  );
  await tester.tap(find.text('Individual'));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(flow.initSettings);

  test('the price is shared by everyone, or paid by the host', () {
    IndividualGame game(IndividualCostRule rule) => IndividualGame(
      id: '1',
      startsAt: DateTime(2030),
      slot: '',
      venue: '',
      format: '5v5',
      level: '',
      totalPlayers: 10,
      players: const <IndividualPlayer>[
        IndividualPlayer(name: 'A', isHost: true),
      ],
      friendsWithHost: 2,
      courtFee: 1505,
      costRule: rule,
    );
    expect(game(IndividualCostRule.everyone).pricePerPlayer, 151);
    expect(game(IndividualCostRule.host).pricePerPlayer, 0);
    expect(game(IndividualCostRule.host).spotsLeft, 7);
  });

  test('nobody joins twice, or a full game', () async {
    final IndividualGamesCubit cubit = IndividualGamesCubit(
      PreviewIndividualGameRepository(),
    );
    addTearDown(cubit.close);
    await cubit.load();
    final IndividualGame last = cubit.state.open.firstWhere(
      (IndividualGame game) => game.spotsLeft == 1,
    );
    expect(await cubit.join(last.id), isNull);
    expect(cubit.state.byId(last.id)!.isFull, isTrue);
    expect(cubit.state.mine.single.id, last.id);
    expect(await cubit.join(last.id), isNotNull);
    expect(await cubit.leave(last.id), isNull);
    expect(cubit.state.mine, isEmpty);
  });

  testWidgets('team stays the first thing shown', (WidgetTester tester) async {
    final OpponentMatchBloc bloc = flow.blocWith(flow.stateWith());
    await flow.show(tester, bloc, OpponentMatchScreen(bloc: bloc));
    expect(find.text('Post a match'), findsOneWidget);
    expect(find.byType(IndividualGameCard), findsNothing);
  });

  for (final Size size in const <Size>[
    Size(320, 480),
    Size(384, 832),
    Size(1400, 900),
  ]) {
    testWidgets('until it is ready the tab says coming soon at $size', (
      WidgetTester tester,
    ) async {
      final OpponentMatchBloc bloc = flow.blocWith(flow.stateWith());
      await flow.show(
        tester,
        bloc,
        OpponentMatchScreen(bloc: bloc),
        size: size,
      );
      await tester.tap(find.text('Individual'));
      await tester.pumpAndSettle();
      expect(find.text('Coming soon'), findsOneWidget);
      expect(find.byType(IndividualGameCard), findsNothing);
      expect(find.text('Host a game'), findsNothing);
      expect(find.text('Post a match'), findsNothing);
      expect(find.byTooltip('How it works'), findsNothing);
      expect(tester.takeException(), isNull);

      await tester.ensureVisible(find.text('Play with a team'));
      await tester.tap(find.text('Play with a team'));
      await tester.pumpAndSettle();
      expect(find.text('Coming soon'), findsNothing);
      expect(find.text('Post a match'), findsOneWidget);
    });
  }

  for (final Size size in const <Size>[
    Size(320, 640),
    Size(384, 832),
    Size(800, 1100),
    Size(1400, 900),
  ]) {
    testWidgets('the games fit at $size', (WidgetTester tester) async {
      await openIndividual(tester, size: size);
      expect(find.byType(IndividualGameCard), findsWidgets);
      expect(find.textContaining('Preview with sample games'), findsOneWidget);
      expect(find.text('Host a game'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a position shows only the games that need it', (
    WidgetTester tester,
  ) async {
    await openIndividual(tester);
    await tester.tap(find.text('Goalkeeper'));
    await tester.pumpAndSettle();
    // The third sample wants a forward only.
    expect(find.textContaining('Looking for: Forward'), findsNothing);
    expect(
      find.textContaining('Looking for: Goalkeeper, Defender'),
      findsOneWidget,
    );
  });

  testWidgets('joining takes a place and opens the way to the chat', (
    WidgetTester tester,
  ) async {
    await openIndividual(tester);
    expect(find.text('7 of 10 joined'), findsOneWidget);
    await tester.tap(find.text('Join game').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Goalkeeper').last);
    await tester.pump();
    await tester.tap(find.text('Join game').last);
    await tester.pumpAndSettle();

    expect(find.text('Game details'), findsOneWidget);
    expect(find.text('8 of 10 joined'), findsOneWidget);
    expect(find.text('Open group chat'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Leave game'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('You'), findsOneWidget);
    await tester.tap(find.text('Leave game'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Leave game').last);
    await tester.pumpAndSettle();
    expect(find.text('Join game'), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));
  });

  testWidgets('hosting asks for players and a court, not a team', (
    WidgetTester tester,
  ) async {
    final OpponentMatchBloc bloc = flow.blocWith(flow.stateWith());
    final IndividualGamesCubit games = IndividualGamesCubit(
      PreviewIndividualGameRepository(),
    );
    addTearDown(games.close);
    await games.load();
    await flow.show(
      tester,
      bloc,
      Builder(
        builder: (BuildContext context) => Scaffold(
          body: TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<bool>(
                builder: (_) => BlocProvider<OpponentMatchBloc>.value(
                  value: bloc,
                  child: CreateOpponentRequestPage.individual(
                    games: games,
                    optionsRepository: MatchTypes(),
                  ),
                ),
              ),
            ),
            child: const Text('go'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();

    expect(find.text('Velox FC'), findsNothing);
    expect(
      find.text('10 play in total. You already have 1, counting you.'),
      findsOneWidget,
    );
    await tester.tap(find.text('7v7'));
    await tester.pump();
    for (int i = 0; i < 9; i++) {
      await tester.tap(find.byKey(const ValueKey<String>('fewer-players')));
      await tester.pump();
    }
    expect(
      find.text('14 play in total. You already have 10, counting you.'),
      findsOneWidget,
    );
    await tester.ensureVisible(find.text('Goalkeeper'));
    await tester.tap(find.text('Goalkeeper'));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('I booked somewhere else'));
    await tester.pumpAndSettle();
    final Finder fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Green Turf');
    await tester.enterText(fields.at(1), 'Baneshwor');
    await tester.enterText(fields.at(2), '2100');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Who pays for the court?'), findsOneWidget);
    expect(find.textContaining('NPR 150'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Post game'));
    await tester.pumpAndSettle();

    final IndividualGame posted = games.state.mine.single;
    expect(posted.isMine, isTrue);
    expect(posted.format, '7v7');
    expect(posted.spotsLeft, 4);
    expect(posted.venue, 'Green Turf, Baneshwor');
    expect(posted.pricePerPlayer, 150);
    expect(posted.wantedPositions, <PlayerPosition>[PlayerPosition.goalkeeper]);
    // No team request was started on the server for it.
    expect(bloc.state.draftRequestId, isEmpty);
    expect(tester.takeException(), isNull);
  });
}
