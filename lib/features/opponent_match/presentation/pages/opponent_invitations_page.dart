import 'package:hamro_futsal/features/dashboard/presentation/widgets/home_header_style.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/bookings_phone_style.dart';
import 'package:hamro_futsal/core/utils/bloc_safe_add.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hamro_futsal/core/theme/app_colors.dart';
import 'package:hamro_futsal/core/theme/futsal_theme.dart';
import 'package:hamro_futsal/core/utils/app_utils.dart';
import 'package:hamro_futsal/core/utils/dimens.dart';
import 'package:hamro_futsal/core/utils/responsive.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';
import 'package:hamro_futsal/core/widgets/custom_app_bar.dart';
import 'package:hamro_futsal/core/widgets/custom_button.dart';
import 'package:hamro_futsal/core/widgets/custom_confirm_dialog.dart';
import 'package:hamro_futsal/features/message/presentation/pages/chat_launcher.dart';
import 'package:hamro_futsal/features/opponent_match/data/model/opponent_match_model.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/bloc/opponent_match_bloc/opponent_match_bloc.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/pages/opponent_match_details_page.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/utils/opponent_ui_utils.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/widgets/opponent_common.dart';

class OpponentInvitationsPage extends StatefulWidget {
  const OpponentInvitationsPage({super.key, required this.requestId});

  final String requestId;

  @override
  State<OpponentInvitationsPage> createState() =>
      _OpponentInvitationsPageState();
}

class _OpponentInvitationsPageState extends State<OpponentInvitationsPage> {
  /// The team whose "Play this team" was pressed, while the server confirms.
  String? _confirmingId;

  @override
  void initState() {
    super.initState();
    context.read<OpponentMatchBloc>().add(
      LoadInvitationsEvent(widget.requestId),
    );
  }

  void _reload() => context.read<OpponentMatchBloc>().add(
    LoadInvitationsEvent(widget.requestId, force: true),
  );

  OpponentRequestModel? _request(OpponentMatchState state) =>
      state.requestById(widget.requestId);

