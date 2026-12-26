import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hamro_futsal/core/theme/app_colors.dart';
import 'package:hamro_futsal/core/utils/app_utils.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';
import 'package:hamro_futsal/core/widgets/custom_app_bar.dart';
import 'package:hamro_futsal/core/widgets/custom_delete_dialog.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/bookings_phone_style.dart';
import 'package:hamro_futsal/features/message/presentation/pages/chat_launcher.dart';
import 'package:hamro_futsal/features/opponent_match/data/model/individual_game_model.dart';
import 'package:hamro_futsal/features/opponent_match/data/model/opponent_match_model.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/bloc/individual_games_cubit/individual_games_cubit.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/utils/opponent_ui_utils.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/widgets/individual_game_widgets.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/widgets/join_individual_game_sheet.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/widgets/opponent_common.dart';

/// Opens the game's group chat, once the server has made one.
void openIndividualGameChat(BuildContext context, IndividualGame game) {
  if (game.conversationId > 0) {
    ChatLauncher.openConversation(context, conversationId: game.conversationId);
    return;
  }
  AppUtils().showSnackBar(
    context,
    MsgType.info,
    StringConstants.soloChatNotReady,
  );
}

class IndividualGameDetailsPage extends StatelessWidget {
  const IndividualGameDetailsPage({super.key, required this.gameId});

  final String gameId;

  Future<void> _leave(BuildContext context, IndividualGame game) async {
    final IndividualGamesCubit cubit = context.read<IndividualGamesCubit>();
    final NavigatorState navigator = Navigator.of(context);
    final bool confirmed = await showDeleteDialog(
      context: context,
      title: game.isMine
          ? StringConstants.soloCancelGame
          : StringConstants.soloLeaveGame,
      message: game.isMine
          ? StringConstants.soloCancelGameMessage
          : StringConstants.soloLeaveGameMessage,
      confirmText: game.isMine
          ? StringConstants.soloCancelGame
          : StringConstants.soloLeaveGame,
      icon: Icons.logout_rounded,
    );
    if (!confirmed) return;
    final String? error = game.isMine
        ? await cubit.cancel(game.id)
        : await cubit.leave(game.id);
    if (!context.mounted) return;
    if (error != null) {
      AppUtils().showSnackBar(context, MsgType.error, error);
    } else if (game.isMine) {
      navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<IndividualGamesCubit, IndividualGamesState>(
        builder: (BuildContext context, IndividualGamesState state) {
          final IndividualGame? game = state.byId(gameId);
          return Scaffold(
            backgroundColor: BookingsColors.page,
            appBar: CustomAppBar(
              title: StringConstants.soloGameDetails,
              backgroundColor: BookingsColors.page,
            ),
            bottomNavigationBar: game == null
                ? null
                : OpponentBottomBar(
                    child: OpponentButton(
                      label: game.hasJoined
                          ? StringConstants.soloOpenGroupChat
                          : game.isFull
                          ? StringConstants.soloFull
                          : StringConstants.soloJoinGame,
                      height: 48,
                      busy: state.busyId == game.id,
                      onTap: game.hasJoined
                          ? () => openIndividualGameChat(context, game)
                          : game.isFull
                          ? null
                          : () => JoinIndividualGameSheet.show(
                              context,
                              game: game,
                              cubit: context.read<IndividualGamesCubit>(),
                            ),
                    ),
                  ),
            body: SafeArea(
              top: false,
              child: game == null
                  ? Center(
                      child: Text(
                        StringConstants.soloGameNotAvailable,
                        style: bookingsText(
                          context,
                          size: 15,
                          color: BookingsColors.muted,
                        ),
                      ),
                    )
                  : Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 760),
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                          children: _content(context, game),
                        ),
                      ),
                    ),
            ),
          );
        },
      );

  List<Widget> _content(BuildContext context, IndividualGame game) => <Widget>[
    OpponentCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            IndividualGameText.when(game),
            style: bookingsText(
              context,
              size: 19,
              color: BookingsColors.ink,
              weight: FontWeight.w600,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            game.venue,
            style: bookingsText(context, size: 15, color: BookingsColors.muted),
          ),
          const SizedBox(height: 18),
          PlacesSummary(game: game),
        ],
      ),
    ),
    const SizedBox(height: 24),
    OpponentSectionLabel(StringConstants.soloTheGame),
    OpponentCard(
      child: Column(
        children: <Widget>[
          _Fact(StringConstants.soloHostedBy, game.hostName),
          _Fact(StringConstants.match, IndividualGameText.kind(game)),
          _Fact(
            StringConstants.soloPositionsNeeded,
            IndividualGameText.wanted(game),
          ),
          _Fact(StringConstants.totalCourtFee, OpponentFmt.npr(game.courtFee)),
          _Fact(
            StringConstants.soloYouPayAtVenue,
            game.costRule == IndividualCostRule.host
                ? StringConstants.soloHostPays
                : IndividualGameText.price(game),
            last: true,
          ),
        ],
      ),
    ),
    if (game.note.isNotEmpty) ...<Widget>[
      const SizedBox(height: 24),
      OpponentSectionLabel(StringConstants.soloFromTheHost),
      OpponentCard(
        child: Text(
          game.note,
          style: bookingsText(context, size: 15, color: BookingsColors.ink),
        ),
      ),
    ],
    const SizedBox(height: 24),
    OpponentSectionLabel(StringConstants.soloPlayers),
    OpponentCard(
      padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 6),
      child: Column(
        children: <Widget>[
          for (final (int i, IndividualPlayer player) in game.players.indexed)
            _PlayerRow(
              name: player.name,
              tag: player.isHost ? StringConstants.soloHost : '',
              position:
                  player.position?.label ?? StringConstants.soloAnyPosition,
              first: i == 0,
            ),
          if (game.friendsWithHost > 0)
            _PlayerRow(
              name: StringConstants.soloFriendsOfHost(game.friendsWithHost),
            ),
          if (!game.isFull)
            _PlayerRow(name: IndividualGameText.spots(game), open: true),
        ],
      ),
    ),
    const SizedBox(height: 24),
    OpponentSectionLabel(StringConstants.soloGroupChat),
    OpponentCard(
      child: Text(
        game.hasJoined
            ? StringConstants.soloChatJoined
            : StringConstants.soloChatLocked,
        style: bookingsText(context, size: 14, color: BookingsColors.muted),
      ),
    ),
    if (game.hasJoined) ...<Widget>[
      const SizedBox(height: 16),
      Center(
        child: TextButton(
          onPressed: () => _leave(context, game),
          child: Text(
            game.isMine
                ? StringConstants.soloCancelGame
                : StringConstants.soloLeaveGame,
            style: bookingsText(
              context,
              size: 14,
              color: LightColor.redColor,
              weight: FontWeight.w600,
            ),
          ),
        ),
      ),
    ],
  ];
}

