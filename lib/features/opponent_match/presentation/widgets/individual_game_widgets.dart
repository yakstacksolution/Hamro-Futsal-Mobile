import 'package:flutter/material.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/bookings_phone_style.dart';
import 'package:hamro_futsal/features/opponent_match/data/model/individual_game_model.dart';
import 'package:hamro_futsal/features/opponent_match/data/model/opponent_match_model.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/utils/opponent_ui_utils.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/widgets/opponent_common.dart';

abstract final class IndividualGameText {
  static String when(IndividualGame game) =>
      '${OpponentFmt.friendlyDate(game.startsAt)} · ${game.slot}';

  static String kind(IndividualGame game) => <String>[
    game.format,
    game.level,
  ].where((String part) => part.isNotEmpty).join(' · ');

  static String price(IndividualGame game) => game.pricePerPlayer == 0
      ? StringConstants.soloFreeToJoin
      : StringConstants.amountPerPlayer(OpponentFmt.npr(game.pricePerPlayer));

  static String spots(IndividualGame game) => game.isFull
      ? StringConstants.soloFull
      : StringConstants.soloSpotsLeft(game.spotsLeft);

  static String wanted(IndividualGame game) => game.wantedPositions.isEmpty
      ? StringConstants.soloAnyPosition
      : game.wantedPositions
            .map((PlayerPosition position) => position.label)
            .join(', ');
}

/// One mark per place on the court: filled when taken.
class PlacesBar extends StatelessWidget {
  const PlacesBar({super.key, required this.taken, required this.total});

  final int taken;
  final int total;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Row(
      children: <Widget>[
        for (int i = 0; i < total; i++) ...<Widget>[
          if (i > 0) const SizedBox(width: 3),
          Expanded(
            child: Container(
              height: 6,
              decoration: BoxDecoration(
                color: i < taken
                    ? BookingsColors.greenFill
                    : BookingsColors.fieldBorder,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ],
      ],
    ),
  );
}

/// "7 of 10 joined" on the left, "3 spots left" on the right, places above.
class PlacesSummary extends StatelessWidget {
  const PlacesSummary({super.key, required this.game});

  final IndividualGame game;

  @override
  Widget build(BuildContext context) => Column(
    children: <Widget>[
      PlacesBar(taken: game.joinedCount, total: game.totalPlayers),
      const SizedBox(height: 8),
      Row(
        children: <Widget>[
          Expanded(
            child: Text(
              StringConstants.soloJoinedOf(game.joinedCount, game.totalPlayers),
              style: bookingsText(
                context,
                size: 14,
                color: BookingsColors.muted,
              ),
            ),
          ),
          Text(
            IndividualGameText.spots(game),
            style: bookingsText(
              context,
              size: 14,
              color: game.isFull ? BookingsColors.muted : BookingsColors.green,
              weight: FontWeight.w600,
            ),
          ),
        ],
      ),
    ],
  );
}

class IndividualGameCard extends StatelessWidget {
  const IndividualGameCard({
    super.key,
    required this.game,
    required this.onOpen,
    required this.onAction,
  });

  final IndividualGame game;
  final VoidCallback onOpen;

  /// Join while it is someone else's game, the group chat once I am in.
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) => Material(
    color: BookingsColors.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: BorderSide(color: BookingsColors.cardBorder),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onOpen,
      child: Padding(
        padding: const EdgeInsets.all(17),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        IndividualGameText.when(game),
                        style: bookingsText(
                          context,
                          size: 17,
                          color: BookingsColors.ink,
                          weight: FontWeight.w600,
                          height: 1.3,
                        ),
                      ),
                    ),
                    if (game.hasJoined) ...<Widget>[
                      const SizedBox(width: 10),
                      Padding(
                        padding: const EdgeInsets.only(top: 3),
                        child: OpponentDotLabel(
                          label: game.isMine
                              ? StringConstants.soloHosting
                              : StringConstants.soloJoined,
                          color: BookingsColors.green,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  game.venue,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: bookingsText(
                    context,
                    size: 14,
                    color: BookingsColors.muted,
                  ),
                ),
                const SizedBox(height: 16),
                PlacesSummary(game: game),
                const SizedBox(height: 14),
                Divider(height: 1, color: BookingsColors.divider),
                const SizedBox(height: 12),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        IndividualGameText.kind(game),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: bookingsText(
                          context,
                          size: 14,
                          color: BookingsColors.ink,
                          weight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      IndividualGameText.price(game),
                      style: bookingsText(
                        context,
                        size: 14,
                        color: BookingsColors.ink,
                        weight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                if (!game.hasJoined &&
                    game.wantedPositions.isNotEmpty) ...<Widget>[
                  const SizedBox(height: 2),
                  Text(
                    StringConstants.soloLookingFor(
                      IndividualGameText.wanted(game),
                    ),
                    style: bookingsText(
                      context,
                      size: 14,
                      color: BookingsColors.muted,
                    ),
                  ),
                ],
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: OpponentButton(
                label: game.hasJoined
                    ? StringConstants.soloGroupChat
                    : StringConstants.soloJoinGame,
                outlined: game.hasJoined,
                onTap: onAction,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