  Future<void> _confirmOpponent(
    OpponentRequestModel request,
    OpponentInvitationModel invitation,
  ) async {
    final int others = request.pendingInvitations
        .where((i) => i.id != invitation.id)
        .length;
    final bool confirmed = await showConfirmDialog(
      context: context,
      title: StringConstants.playTeamQuestion(invitation.teamName),
      message: others == 0
          ? StringConstants.selectOpponentConfirmSolo(invitation.teamName)
          : StringConstants.selectOpponentConfirmWithOthers(
              invitation.teamName,
              others,
            ),
      confirmText: StringConstants.confirmOpponent,
      icon: Icons.handshake_outlined,
    );
    if (!confirmed || !mounted) return;
    setState(() => _confirmingId = invitation.id);
    HapticFeedback.mediumImpact();
    // `POST /auth/opponent-requests/{id}/invitations/{invitationId}/accept` —
    // the server call that locks the match in for the chosen team and closes
    // the request for everyone else.
    final OpponentMatchBloc bloc = context.read<OpponentMatchBloc>();
    bloc.addIfOpen(SelectOpponentEvent(request, invitation));

    // The match only exists once the server says so, so the confirmation waits
    // for the call rather than announcing a match that may have been refused —
    // another team may have been picked, or the window may have closed.
    final OpponentMatchState result = await bloc.stream.firstWhere(
      (OpponentMatchState s) =>
          s.selectOpponentStatus != OpponentMatchStatus.loading,
    );
    if (!mounted) return;
    setState(() => _confirmingId = null);

    if (result.selectOpponentStatus == OpponentMatchStatus.failure) {
      AppUtils().showSnackBar(
        context,
        MsgType.error,
        result.selectOpponentError ?? StringConstants.somethingWentWrong,
        key: 'opponent_select_failed',
      );
      return;
    }
    AppUtils().showSnackBar(
      context,
      MsgType.success,
      others == 0
          ? StringConstants.matchConfirmedWithTeam(invitation.teamName)
          : StringConstants.matchConfirmedWithTeamOthersRejected(
              invitation.teamName,
              others,
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BookingsColors.page,
      appBar: CustomAppBar(
        title: StringConstants.teamsThatWantToPlay,
        backgroundColor: BookingsColors.page,
      ),
      body: SafeArea(
        top: false,
        child: BlocBuilder<OpponentMatchBloc, OpponentMatchState>(
          builder: (context, state) {
            final OpponentRequestModel? request = _request(state);
            if (request == null) {
              // The row is looked up by id across the fetched tabs, so a page
              // opened before (or alongside) that fetch has nothing yet — that
              // is loading, not a request that has gone away.
              if (state.isLoadingAnyRequests) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: LightColor.secondaryColor,
                  ),
                );
              }
              return Center(
                child: Padding(
                  padding: EdgeInsets.all(AppDimens.paddingX32),
                  child: Text(StringConstants.requestNoLongerAvailable),
                ),
              );
            }
            final List<OpponentInvitationModel> invitations =
                request.invitations;
            final List<Widget> intro = <Widget>[
              _RequestStrip(request: request),
              const SizedBox(height: AppDimens.paddingX18),
            ];
            final Widget header = request.isMatchConfirmed
                ? _ConfirmedBanner(
                    request: request,
                    onOpen: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => BlocProvider.value(
                          value: context.read<OpponentMatchBloc>(),
                          child: HomeHeaderTheme(
                            child: OpponentMatchDetailsPage(
                              requestId: request.id,
                            ),
                          ),
                        ),
                      ),
                    ),
                  )
                : const SizedBox.shrink();

            Widget card(OpponentInvitationModel invitation) => _InvitationCard(
              invitation: invitation,
              request: request,
              selected: invitation.status == InvitationStatus.selected,
              busy: _confirmingId == invitation.id,
              // Choosing is final and one at a time: no button once a team is
              // picked, and none to press while a choice is being confirmed.
              canChoose:
                  !request.isMatchConfirmed &&
                  request.selectedInvitation == null &&
                  invitation.status == InvitationStatus.pending,
              onChoose: state.isSelectingOpponent
                  ? null
                  : () => _confirmOpponent(request, invitation),
              onMessage: invitation.captainUserId > 0
                  ? () => ChatLauncher.startDirectUser(
                      context,
                      userId: invitation.captainUserId,
                    )
                  : null,
            );

            List<Widget> invitationList({int columns = 1}) {
              if (invitations.isEmpty &&
                  state.isLoadingInvitations(request.id)) {
                return const <Widget>[_InvitationsLoading()];
              }
              if (invitations.isEmpty &&
                  state.invitationErrorFor(request.id) != null) {
                return <Widget>[
                  _InvitationsError(
                    message: state.invitationErrorFor(request.id)!,
                    onRetry: _reload,
                  ),
                ];
              }
              if (invitations.isEmpty) return const <Widget>[_WaitingCard()];
              return <Widget>[
                // Rows are already on screen, so a refetch reports itself
                // here instead of replacing them.
                if (state.isLoadingInvitations(request.id))
                  const _RefreshingStrip(),
                if (columns == 1)
                  ...invitations.map(
                    (invitation) => Padding(
                      padding: AppUtils().getPadding(
                        bottom: AppDimens.paddingX12,
                      ),
                      child: card(invitation),
                    ),
                  )
                else
                  for (int r = 0; r < invitations.length; r += columns)
                    Padding(
                      padding: const EdgeInsets.only(
                        bottom: OpponentLayout.gap,
                      ),
                      child: OpponentGridRow(
                        columns: columns,
                        equalHeight: true,
                        children: <Widget>[
                          for (
                            int i = r;
                            i < invitations.length && i < r + columns;
                            i++
                          )
                            card(invitations[i]),
                        ],
                      ),
                    ),
              ];
            }

            Future<void> onRefresh() async {
              _reload();
              context.read<OpponentMatchBloc>().add(
                const LoadOpponentRequestsEvent(),
              );
            }

            // Desktop: the request and the confirm action on the left, the
            // invitations to choose from on the right.
            if (context.isDesktop) {
              return LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  const double side = 380;
                  const double pad = AppDimens.paddingX24;
                  final double listWidth =
                      (constraints.maxWidth.clamp(0, _twoColumnMaxWidth) -
                              pad * 2 -
                              side -
                              pad)
                          .toDouble();
                  final int columns = OpponentLayout.gridColumns(
                    context,
                    listWidth,
                    minCardWidth: 340,
                  );
                  return RefreshIndicator(
                    color: LightColor.secondaryColor,
                    onRefresh: onRefresh,
                    child: SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(
                        parent: BouncingScrollPhysics(),
                      ),
                      padding: const EdgeInsets.fromLTRB(pad, 16, pad, 32),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: _twoColumnMaxWidth - pad * 2,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              SizedBox(
                                width: side,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: <Widget>[...intro],
                                ),
                              ),
                              const SizedBox(width: pad),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: <Widget>[
                                    header,
                                    ...invitationList(columns: columns),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            }

            final bool tablet = context.isTabletOrWider;
            final List<Widget> rows = <Widget>[
              ...intro,
              header,
              ...invitationList(),
            ];
            return Column(
              children: <Widget>[
                Expanded(
                  child: RefreshIndicator(
                    color: LightColor.secondaryColor,
                    onRefresh: onRefresh,
                    child: ListView(
                      physics: const BouncingScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(
                        AppDimens.paddingX20,
                        AppDimens.paddingX12,
                        AppDimens.paddingX20,
                        AppDimens.paddingX24,
                      ),
                      // Tablet: each row centred at the column width, its
                      // content still left-aligned; the list stays lazy.
                      children: !tablet
                          ? rows
                          : <Widget>[
                              for (final Widget row in rows)
                                Align(
                                  alignment: Alignment.topCenter,
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      maxWidth: _singleColumnMaxWidth,
                                    ),
                                    child: SizedBox(
                                      width: double.infinity,
                                      child: row,
                                    ),
                                  ),
                                ),
                            ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  static const double _singleColumnMaxWidth = 760;
  static const double _twoColumnMaxWidth = 1200;
}

class _InvitationsLoading extends StatelessWidget {
  const _InvitationsLoading();

  static const int _cards = 2;

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);
    return Column(
      children: <Widget>[
        for (int i = 0; i < _cards; i++)
          Padding(
            padding: AppUtils().getPadding(bottom: AppDimens.paddingX12),
            child: OpponentCard(
              child: Row(
                children: <Widget>[
                  Container(
                    width: AppDimens.sizeX40,
                    height: AppDimens.sizeX40,
                    decoration: BoxDecoration(
                      color: BookingsColors.cardBorder.withValues(alpha: 0.55),
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: AppDimens.paddingX12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        _LoadingBar(widthFactor: 0.45),
                        const SizedBox(height: AppDimens.paddingX8),
                        _LoadingBar(widthFactor: 0.7, height: AppDimens.sizeX8),
                      ],
                    ),
                  ),
                  if (i == 0) ...<Widget>[
                    const SizedBox(width: AppDimens.paddingX12),
                    const SizedBox(
                      width: AppDimens.sizeX18,
                      height: AppDimens.sizeX18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: LightColor.secondaryColor,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        Text(
          StringConstants.loadingInvitations,
          style: textTheme.bodyTextSmall?.copyWith(color: BookingsColors.muted),
        ),
      ],
    );
  }
}

class _LoadingBar extends StatelessWidget {
  const _LoadingBar({
    required this.widthFactor,
    this.height = AppDimens.sizeX10,
  });

  final double widthFactor;
  final double height;

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      alignment: Alignment.centerLeft,
      widthFactor: widthFactor,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: BookingsColors.cardBorder.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(AppDimens.radiusX4),
        ),
      ),
    );
  }
}

class _RefreshingStrip extends StatelessWidget {
  const _RefreshingStrip();

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);
    return Padding(
      padding: AppUtils().getPadding(bottom: AppDimens.paddingX12),
      child: Row(
        children: <Widget>[
          const SizedBox(
            width: AppDimens.sizeX14,
            height: AppDimens.sizeX14,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: LightColor.secondaryColor,
            ),
          ),
          const SizedBox(width: AppDimens.paddingX8),
          Text(
            StringConstants.checkingForNewInvitations,
            style: textTheme.bodyTextSmall?.copyWith(
              color: BookingsColors.muted,
            ),
          ),
        ],
      ),
    );
  }
}

class _InvitationsError extends StatelessWidget {
  const _InvitationsError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);
    return OpponentCard(
      child: Column(
        children: <Widget>[
          Icon(
            Icons.cloud_off_rounded,
            size: AppDimens.sizeX28,
            color: BookingsColors.muted,
          ),
          const SizedBox(height: AppDimens.paddingX10),
          Text(
            message,
            textAlign: TextAlign.center,
            style: textTheme.bodyTextSmall?.copyWith(
              color: BookingsColors.muted,
            ),
          ),
          const SizedBox(height: AppDimens.paddingX12),
          CustomButton(
            text: StringConstants.retry,
            icon: Icons.refresh_rounded,
            minHeight: AppDimens.sizeX44,
            onPressed: onRetry,
          ),
        ],
      ),
    );
  }
}

