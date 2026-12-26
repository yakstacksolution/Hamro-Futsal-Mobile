import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/bookings_phone_style.dart';
import 'package:hamro_futsal/core/theme/app_colors.dart';
import 'package:hamro_futsal/core/theme/futsal_theme.dart';
import 'package:hamro_futsal/core/utils/app_utils.dart';
import 'package:hamro_futsal/core/utils/dimens.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';
import 'package:hamro_futsal/core/widgets/custom_app_bar.dart';
import 'package:hamro_futsal/core/widgets/custom_button.dart';
import 'package:hamro_futsal/features/message/presentation/pages/chat_launcher.dart';
import 'package:hamro_futsal/features/opponent_match/data/model/opponent_match_details_model.dart';
import 'package:hamro_futsal/features/opponent_match/data/model/opponent_match_model.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/bloc/opponent_match_bloc/opponent_match_bloc.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/utils/opponent_ui_utils.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/widgets/opponent_common.dart';

class OpponentMatchDetailsPage extends StatefulWidget {
  const OpponentMatchDetailsPage({super.key, required this.requestId});

  final String requestId;

  @override
  State<OpponentMatchDetailsPage> createState() =>
      _OpponentMatchDetailsPageState();
}

class _OpponentMatchDetailsPageState extends State<OpponentMatchDetailsPage> {
  @override
  void initState() {
    super.initState();
    // The settled request's own endpoint is the authority here — the list row
    // is only a summary built for a card.
    context.read<OpponentMatchBloc>().add(
      LoadMatchDetailsEvent(widget.requestId),
    );
  }

  void _reload() => context.read<OpponentMatchBloc>().add(
    LoadMatchDetailsEvent(widget.requestId, force: true),
  );

  Future<void> _openChat(OpponentMatchDetailsModel match) {
    final int id = match.chat.conversationId ?? 0;
    if (id > 0) {
      return ChatLauncher.openConversation(context, conversationId: id);
    }
    final int peer = _fallbackPeerId();
    if (peer <= 0) {
      AppUtils().showSnackBar(
        context,
        MsgType.info,
        StringConstants.matchChatNotOpenYet,
      );
      return Future<void>.value();
    }
    return ChatLauncher.startDirectUser(context, userId: peer);
  }

  int _fallbackPeerId() {
    final OpponentRequestModel? r = context
        .read<OpponentMatchBloc>()
        .state
        .requestById(widget.requestId);
    if (r == null) return 0;
    if (r.isMine) {
      final int captain = r.selectedInvitation?.captainUserId ?? 0;
      return captain > 0 ? captain : r.acceptedByUserId;
    }
    return r.requesterUserId;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BookingsColors.page,
      appBar: CustomAppBar(
        title: StringConstants.matchDetails,
        backgroundColor: BookingsColors.page,
      ),
      body: SafeArea(
        top: false,
        child: BlocBuilder<OpponentMatchBloc, OpponentMatchState>(
          builder: (context, state) {
            final OpponentMatchDetailsModel? match = state.matchDetailsFor(
              widget.requestId,
            );
            if (match == null) {
              if (state.isLoadingMatchDetails(widget.requestId)) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: LightColor.secondaryColor,
                  ),
                );
              }
              return _MatchDetailsError(
                message:
                    state.matchDetailErrorFor(widget.requestId) ??
                    StringConstants.matchNoLongerAvailable,
                onRetry: _reload,
              );
            }
            return _MatchDetailsBody(
              match: match,
              onRefresh: _reload,
              onOpenChat: () => _openChat(match),
            );
          },
        ),
      ),
    );
  }
}

class _MatchDetailsBody extends StatelessWidget {
  const _MatchDetailsBody({
    required this.match,
    required this.onRefresh,
    required this.onOpenChat,
  });

  final OpponentMatchDetailsModel match;
  final VoidCallback onRefresh;
  final VoidCallback onOpenChat;

