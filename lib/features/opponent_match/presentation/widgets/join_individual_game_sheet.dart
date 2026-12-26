import 'package:flutter/material.dart';
import 'package:hamro_futsal/core/theme/app_colors.dart';
import 'package:hamro_futsal/core/utils/app_utils.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/bookings_phone_style.dart';
import 'package:hamro_futsal/features/opponent_match/data/model/individual_game_model.dart';
import 'package:hamro_futsal/features/opponent_match/data/model/opponent_match_model.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/bloc/individual_games_cubit/individual_games_cubit.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/utils/opponent_ui_utils.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/widgets/individual_game_widgets.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/widgets/opponent_common.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/widgets/opponent_sheets.dart';

/// Asks where the player wants to play, then joins.
class JoinIndividualGameSheet extends StatefulWidget {
  const JoinIndividualGameSheet._({required this.game, required this.cubit});

  final IndividualGame game;
  final IndividualGamesCubit cubit;

  /// True once the player is in.
  static Future<bool> show(
    BuildContext context, {
    required IndividualGame game,
    required IndividualGamesCubit cubit,
  }) async =>
      await showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        backgroundColor: LightColor.transparentColor,
        builder: (_) => JoinIndividualGameSheet._(game: game, cubit: cubit),
      ) ??
      false;

  @override
  State<JoinIndividualGameSheet> createState() =>
      _JoinIndividualGameSheetState();
}

class _JoinIndividualGameSheetState extends State<JoinIndividualGameSheet> {
  PlayerPosition? _position;
  bool _joining = false;

  Future<void> _join() async {
    setState(() => _joining = true);
    final String? error = await widget.cubit.join(
      widget.game.id,
      position: _position,
    );
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() => _joining = false);
    AppUtils().showSnackBar(context, MsgType.error, error);
  }

  @override
  Widget build(BuildContext context) {
    final IndividualGame game = widget.game;
    return OpponentSheetShell(
      title: StringConstants.soloJoinGame,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            IndividualGameText.when(game),
            style: bookingsText(
              context,
              size: 15,
              color: BookingsColors.ink,
              weight: FontWeight.w600,
            ),
          ),
          Text(
            game.venue,
            style: bookingsText(context, size: 14, color: BookingsColors.muted),
          ),
          const SizedBox(height: 24),
          OpponentSectionLabel(StringConstants.soloWhereDoYouPlay),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final PlayerPosition? position in <PlayerPosition?>[
                null,
                ...PlayerPosition.values,
              ])
                IntrinsicWidth(
                  child: OpponentPillChip(
                    label: position?.label ?? StringConstants.soloAnyPosition,
                    active: position == _position,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    onTap: () => setState(() => _position = position),
                  ),
                ),
            ],
          ),
          if (game.wantedPositions.isNotEmpty) ...<Widget>[
            const SizedBox(height: 10),
            Text(
              StringConstants.soloLookingFor(IndividualGameText.wanted(game)),
              style: bookingsText(
                context,
                size: 14,
                color: BookingsColors.muted,
              ),
            ),
          ],
          const SizedBox(height: 24),
          Divider(height: 1, color: BookingsColors.divider),
          const SizedBox(height: 14),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  StringConstants.soloYouPayAtVenue,
                  style: bookingsText(
                    context,
                    size: 14,
                    color: BookingsColors.muted,
                  ),
                ),
              ),
              Text(
                game.pricePerPlayer == 0
                    ? StringConstants.soloFreeToJoin
                    : OpponentFmt.npr(game.pricePerPlayer),
                style: bookingsText(
                  context,
                  size: 16,
                  color: BookingsColors.ink,
                  weight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          OpponentButton(
            label: StringConstants.soloJoinGame,
            height: 48,
            busy: _joining,
            onTap: _join,
          ),
        ],
      ),
    );
  }
}