class _RequestStrip extends StatelessWidget {
  const _RequestStrip({required this.request});

  final OpponentRequestModel request;

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);
    return OpponentCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  request.team,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyTextMedium?.copyWith(
                    color: BookingsColors.ink,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              OpponentStatusBadge(status: request.status),
            ],
          ),
          const SizedBox(height: AppDimens.paddingX8),
          _Line(
            icon: Icons.event_outlined,
            text: request.slot.isEmpty
                ? OpponentFmt.friendlyDateTime(request.dateTime)
                : '${OpponentFmt.friendlyDate(request.dateTime)} · '
                      '${request.slot}',
          ),
          const SizedBox(height: AppDimens.paddingX6),
          _Line(icon: Icons.location_on_outlined, text: request.venue),
          const SizedBox(height: AppDimens.paddingX6),
          _Line(
            icon: Icons.payments_outlined,
            text: request.myPct == null
                ? StringConstants.totalLoserPaysMore(
                    OpponentFmt.npr(request.totalFee),
                  )
                : StringConstants.youPayOfTotal(
                    OpponentFmt.npr(request.yourShare),
                    OpponentFmt.npr(request.totalFee),
                  ),
          ),
        ],
      ),
    );
  }
}

class _InvitationCard extends StatelessWidget {
  const _InvitationCard({
    required this.invitation,
    required this.request,
    required this.selected,
    required this.busy,
    required this.canChoose,
    required this.onChoose,
    this.onMessage,
  });