  @override
  Widget build(BuildContext context) {
    final MatchKickoff kickoff = match.kickoff;
    final MatchVenue venue = match.venue;
    final MatchCostSplit cost = match.cost;
    final MatchChat chat = match.chat;

    return Column(
      children: <Widget>[
        Expanded(
          child: RefreshIndicator(
            color: LightColor.secondaryColor,
            onRefresh: () async => onRefresh(),
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: EdgeInsets.fromLTRB(
                AppDimens.paddingX20,
                AppDimens.paddingX14,
                AppDimens.paddingX20,
                AppDimens.paddingX24,
              ),
              children: <Widget>[
                _Fixture(
                  home: match.summary.requestingTeam,
                  away: match.summary.opponentTeam,
                  confirmed: match.isConfirmed,
                  statusLine: match.summary.statusLine,
                ),
                const SizedBox(height: AppDimens.paddingX18),
                OpponentSectionLabel(StringConstants.kickoff),
                OpponentCard(
                  child: Column(
                    children: <Widget>[
                      if (kickoff.whenLabel.isNotEmpty)
                        _DetailRow(
                          icon: Icons.event_outlined,
                          label: StringConstants.date,
                          value: kickoff.whenLabel,
                        ),
                      if (kickoff.slotLabel.isNotEmpty) ...<Widget>[
                        const SizedBox(height: AppDimens.paddingX12),
                        _DetailRow(
                          icon: Icons.schedule_outlined,
                          label: StringConstants.slot,
                          value: kickoff.slotLabel,
                        ),
                      ],
                      if (kickoff.formatLabel.isNotEmpty) ...<Widget>[
                        const SizedBox(height: AppDimens.paddingX12),
                        _DetailRow(
                          icon: Icons.sports_soccer_rounded,
                          label: StringConstants.format,
                          value: kickoff.formatLabel,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppDimens.paddingX18),
                OpponentSectionLabel(StringConstants.linkedVenueBooking),
                OpponentCard(
                  child: Column(
                    children: <Widget>[
                      _DetailRow(
                        icon: Icons.location_on_outlined,
                        label: StringConstants.venue,
                        value: venue.isEmpty
                            ? StringConstants.notSet
                            : venue.displayName,
                      ),
                      if (venue.venueAddress.isNotEmpty) ...<Widget>[
                        const SizedBox(height: AppDimens.paddingX12),
                        _DetailRow(
                          icon: Icons.map_outlined,
                          label: StringConstants.address,
                          value: venue.venueAddress,
                        ),
                      ],
                      const SizedBox(height: AppDimens.paddingX12),
                      // The server explains the link state in its own words —
                      // an external court has no booking to point at.
                      _DetailRow(
                        icon: venue.isLinked
                            ? Icons.link_rounded
                            : Icons.link_off_rounded,
                        label: StringConstants.status,
                        value: venue.label.isEmpty
                            ? (venue.isLinked
                                  ? StringConstants.venueLinkedToThisMatch
                                  : StringConstants.arrangedOutsideTheApp)
                            : venue.label,
                        accent: venue.isLinked,
                      ),
                      if (venue.bookingId.isNotEmpty) ...<Widget>[
                        const SizedBox(height: AppDimens.paddingX12),
                        _DetailRow(
                          icon: Icons.confirmation_number_outlined,
                          label: StringConstants.bookingReference,
                          value: venue.bookingId,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppDimens.paddingX18),
                OpponentSectionLabel(StringConstants.costSplit),
                OpponentCard(
                  child: Column(
                    children: <Widget>[
                      _MoneyRow(
                        label: StringConstants.totalCourtFee,
                        value: OpponentFmt.npr(cost.totalCourtFee),
                      ),
                      // Both sides are named, so each captain can see what the
                      // other owes rather than only their own half.
                      if (!cost.requestingTeamShare.isEmpty) ...<Widget>[
                        const SizedBox(height: AppDimens.paddingX8),
                        _ShareRow(share: cost.requestingTeamShare, own: true),
                      ],
                      if (!cost.opponentTeamShare.isEmpty) ...<Widget>[
                        const SizedBox(height: AppDimens.paddingX8),
                        _ShareRow(share: cost.opponentTeamShare, own: false),
                      ],
                      if (cost.settlementNote.isNotEmpty) ...<Widget>[
                        const SizedBox(height: AppDimens.paddingX8),
                        _MoneyRow(
                          label: StringConstants.settlement,
                          value: cost.settlementNote,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppDimens.paddingX18),
                OpponentSectionLabel(StringConstants.matchChat),
                _ChatCard(
                  title: chat.title,
                  description: chat.description,
                  enabled: chat.canOpen,
                  onOpen: onOpenChat,
                ),
              ],
            ),
          ),
        ),
        if (chat.canOpen)
          OpponentBottomBar(
            child: OpponentButton(
              label: chat.ctaLabel.isEmpty
                  ? StringConstants.openMatchChat
                  : chat.ctaLabel,
              height: 48,
              onTap: onOpenChat,
            ),
          ),
      ],
    );
  }
}

class _MatchDetailsError extends StatelessWidget {
  const _MatchDetailsError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(AppDimens.paddingX32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: AppDimens.paddingX16),
          SizedBox(
            height: AppDimens.sizeX54,
            child: CustomButton(
              text: StringConstants.tryAgain,
              icon: Icons.refresh_rounded,
              onPressed: onRetry,
            ),
          ),
        ],
      ),
    ),
  );
}

class _ShareRow extends StatelessWidget {
  const _ShareRow({required this.share, required this.own});

  final MatchShare share;

  final bool own;

  @override
  Widget build(BuildContext context) {
    final String label = share.label.isNotEmpty
        ? share.label
        : <String>[
            own ? StringConstants.yourShare : StringConstants.opponentShare,
            if (share.percent != null)
              StringConstants.percentInParentheses(share.percent!),
          ].join(' ');
    return _MoneyRow(
      label: label,
      // A result-keyed split has no amount until the match is played.
      value: share.amount == null
          ? StringConstants.decidedByResult
          : OpponentFmt.npr(share.amount!),
      emphasised: own,
    );
  }
}

class _Fixture extends StatelessWidget {
  const _Fixture({
    required this.home,
    required this.away,
    required this.confirmed,
    required this.statusLine,
  });

  final MatchTeamRef home;
  final MatchTeamRef away;
  final bool confirmed;

  final String statusLine;

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: BookingsColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusX14),
        border: Border.all(color: BookingsColors.cardBorder),
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(child: _TeamBadge(team: home)),
              Padding(
                padding: AppUtils().getPadding(
                  symmetricHorizontal: AppDimens.paddingX8,
                ),
                child: Text(
                  StringConstants.versusAbbr,
                  style: textTheme.bodyTextMedium?.copyWith(
                    color: BookingsColors.muted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Expanded(child: _TeamBadge(team: away)),
            ],
          ),
          const SizedBox(height: AppDimens.paddingX12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(
                confirmed
                    ? Icons.check_circle_rounded
                    : Icons.hourglass_top_rounded,
                size: AppDimens.sizeX16,
                color: confirmed
                    ? LightColor.successColor
                    : LightColor.warningColor,
              ),
              const SizedBox(width: AppDimens.paddingX6),
              Text(
                statusLine.isNotEmpty
                    ? statusLine
                    : (confirmed
                          ? StringConstants.matchCreatedChatRoomOpened
                          : StringConstants.waitingOnFinalConfirmation),
                style: textTheme.bodyTextSmall?.copyWith(
                  color: confirmed
                      ? LightColor.successColor
                      : LightColor.warningColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TeamBadge extends StatelessWidget {
  const _TeamBadge({required this.team});

  final MatchTeamRef team;

  @override
  Widget build(BuildContext context) => Text(
    team.name.isEmpty ? StringConstants.team : team.name,
    maxLines: 2,
    textAlign: TextAlign.center,
    overflow: TextOverflow.ellipsis,
    style: bookingsText(
      context,
      size: 18,
      color: BookingsColors.ink,
      weight: FontWeight.w600,
      height: 1.25,
    ),
  );
}

class _ChatCard extends StatelessWidget {
  const _ChatCard({
    required this.title,
    required this.description,
    required this.enabled,
    required this.onOpen,
  });

  final String title;
  final String description;
  final bool enabled;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);
    return OpponentCard(
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title.isNotEmpty
                      ? title
                      : (enabled
                            ? StringConstants.chatRoomCreatedAutomatically
                            : StringConstants.chatOpensOnceOpponentConfirmed),
                  style: textTheme.bodyTextSmall?.copyWith(
                    color: BookingsColors.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppDimens.sizeX2),
                Text(
                  description.isNotEmpty
                      ? description
                      : (enabled
                            ? StringConstants.matchChatEnabledDescription
                            : StringConstants.matchChatPendingDescription),
                  style: textTheme.bodyTextSmall?.copyWith(
                    color: BookingsColors.muted,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          if (enabled)
            IconButton(
              onPressed: onOpen,
              icon: const Icon(
                Icons.arrow_forward_rounded,
                size: AppDimens.sizeX18,
                color: LightColor.secondaryColor,
              ),
            ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.accent = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(
          icon,
          size: AppDimens.sizeX18,
          color: accent ? LightColor.secondaryColor : BookingsColors.muted,
        ),
        const SizedBox(width: AppDimens.paddingX10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                label,
                style: textTheme.bodyTextSmall?.copyWith(
                  color: BookingsColors.muted,
                ),
              ),
              const SizedBox(height: AppDimens.sizeX2),
              Text(
                value,
                style: textTheme.bodyTextSmall?.copyWith(
                  color: accent
                      ? LightColor.secondaryColor
                      : BookingsColors.ink,
                  fontWeight: FontWeight.w600,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MoneyRow extends StatelessWidget {
  const _MoneyRow({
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
      children: <Widget>[
        Expanded(
          child: Text(
            label,
            style: textTheme.bodyTextSmall?.copyWith(
              color: BookingsColors.muted,
              fontWeight: emphasised ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
        Text(
          value,
          style:
              (emphasised ? textTheme.bodyTextMedium : textTheme.bodyTextSmall)
                  ?.copyWith(
                    color: emphasised
                        ? LightColor.secondaryColor
                        : BookingsColors.ink,
                    fontWeight: emphasised ? FontWeight.w600 : FontWeight.w600,
                  ),
        ),
      ],
    );
  }
}
