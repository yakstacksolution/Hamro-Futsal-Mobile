import 'package:flutter/material.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/bookings_phone_style.dart';
import 'package:hamro_futsal/core/theme/app_colors.dart';
import 'package:hamro_futsal/core/theme/futsal_theme.dart';
import 'package:hamro_futsal/core/utils/dimens.dart';
import 'package:hamro_futsal/features/opponent_match/data/model/opponent_match_model.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/models/opponent_cost_split.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/utils/opponent_ui_utils.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/widgets/opponent_common.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';

class OpponentCostSplitCard extends StatelessWidget {
  const OpponentCostSplitCard({
    super.key,
    required this.cost,
    required this.onSplit,
    required this.onBasisChange,
    required this.onPercentChange,
    required this.onLoserPctChange,
  });

  final OpponentCostSplit cost;
  final ValueChanged<SplitMode> onSplit;
  final ValueChanged<SplitBasis> onBasisChange;
  final ValueChanged<int> onPercentChange;
  final ValueChanged<int> onLoserPctChange;

  @override
  Widget build(BuildContext context) {
    void choose(SplitMode split, [SplitBasis? basis]) {
      onSplit(split);
      if (basis != null) onBasisChange(basis);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OpponentOptionTile(
          title: StringConstants.splitEqually,
          subtitle: StringConstants.splitEquallyHint,
          icon: Icons.balance_rounded,
          selected: cost.split == SplitMode.even,
          onTap: () => choose(SplitMode.even),
        ),
        const SizedBox(height: AppDimens.paddingX10),
        OpponentOptionTile(
          title: StringConstants.chooseMyShare,
          subtitle: StringConstants.chooseMyShareHint,
          icon: Icons.tune_rounded,
          selected: cost.isCustomTeams,
          onTap: () => choose(SplitMode.custom, SplitBasis.teams),
        ),
        const SizedBox(height: AppDimens.paddingX10),
        OpponentOptionTile(
          title: StringConstants.loserPaysMore,
          subtitle: StringConstants.loserPaysMoreHint,
          icon: Icons.emoji_events_outlined,
          selected: cost.isResultBased,
          onTap: () => choose(SplitMode.custom, SplitBasis.result),
        ),
        const SizedBox(height: AppDimens.paddingX18),
        OpponentCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (cost.split == SplitMode.custom) ...[
                _PercentSlider(
                  percent: cost.isResultBased
                      ? cost.loserPercent
                      : cost.myPercent,
                  label: cost.isResultBased
                      ? StringConstants.loserPays
                      : StringConstants.mySidePays,
                  // Result-based reaches 100: "loser pays everything" is a
                  // rule people agree on. A fixed per-side split stops short
                  // of 0/100, which would leave one team paying nothing.
                  min: cost.isResultBased ? 50 : 10,
                  max: cost.isResultBased ? 100 : 90,
                  onChanged: cost.isResultBased
                      ? onLoserPctChange
                      : onPercentChange,
                ),
                const SizedBox(height: AppDimens.paddingX8),
              ],
              _CostLine(
                label: StringConstants.courtFee,
                value: cost.hasCourtFee
                    ? OpponentFmt.npr(cost.courtFee)
                    : StringConstants.courtFeeNotSetYet,
              ),
              const SizedBox(height: AppDimens.paddingX10),
              Divider(
                height: 1,
                thickness: 1,
                color: BookingsColors.cardBorder,
              ),
              const SizedBox(height: AppDimens.paddingX10),
              _CostLine(
                label: cost.isResultBased
                    ? StringConstants.loserPays
                    : StringConstants.yourTeam,
                value: OpponentFmt.npr(
                  cost.isResultBased ? cost.loserShare : cost.yourShare,
                ),
                emphasised: true,
              ),
              const SizedBox(height: AppDimens.paddingX10),
              _CostLine(
                label: cost.isResultBased
                    ? StringConstants.winnerPays
                    : StringConstants.opponentTeam,
                value: OpponentFmt.npr(
                  cost.isResultBased ? cost.winnerShare : cost.opponentShare,
                ),
              ),
              if (!cost.isResultBased && cost.perPlayerShare > 0) ...[
                const SizedBox(height: AppDimens.paddingX10),
                _CostLine(
                  label: StringConstants.perPlayerCount(cost.playerCount),
                  value: OpponentFmt.npr(cost.perPlayerShare),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _PercentSlider extends StatelessWidget {
  const _PercentSlider({
    required this.percent,
    required this.label,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final int percent;
  final String label;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _CostLine(label: label, value: '$percent%', emphasised: true),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            trackHeight: 4,
            activeTrackColor: LightColor.secondaryColor,
            inactiveTrackColor: BookingsColors.cardBorder,
            thumbColor: LightColor.secondaryColor,
            overlayColor: LightColor.secondaryColor.withValues(alpha: 0.12),
          ),
          child: Slider(
            value: percent.clamp(min, max).toDouble(),
            min: min.toDouble(),
            max: max.toDouble(),
            divisions: ((max - min) / 10).round(),
            semanticFormatterCallback: (double v) => '${v.round()}%',
            onChanged: (double v) => onChanged(v.round()),
          ),
        ),
      ],
    );
  }
}

class _CostLine extends StatelessWidget {
  const _CostLine({
    required this.label,
    required this.value,
    this.emphasised = false,
  });

  final String label;
  final String value;
  final bool emphasised;

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: textTheme.bodyTextSmall?.copyWith(
              color: emphasised ? BookingsColors.ink : BookingsColors.muted,
              fontWeight: emphasised ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
        const SizedBox(width: AppDimens.paddingX8),
        Text(
          value,
          style: textTheme.bodyTextMedium?.copyWith(
            color: emphasised ? LightColor.secondaryColor : BookingsColors.ink,
            fontWeight: emphasised ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