  final OpponentInvitationModel invitation;
  final OpponentRequestModel request;
  final bool selected;
  final bool busy;
  final bool canChoose;
  final VoidCallback? onChoose;
  final VoidCallback? onMessage;

  String _shareLine() {
    if (invitation.share > 0) {
      return StringConstants.theirShare(OpponentFmt.npr(invitation.share));
    }
    if (request.isResultCost) {
      final int? loser = request.resolvedLoserAmount;
      final int? pct = request.resolvedLoserPercent;
      if (loser == null) return StringConstants.loserPaysDecidedByResult;
      return '${StringConstants.ifTheyLose(OpponentFmt.npr(loser))}'
          '${pct == null ? '' : ' ($pct%)'}';
    }
    return StringConstants.theirShare(
      OpponentFmt.npr(request.totalFee - request.yourShare),
    );
  }

  String _metaLine() => <String>[
    if (invitation.captainName.isNotEmpty) invitation.captainName,
    if (invitation.playerCount > 0)
      StringConstants.playerCount(invitation.playerCount),
    if (invitation.respondedAt != null)
      StringConstants.answeredAt(
        OpponentFmt.friendlyDateTime(invitation.respondedAt!),
      )
    else if (invitation.acceptedAt != null)
      StringConstants.acceptedAt(
        OpponentFmt.friendlyDateTime(invitation.acceptedAt!),
      ),
  ].join(' · ');

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);
    final bool rejected = invitation.status == InvitationStatus.rejected;
    return SizedBox(
      width: double.infinity,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppDimens.radiusX14),
        child: Container(
          padding: AppUtils().getPadding(all: AppDimens.paddingX14),
          decoration: BoxDecoration(
            color: BookingsColors.surface,
            borderRadius: BorderRadius.circular(AppDimens.radiusX14),
            border: Border.all(
              color: selected
                  ? LightColor.secondaryColor
                  : BookingsColors.cardBorder,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          invitation.teamName.isEmpty
                              ? StringConstants.opponentTeam
                              : invitation.teamName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodyTextMedium?.copyWith(
                            color: BookingsColors.ink,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: AppDimens.sizeX2),
                        Text(
                          _metaLine(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodyTextSmall?.copyWith(
                            color: BookingsColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppDimens.paddingX12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: _Line(
                      icon: Icons.payments_outlined,
                      text: _shareLine(),
                    ),
                  ),
                  if (invitation.status != InvitationStatus.pending)
                    _StatusPill(status: invitation.status),
                ],
              ),
              if (invitation.message.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppDimens.paddingX10),
                Container(
                  width: double.infinity,
                  padding: AppUtils().getPadding(all: AppDimens.paddingX10),
                  decoration: BoxDecoration(
                    color: BookingsColors.page,
                    borderRadius: BorderRadius.circular(AppDimens.radiusX8),
                  ),
                  child: Text(
                    invitation.message,
                    style: textTheme.bodyTextSmall?.copyWith(
                      color: BookingsColors.muted,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
              if (canChoose || (onMessage != null && !rejected)) ...<Widget>[
                const SizedBox(height: AppDimens.paddingX14),
                Row(
                  children: <Widget>[
                    if (onMessage != null && !rejected)
                      Expanded(
                        child: OpponentButton(
                          label: StringConstants.chat,
                          outlined: true,
                          onTap: onMessage,
                        ),
                      ),
                    if (onMessage != null && !rejected && canChoose)
                      const SizedBox(width: AppDimens.paddingX10),
                    if (canChoose)
                      Expanded(
                        flex: 2,
                        child: OpponentButton(
                          label: StringConstants.chooseThisTeam,
                          busy: busy,
                          onTap: onChoose,
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.status});

  final InvitationStatus status;

  @override
  Widget build(BuildContext context) {
    return OpponentDotLabel(
      label: status.label,
      color: switch (status) {
        InvitationStatus.selected => LightColor.successColor,
        InvitationStatus.rejected => LightColor.redColor,
        InvitationStatus.pending => LightColor.warningColor,
      },
    );
  }
}

class _WaitingCard extends StatelessWidget {
  const _WaitingCard();

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);
    return OpponentCard(
      child: Column(
        children: <Widget>[
          Text(
            StringConstants.waitingForTeamsToAccept,
            style: textTheme.bodyTextMedium?.copyWith(
              color: BookingsColors.ink,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppDimens.paddingX6),
          Text(
            StringConstants.pullDownToRefreshInvitations,
            textAlign: TextAlign.center,
            style: textTheme.bodyTextSmall?.copyWith(
              color: BookingsColors.muted,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}

class _ConfirmedBanner extends StatelessWidget {
  const _ConfirmedBanner({required this.request, required this.onOpen});

  final OpponentRequestModel request;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);
    final String opponent =
        request.selectedInvitation?.teamName.isNotEmpty == true
        ? request.selectedInvitation!.teamName
        : request.acceptedByTeamName;
    return Container(
      width: double.infinity,
      margin: AppUtils().getMargin(bottom: AppDimens.marginX16),
      padding: AppUtils().getPadding(all: AppDimens.paddingX14),
      decoration: BoxDecoration(
        color: BookingsColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusX14),
        border: Border.all(color: BookingsColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  opponent.isEmpty
                      ? StringConstants.matchConfirmed
                      : StringConstants.matchConfirmedWith(opponent),
                  style: textTheme.bodyTextSmall?.copyWith(
                    color: LightColor.secondaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.paddingX10),
          SizedBox(
            height: AppDimens.sizeX40,
            width: double.infinity,
            child: CustomButton(
              text: StringConstants.viewMatchDetails,
              onPressed: onOpen,
            ),
          ),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    if (text.trim().isEmpty) return const SizedBox.shrink();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, size: 14, color: BookingsColors.muted),
        const SizedBox(width: AppDimens.paddingX8),
        Expanded(
          child: Text(
            text,
            style: FutsalTheme.getTextTheme(context).bodyTextSmall?.copyWith(
              color: BookingsColors.muted,
              fontWeight: FontWeight.w500,
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }
}
