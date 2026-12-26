import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hamro_futsal/core/theme/app_colors.dart';
import 'package:hamro_futsal/core/utils/app_utils.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/bookings_phone_style.dart';
import 'package:hamro_futsal/features/dashboard/presentation/widgets/home_header_style.dart';
import 'package:hamro_futsal/features/opponent_match/data/model/individual_game_model.dart';
import 'package:hamro_futsal/features/opponent_match/data/model/opponent_match_model.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/bloc/individual_games_cubit/individual_games_cubit.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/pages/individual_game_details_page.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/widgets/individual_game_widgets.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/widgets/join_individual_game_sheet.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/widgets/opponent_common.dart';

/// Games to join alone, and the ones I am in.
class IndividualGamesView extends StatefulWidget {
  const IndividualGamesView({
    super.key,
    required this.showMine,
    required this.onSection,
  });

  final bool showMine;
  final ValueChanged<bool> onSection;

  @override
  State<IndividualGamesView> createState() => _IndividualGamesViewState();
}

class _IndividualGamesViewState extends State<IndividualGamesView> {
  /// Null shows every game; a position, the games that need it.
  PlayerPosition? _position;

  void _open(IndividualGame game) {
    final IndividualGamesCubit cubit = context.read<IndividualGamesCubit>();
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider<IndividualGamesCubit>.value(
          value: cubit,
          child: HomeHeaderTheme(
            child: IndividualGameDetailsPage(gameId: game.id),
          ),
        ),
      ),
    );
  }

  Future<void> _join(IndividualGame game) async {
    final bool joined = await JoinIndividualGameSheet.show(
      context,
      game: game,
      cubit: context.read<IndividualGamesCubit>(),
    );
    if (!joined || !mounted) return;
    AppUtils().showSnackBar(
      context,
      MsgType.success,
      StringConstants.soloYouAreIn,
    );
    widget.onSection(true);
    _open(game);
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<IndividualGamesCubit, IndividualGamesState>(
        builder: (BuildContext context, IndividualGamesState state) {
          final IndividualGamesCubit cubit = context
              .read<IndividualGamesCubit>();
          final List<IndividualGame> games = widget.showMine
              ? state.mine
              : <IndividualGame>[
                  for (final IndividualGame game in state.open)
                    if (_position == null ||
                        game.wantedPositions.isEmpty ||
                        game.wantedPositions.contains(_position))
                      game,
                ];
          return Column(
            children: <Widget>[
              OpponentSectionTabs(
                labels: <String>[
                  StringConstants.soloOpenGames,
                  StringConstants.soloMyGames,
                ],
                counts: <int>[0, state.mine.length],
                selectedIndex: widget.showMine ? 1 : 0,
                onSelected: (int i) => widget.onSection(i == 1),
              ),
              Expanded(
                child: RefreshIndicator(
                  color: LightColor.secondaryColor,
                  onRefresh: cubit.load,
                  child: LayoutBuilder(
                    builder: (BuildContext context, BoxConstraints size) {
                      final int columns = OpponentLayout.gridColumns(
                        context,
                        size.maxWidth - 40,
                        minCardWidth: OpponentLayout.requestCardMinWidth,
                      );
                      Widget card(IndividualGame game) => IndividualGameCard(
                        key: ValueKey<String>(game.id),
                        game: game,
                        onOpen: () => _open(game),
                        onAction: () => game.hasJoined
                            ? openIndividualGameChat(context, game)
                            : _join(game),
                      );
                      return ListView(
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        // Room at the end for the floating button.
                        padding: const EdgeInsets.only(top: 14, bottom: 96),
                        children: <Widget>[
                          if (cubit.isPreview)
                            _Padded(
                              child: Text(
                                StringConstants.soloPreviewNote,
                                style: bookingsText(
                                  context,
                                  size: 13,
                                  color: BookingsColors.muted,
                                ),
                              ),
                            ),
                          if (!widget.showMine) _filters(),
                          if (games.isEmpty)
                            _Padded(child: _nothing(state, cubit))
                          else
                            for (int i = 0; i < games.length; i += columns)
                              _Padded(
                                child: columns == 1
                                    ? card(games[i])
                                    : OpponentGridRow(
                                        columns: columns,
                                        equalHeight: true,
                                        children: <Widget>[
                                          for (
                                            int j = i;
                                            j < games.length && j < i + columns;
                                            j++
                                          )
                                            card(games[j]),
                                        ],
                                      ),
                              ),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      );

  Widget _filters() => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
    child: Row(
      children: <Widget>[
        for (final PlayerPosition? position in <PlayerPosition?>[
          null,
          ...PlayerPosition.values,
        ])
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: OpponentPillChip(
              label: position?.label ?? StringConstants.all,
              active: position == _position,
              compact: true,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              onTap: () => setState(() => _position = position),
            ),
          ),
      ],
    ),
  );

  Widget _nothing(IndividualGamesState state, IndividualGamesCubit cubit) {
    if (state.isLoading) {
      return const Padding(
        padding: EdgeInsets.only(top: 60),
        child: Center(
          child: CircularProgressIndicator(color: LightColor.secondaryColor),
        ),
      );
    }
    final String? error = state.loadError;
    final bool canGoBack = error != null || widget.showMine;
    return Padding(
      padding: const EdgeInsets.only(top: 60),
      child: Column(
        children: <Widget>[
          Text(
            error != null
                ? StringConstants.soloCouldNotLoad
                : widget.showMine
                ? StringConstants.soloNoGamesOfMine
                : StringConstants.soloNoOpenGames,
            textAlign: TextAlign.center,
            style: bookingsText(
              context,
              size: 17,
              color: BookingsColors.ink,
              weight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            error ??
                (widget.showMine
                    ? StringConstants.soloNoGamesOfMineMessage
                    : StringConstants.soloNoOpenGamesMessage),
            textAlign: TextAlign.center,
            style: bookingsText(context, size: 14, color: BookingsColors.muted),
          ),
          if (canGoBack) ...<Widget>[
            const SizedBox(height: 18),
            SizedBox(
              width: 220,
              child: OpponentButton(
                label: error != null
                    ? StringConstants.retry
                    : StringConstants.soloSeeOpenGames,
                outlined: true,
                onTap: error != null
                    ? cubit.load
                    : () => widget.onSection(false),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Padded extends StatelessWidget {
  const _Padded({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Padding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 12), child: child);
}