class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value, {this.last = false});

  final String label;
  final String value;
  final bool last;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: last ? 0 : 12),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: bookingsText(context, size: 14, color: BookingsColors.muted),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 3,
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: bookingsText(
              context,
              size: 14,
              color: BookingsColors.ink,
              weight: FontWeight.w500,
            ),
          ),
        ),
      ],
    ),
  );
}

class _PlayerRow extends StatelessWidget {
  const _PlayerRow({
    required this.name,
    this.tag = '',
    this.position = '',
    this.first = false,
    this.open = false,
  });

  final String name;
  final String tag;
  final String position;
  final bool first;

  /// The places nobody has taken yet.
  final bool open;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(vertical: 11),
    decoration: BoxDecoration(
      border: first
          ? null
          : Border(top: BorderSide(color: BookingsColors.divider)),
    ),
    child: Row(
      children: <Widget>[
        Expanded(
          child: Text.rich(
            TextSpan(
              text: name,
              children: <InlineSpan>[
                if (tag.isNotEmpty)
                  TextSpan(
                    text: '  $tag',
                    style: TextStyle(
                      color: BookingsColors.green,
                      fontWeight: FontWeight.w500,
                      fontSize: 13,
                    ),
                  ),
              ],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: bookingsText(
              context,
              size: 15,
              color: open ? BookingsColors.green : BookingsColors.ink,
              weight: open ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
        if (position.isNotEmpty)
          Text(
            position,
            style: bookingsText(context, size: 14, color: BookingsColors.muted),
          ),
      ],
    ),
  );
}
