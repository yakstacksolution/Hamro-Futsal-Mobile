// ignore_for_file: invalid_use_of_protected_member, invalid_use_of_visible_for_testing_member
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hamro_futsal/features/opponent_match/data/model/opponent_match_model.dart';
import 'package:hamro_futsal/features/opponent_match/data/model/opponent_request_tab.dart';
import 'package:hamro_futsal/features/opponent_match/data/repositories/opponent_match_repository_impl.dart';
import 'package:hamro_futsal/features/opponent_match/domain/usecase/opponent_match_usecase.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/bloc/accept_request_bloc/accept_request_bloc.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/bloc/opponent_match_bloc/opponent_match_bloc.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/models/opponent_cost_split.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/pages/accept_opponent_request_page.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/pages/opponent_invitations_page.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/pages/opponent_match_screen.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/widgets/opponent_common.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/widgets/opponent_cost_split_card.dart';
import 'package:hamro_futsal/core/helper/share_preferences.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The posting screen loads match types, which reads the stored session.
Future<void> initSettings() async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  await AppSettings().init(
    SharedPreferencesWrapper(await SharedPreferences.getInstance()),
  );
}

OpponentRequestModel request({
  int id = 1,
  bool mine = false,
  String status = 'open',
  Map<String, dynamic>? pricing,
  Map<String, dynamic> extra = const <String, dynamic>{},
}) => OpponentRequestModel.fromJson(<String, dynamic>{
  'id': id,
  'status': status,
  'is_mine': mine,
  'requester': {
    'user_id': 12,
    'name': 'Ram Thapa',
    'team_id': 7,
    'team_name': mine ? 'Velox FC' : 'Royal Futsal Club',
  },
  'match': {
    'date': '2030-03-05',
    'start_time': '18:00',
    'end_time': '19:00',
    'venue_name': 'Green Turf Arena, Kathmandu',
    'format': '5v5',
    'level': 'Intermediate',
  },
  'pricing':
      pricing ??
      {
        'total_fee': 1200,
        'split_mode': 'even',
        'requester_pct': 50,
        'accepter_pct': 50,
        'accepter_share': 600,
      },
  ...extra,
});

Map<String, dynamic> invitation(int id, String team, {String s = 'pending'}) =>
    <String, dynamic>{
      'id': id,
      'team_id': id,
      'team_name': team,
      'status': s,
      'captain_name': 'Bikash',
      'user_id': 20 + id,
      'player_count': 7,
      'accepter_share': 600,
    };

const TeamModel velox = TeamModel(
  id: '5',
  name: 'Velox FC',
  players: <PlayerModel>[
    PlayerModel(name: 'Asha', position: PlayerPosition.goalkeeper),
  ],
);
const TeamModel kings = TeamModel(id: '6', name: 'Kings');

OpponentMatchBloc blocWith(OpponentMatchState state) {
  final OpponentMatchBloc bloc = OpponentMatchBloc(
    OpponentMatchUseCase(OpponentMatchRepositoryImpl()),
  );
  addTearDown(bloc.close);
  bloc.emit(state);
  return bloc;
}

OpponentMatchState stateWith({
  List<TeamModel> teams = const <TeamModel>[velox],
  Map<OpponentRequestTab, List<OpponentRequestModel>> rows = const {},
}) => OpponentMatchState(
  teamsStatus: OpponentMatchStatus.success,
  teams: teams,
  tabRequests: rows,
  tabStatuses: <OpponentRequestTab, OpponentMatchStatus>{
    for (final OpponentRequestTab t in OpponentRequestTab.values)
      t: OpponentMatchStatus.success,
  },
);

Future<void> show(
  WidgetTester tester,
  OpponentMatchBloc bloc,
  Widget page, {
  Size size = const Size(384, 832),
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ScreenUtilInit(
      designSize: const Size(375, 812),
      builder: (BuildContext context, Widget? _) => MultiBlocProvider(
        providers: <BlocProvider<dynamic>>[
          BlocProvider<OpponentMatchBloc>.value(value: bloc),
          BlocProvider<AcceptOpponentRequestBloc>(
            create: (_) => AcceptOpponentRequestBloc(bloc.useCase),
          ),
        ],
        child: MaterialApp(home: page),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  setUpAll(initSettings);

  testWidgets('an open match says when, where, what you pay and how to join', (
    WidgetTester tester,
  ) async {
    final OpponentMatchBloc bloc = blocWith(
      stateWith(
        rows: {
          OpponentRequestTab.needOpponent: [request()],
        },
      ),
    );
    await show(tester, bloc, OpponentMatchScreen(bloc: bloc));

    expect(find.text('Mar 05 · 6:00 PM – 7:00 PM'), findsOneWidget);
    expect(find.text('You pay NPR 600 of NPR 1,200'), findsOneWidget);
    expect(find.text('Teams looking for someone to play.'), findsOneWidget);
    // The whole card opens the match, not just the button.
    await tester.tap(find.text('Royal Futsal Club'));
    await tester.pumpAndSettle();
    expect(find.byType(AcceptOpponentRequestPage), findsOneWidget);
  });

  testWidgets('the last card scrolls clear of the floating button', (
    WidgetTester tester,
  ) async {
    final OpponentMatchBloc bloc = blocWith(
      stateWith(
        rows: {
          OpponentRequestTab.needOpponent: [
            for (int i = 1; i <= 6; i++) request(id: i),
          ],
        },
      ),
    );
    await show(tester, bloc, OpponentMatchScreen(bloc: bloc));
    for (int i = 0; i < 4; i++) {
      await tester.drag(
        find.text('Play this match').hitTestable().first,
        const Offset(0, -600),
      );
      await tester.pumpAndSettle();
    }
    expect(
      tester.getBottomLeft(find.text('Play this match').last).dy,
      lessThan(tester.getTopLeft(find.byType(FloatingActionButton)).dy),
    );
  });

  testWidgets('how it works opens from the top bar', (
    WidgetTester tester,
  ) async {
    final OpponentMatchBloc bloc = blocWith(stateWith());
    await show(tester, bloc, OpponentMatchScreen(bloc: bloc));
    await tester.tap(find.byIcon(Icons.help_outline_rounded));
    await tester.pumpAndSettle();
    expect(find.text('Join a match'), findsOneWidget);
    expect(find.text('Post your own match'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  group('joining', () {
    testWidgets('the player chooses the team', (WidgetTester tester) async {
      await show(
        tester,
        blocWith(stateWith(teams: const <TeamModel>[velox, kings])),
        AcceptOpponentRequestPage(request: request()),
      );
      expect(find.byIcon(Icons.radio_button_checked_rounded), findsNothing);
      expect(find.byIcon(Icons.radio_button_off_rounded), findsNWidgets(2));
    });

    testWidgets('a 70/30 rule tells the winner what they still pay', (
      WidgetTester tester,
    ) async {
      await show(
        tester,
        blocWith(stateWith()),
        AcceptOpponentRequestPage(
          request: request(
            pricing: {'total_fee': 1000, 'split_mode': 'custom_result'},
            extra: {
              'cost': {'split_basis': 'result', 'loser_pay_percent': 70},
            },
          ),
        ),
      );
      expect(find.text('Loser pays NPR 700 of NPR 1,000'), findsOneWidget);
      expect(find.textContaining('If you win: NPR 300'), findsOneWidget);
      expect(find.textContaining('you pay nothing'), findsNothing);
    });
  });

  group('picking an opponent', () {
    testWidgets('every waiting team has its own button', (
      WidgetTester tester,
    ) async {
      final OpponentRequestModel mine = request(
        mine: true,
        status: 'invitation_sent',
        extra: {
          'invitations': [invitation(1, 'Tigers'), invitation(2, 'Panthers')],
        },
      );
      await show(
        tester,
        blocWith(
          stateWith(
            rows: {
              OpponentRequestTab.myRequests: [mine],
            },
          ),
        ),
        const OpponentInvitationsPage(requestId: '1'),
      );
      expect(find.text('Play this team'), findsNWidgets(2));
      await tester.tap(find.text('Play this team').first);
      await tester.pumpAndSettle();
      expect(find.text('Play Tigers?'), findsOneWidget);
    });

    testWidgets('no button is left once a team is picked', (
      WidgetTester tester,
    ) async {
      final OpponentRequestModel mine = request(
        mine: true,
        status: 'invitation_sent',
        extra: {
          'invitations': [
            invitation(1, 'Tigers', s: 'selected'),
            invitation(2, 'Panthers'),
          ],
        },
      );
      await show(
        tester,
        blocWith(
          stateWith(
            rows: {
              OpponentRequestTab.myRequests: [mine],
            },
          ),
        ),
        const OpponentInvitationsPage(requestId: '1'),
      );
      expect(find.text('Play this team'), findsNothing);
    });
  });

  testWidgets('cost is three direct choices', (WidgetTester tester) async {
    SplitMode split = SplitMode.even;
    SplitBasis basis = SplitBasis.teams;
    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) => Scaffold(
            body: SingleChildScrollView(
              child: OpponentCostSplitCard(
                cost: OpponentCostSplit(
                  format: MatchFormat.fiveASide,
                  split: split,
                  basis: basis,
                  myPercent: 40,
                  loserPercent: 70,
                  playerCount: 5,
                  overrideCourtFee: 1000,
                ),
                onSplit: (SplitMode v) => setState(() => split = v),
                onBasisChange: (SplitBasis v) => setState(() => basis = v),
                onPercentChange: (_) {},
                onLoserPctChange: (_) {},
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.byType(OpponentOptionTile), findsNWidgets(3));
    expect(find.byType(Slider), findsNothing);

    await tester.tap(find.text('Loser pays more'));
    await tester.pump();
    expect((split, basis), (SplitMode.custom, SplitBasis.result));
    expect(find.text('NPR 700'), findsOneWidget);

    await tester.tap(find.text('Choose my share'));
    await tester.pump();
    expect((split, basis), (SplitMode.custom, SplitBasis.teams));
    expect(find.text('NPR 400'), findsOneWidget);

    await tester.tap(find.text('Split equally'));
    await tester.pump();
    expect(split, SplitMode.even);
    expect(find.byType(Slider), findsNothing);
  });
}
