import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/bookings_phone_style.dart';
import 'package:hamro_futsal/core/theme/app_colors.dart';
import 'package:hamro_futsal/core/theme/futsal_theme.dart';
import 'package:hamro_futsal/core/utils/app_utils.dart';
import 'package:hamro_futsal/core/utils/dimens.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';
import 'package:hamro_futsal/core/widgets/custom_app_bar.dart';
import 'package:hamro_futsal/core/widgets/custom_button.dart';
import 'package:hamro_futsal/core/widgets/custom_text_field.dart';
import 'package:hamro_futsal/features/message/presentation/pages/chat_launcher.dart';
import 'package:hamro_futsal/features/opponent_match/data/model/accept_opponent_request_request.dart';
import 'package:hamro_futsal/features/opponent_match/data/model/opponent_match_model.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/bloc/accept_request_bloc/accept_request_bloc.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/bloc/opponent_match_bloc/opponent_match_bloc.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/models/opponent_cost_split.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/utils/opponent_ui_utils.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/widgets/opponent_common.dart';

class AcceptOpponentRequestPage extends StatefulWidget {
  const AcceptOpponentRequestPage({super.key, required this.request});

  final OpponentRequestModel request;

  @override
  State<AcceptOpponentRequestPage> createState() =>
      _AcceptOpponentRequestPageState();
}

class _AcceptOpponentRequestPageState extends State<AcceptOpponentRequestPage> {
  final _noteCtrl = TextEditingController();
  final _teamNameCtrl = TextEditingController();

  TeamModel? _team;
  Timer? _ticker;
  Duration _remaining = Duration.zero;

  bool _creatingTeam = false;
  String _pendingTeamName = '';

  @override
  void initState() {
    super.initState();
    final teams = context.read<OpponentMatchBloc>().state.teams;
    if (teams.isEmpty) {
      context.read<OpponentMatchBloc>().add(const LoadTeamsEvent());
    }
    _tick();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _noteCtrl.dispose();
    _teamNameCtrl.dispose();
    super.dispose();
  }

  DateTime? _target;

  bool _closedLive = false;

  bool get _acceptClosed => widget.request.hasAcceptWindowClosed || _closedLive;

  void _tick() {
    if (widget.request.hasAcceptWindowClosed) {
      _ticker?.cancel();
      _ticker = null;
      if (mounted && _remaining != Duration.zero) {
        setState(() => _remaining = Duration.zero);
      }
      return;
    }
    _target =
        widget.request.acceptDeadline ??
        (_target ??
            (widget.request.acceptRemaining == null
                ? null
                : DateTime.now().add(widget.request.acceptRemaining!)));
    final DateTime? target = _target;
    if (target == null) return;
    final Duration remaining = target.difference(DateTime.now());
    if (remaining.inSeconds <= 0) {
      _ticker?.cancel();
      _ticker = null;
      if (mounted) {
        setState(() {
          _remaining = Duration.zero;
          _closedLive = true;
        });
      }
      return;
    }
    if (mounted) setState(() => _remaining = remaining);
  }

  String get _remainingLabel => OpponentFmt.countdown(_remaining);

  int get _formatSize {
    final match = RegExp(r'(\d+)\s*v\s*\d+').firstMatch(widget.request.summary);
    return int.tryParse(match?.group(1) ?? '') ?? 0;
  }

  void _createTeam() {
    final String name = _teamNameCtrl.text.trim();
    if (name.isEmpty || _creatingTeam) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _creatingTeam = true;
      _pendingTeamName = name;
    });
    context.read<OpponentMatchBloc>().add(CreateTeamEvent(name));
  }

  void _onTeamsChanged(OpponentMatchState state) {
    if (!_creatingTeam) return;
    if (state.errorMessage != null) {
      setState(() {
        _creatingTeam = false;
        _pendingTeamName = '';
      });
      AppUtils().showSnackBar(context, MsgType.error, state.errorMessage!);
      context.read<OpponentMatchBloc>().add(const ClearOpponentMessagesEvent());
      return;
    }
    if (state.teams.isEmpty) return;
    final TeamModel created = state.teams.firstWhere(
      (TeamModel t) =>
          t.name.trim().toLowerCase() == _pendingTeamName.toLowerCase(),
      orElse: () => state.teams.first,
    );
    setState(() {
      _creatingTeam = false;
      _pendingTeamName = '';
      _team = created;
      _teamNameCtrl.clear();
    });
    AppUtils().showSnackBar(
      context,
      MsgType.success,
      StringConstants.teamCreatedSendAcceptance(created.name),
    );
  }

  void _sendAcceptance() {
    final TeamModel? team = _team;
    if (team == null) {
      AppUtils().showSnackBar(
        context,
        MsgType.error,
        StringConstants.selectYourTeam,
      );
      return;
    }
    HapticFeedback.mediumImpact();
    context.read<AcceptOpponentRequestBloc>().add(
      SubmitAcceptEvent(
        AcceptOpponentRequestRequest(
          requestId: widget.request.id,
          teamId: team.id,
          message: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
        ),
      ),
    );
  }

  void _handleError(AcceptRequestState state) {
    final String message = switch (state.errorStatusCode) {
      409 =>
        state.errorMessage ?? StringConstants.requestJustAcceptedByAnotherTeam,
      410 => state.errorMessage ?? StringConstants.requestExpiredMessage,
      // The invitation was withdrawn, or it belongs to a team this user no
      // longer captains — either way there is nothing left to accept here.
      403 ||
      404 => state.errorMessage ?? StringConstants.invitationNoLongerAvailable,
      _ => state.errorMessage ?? StringConstants.somethingWentWrongTryAgain,
    };
    final bool terminal = const <int>{
      403,
      404,
      409,
      410,
    }.contains(state.errorStatusCode);
    AppUtils().showSnackBar(context, MsgType.error, message);
    if (terminal) Navigator.of(context).pop();
  }

  int get _peerUserId => widget.request.requesterUserId;

  Future<void> _openChat() {
    if (_peerUserId <= 0) {
      AppUtils().showSnackBar(
        context,
        MsgType.info,
        StringConstants.requesterCannotBeMessagedYet,
      );
      return Future<void>.value();
    }
    return ChatLauncher.startDirectUser(context, userId: _peerUserId);
  }

  @override
  Widget build(BuildContext context) {
    final bool closed = _acceptClosed;
    final bool showCountdown =
        !closed &&
        (widget.request.acceptDeadline != null ||
            widget.request.acceptRemaining != null) &&
        _remaining.inSeconds > 0;
    return Scaffold(
      backgroundColor: BookingsColors.page,
      appBar: CustomAppBar(
        title: StringConstants.acceptRequest,
        backgroundColor: BookingsColors.page,
      ),
      body: SafeArea(
        top: false,
        child: BlocConsumer<AcceptOpponentRequestBloc, AcceptRequestState>(
          listener: (context, state) {
            if (state.submitStatus == AcceptRequestStatus.success &&
                state.result != null) {
              AppUtils().showSnackBar(
                context,
                MsgType.success,
                StringConstants.acceptanceSentRequesterWillConfirm,
              );
              Navigator.of(context).pop(state.result);
              return;
            }
            if (state.submitStatus == AcceptRequestStatus.failure) {
              _handleError(state);
            }
          },
          builder: (context, state) {
            return BlocConsumer<OpponentMatchBloc, OpponentMatchState>(
              listenWhen: (previous, current) =>
                  previous.teams != current.teams ||
                  previous.errorMessage != current.errorMessage,
              listener: (context, matchState) => _onTeamsChanged(matchState),
              builder: (context, matchState) {
                final teams = matchState.teams;
                return Column(
                  children: [
                    Expanded(
                      child: ListView(
                        physics: const BouncingScrollPhysics(),
                        padding: EdgeInsets.fromLTRB(
                          AppDimens.paddingX20,
                          AppDimens.paddingX12,
                          AppDimens.paddingX20,
                          AppDimens.paddingX20,
                        ),
                        children: [
                          if (closed) ...[
                            const _AcceptClosedNotice(),
                            const SizedBox(height: AppDimens.paddingX14),
                          ],
                          _RequestSummaryCard(
                            request: widget.request,
                            closesIn: showCountdown ? _remainingLabel : null,
                            urgent: _remaining.inMinutes < 5,
                            onChat: _peerUserId > 0 ? _openChat : null,
                          ),
                          const SizedBox(height: AppDimens.paddingX18),
                          OpponentSectionLabel(
                            StringConstants.whichTeamWillPlay,
                          ),
                          if (matchState.teamsStatus ==
                                  OpponentMatchStatus.loading &&
                              teams.isEmpty)
                            const Padding(
                              padding: EdgeInsets.all(AppDimens.paddingX24),
                              child: Center(
                                child: CircularProgressIndicator(
                                  color: LightColor.secondaryColor,
                                ),
                              ),
                            )
                          else if (teams.isEmpty)
                            // No team yet: create the first one right here
                            // instead of sending the captain to My Teams and
                            // losing the request they were about to accept.
                            _CreateFirstTeamSection(
                              controller: _teamNameCtrl,
                              busy: _creatingTeam,
                              onCreate: _createTeam,
                            )
                          else
                            ...teams.map(
                              (team) => Padding(
                                padding: AppUtils().getPadding(
                                  bottom: AppDimens.paddingX10,
                                ),
                                child: _TeamOption(
                                  team: team,
                                  request: widget.request,
                                  formatSize: _formatSize,
                                  selected: team.id == _team?.id,
                                  onTap: () => setState(() => _team = team),
                                ),
                              ),
                            ),
                          const SizedBox(height: AppDimens.paddingX8),
                          OpponentSectionLabel(
                            StringConstants.messageToTheRequester,
                          ),
                          CustomTextField(
                            controller: _noteCtrl,
                            labelText: StringConstants.message,
                            hintText:
                                StringConstants.anythingOtherCaptainShouldKnow,
                            maxLines: 3,
                            minLines: 3,
                            textInputAction: TextInputAction.newline,
                            textCapitalization: TextCapitalization.sentences,
                            isRequired: false,
                          ),
                          const SizedBox(height: AppDimens.paddingX12),
                          Text(
                            StringConstants.payAtTheVenueNote,
                            style: FutsalTheme.getTextTheme(context)
                                .bodyTextSmall
                                ?.copyWith(
                                  color: BookingsColors.muted,
                                  height: 1.4,
                                ),
                          ),
                        ],
                      ),
                    ),
                    _BottomAction(
                      text: closed
                          ? StringConstants.closedAcceptWindowExpired
                          : StringConstants.sendAcceptance,
                      busy: state.submitStatus == AcceptRequestStatus.loading,
                      // A closed window would only ever come back 410, so the
                      // button stops before the request is sent.
                      enabled: !closed && _team != null,
                      onTap: _sendAcceptance,
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _AcceptClosedNotice extends StatelessWidget {
  const _AcceptClosedNotice();

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);
    return Container(
      width: double.infinity,
      padding: AppUtils().getPadding(all: AppDimens.paddingX12),
      decoration: BoxDecoration(
        color: LightColor.redLightColor,
        borderRadius: BorderRadius.circular(AppDimens.radiusX12),
        border: Border.all(color: LightColor.redColor.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: <Widget>[
          Icon(
            Icons.hourglass_disabled_rounded,
            size: AppDimens.sizeX18,
            color: LightColor.redColor,
          ),
          const SizedBox(width: AppDimens.paddingX10),
          Expanded(
            child: Text(
              StringConstants.requestExpiredMessage,
              style: textTheme.bodyTextSmall?.copyWith(
                color: LightColor.redColor,
                fontWeight: FontWeight.w600,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CreateFirstTeamSection extends StatelessWidget {
  const _CreateFirstTeamSection({
    required this.controller,
    required this.busy,
    required this.onCreate,
  });

  final TextEditingController controller;
  final bool busy;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);
    return OpponentCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      StringConstants.createYourTeamFirst,
                      style: textTheme.bodyTextSmall?.copyWith(
                        color: BookingsColors.ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppDimens.sizeX2),
                    Text(
                      StringConstants.needTeamToAcceptChallenge,
                      style: textTheme.bodyTextSmall?.copyWith(
                        color: BookingsColors.muted,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.paddingX12),
          CustomTextField(
            controller: controller,
            labelText: StringConstants.teamName,
            hintText: StringConstants.teamNameExampleHint,
            icon: Icons.groups_2_outlined,
            enabled: !busy,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => onCreate(),
          ),
          const SizedBox(height: AppDimens.paddingX12),
          CustomButton(
            text: StringConstants.createTeam,
            icon: Icons.add_rounded,
            isLoading: busy,
            minHeight: AppDimens.sizeX44,
            onPressed: busy ? null : onCreate,
          ),
        ],
      ),
    );
  }
}

class _RequestSummaryCard extends StatelessWidget {
  const _RequestSummaryCard({
    required this.request,
    required this.closesIn,
    required this.urgent,
    required this.onChat,
  });

  final OpponentRequestModel request;
  final String? closesIn;
  final bool urgent;
  final VoidCallback? onChat;

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);
    return OpponentCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      request.team,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyTextLarge?.copyWith(
                        color: BookingsColors.ink,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (request.summary.isNotEmpty) ...[
                      const SizedBox(height: AppDimens.sizeX2),
                      Text(
                        request.summary,
                        style: textTheme.bodyTextSmall?.copyWith(
                          color: BookingsColors.muted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (onChat != null)
                IconButton(
                  onPressed: onChat,
                  tooltip: StringConstants.chat,
                  icon: const Icon(
                    Icons.chat_bubble_outline_rounded,
                    size: AppDimens.sizeX20,
                    color: LightColor.secondaryColor,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppDimens.paddingX12),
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
          _Line(icon: Icons.payments_outlined, text: _feeLine(request)),
          if (closesIn != null) ...[
            const SizedBox(height: AppDimens.paddingX6),
            _Line(
              icon: Icons.timer_outlined,
              text: '${StringConstants.acceptWithin} $closesIn',
              color: urgent ? LightColor.redColor : null,
            ),
          ],
          if (request.message.isNotEmpty) ...[
            const SizedBox(height: AppDimens.paddingX6),
            _Line(icon: Icons.notes_rounded, text: request.message),
          ],
        ],
      ),
    );
  }
}

String _feeLine(OpponentRequestModel request) {
  final String total = OpponentFmt.npr(request.totalFee);
  if (request.isResultCost) {
    final int? loser = request.resolvedLoserAmount;
    return loser == null
        ? StringConstants.loserPaysTotal(total)
        : StringConstants.loserPaysOfTotal(OpponentFmt.npr(loser), total);
  }
  if (request.myPct == null) {
    return StringConstants.feeLoserPaysAmount(
      StringConstants.amountCourtFee(total),
      OpponentFmt.npr(request.yourShare),
    );
  }
  return StringConstants.youPayOfTotal(
    OpponentFmt.npr(request.yourShare),
    total,
  );
}

({String label, int amount}) _accepterStake(OpponentRequestModel request) =>
    request.isResultCost
    ? (
        label: StringConstants.ifYouLose,
        amount: request.resolvedLoserAmount ?? request.totalFee,
      )
    : (label: StringConstants.yourTeamShare, amount: request.yourShare);

class _TeamOption extends StatelessWidget {
  const _TeamOption({
    required this.team,
    required this.request,
    required this.formatSize,
    required this.selected,
    required this.onTap,
  });

  final TeamModel team;
  final OpponentRequestModel request;
  final int formatSize;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);
    final ({String label, int amount}) stake = _accepterStake(request);
    final cost = OpponentCostSplit.fromServerShare(
      totalFee: request.totalFee,
      accepterShare: stake.amount,
      playerCount: team.players.length,
    );
    final bool tooSmall = formatSize > 0 && team.players.length < formatSize;
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(AppDimens.radiusX12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppDimens.radiusX12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: AppUtils().getPadding(all: AppDimens.paddingX12),
          decoration: BoxDecoration(
            color: BookingsColors.surface,
            borderRadius: BorderRadius.circular(AppDimens.radiusX12),
            border: Border.all(
              color: selected
                  ? LightColor.secondaryColor
                  : BookingsColors.cardBorder,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      team.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyTextMedium?.copyWith(
                        color: BookingsColors.ink,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Icon(
                    selected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    color: selected
                        ? LightColor.secondaryColor
                        : BookingsColors.muted,
                    size: AppDimens.sizeX20,
                  ),
                ],
              ),
              const SizedBox(height: AppDimens.paddingX4),
              Text(
                '${StringConstants.playerCount(team.players.length)}'
                '${team.positionSummary.isEmpty ? '' : ' · ${team.positionSummary}'}',
                style: textTheme.bodyTextSmall?.copyWith(
                  color: BookingsColors.muted,
                ),
              ),
              const SizedBox(height: AppDimens.paddingX8),
              Text(
                team.players.isEmpty
                    ? '${stake.label}: ${OpponentFmt.npr(stake.amount)}'
                    : '${stake.label}: ${OpponentFmt.npr(stake.amount)} · '
                          '${StringConstants.amountPerPlayer(OpponentFmt.npr(cost.perPlayerShare))}',
                style: textTheme.bodyTextSmall?.copyWith(
                  color: LightColor.secondaryColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
              // The winner's side as agreed: nothing only when the loser pays
              // it all.
              if (request.isResultCost && request.resolvedWinnerAmount != null)
                Text(
                  request.resolvedWinnerAmount == 0
                      ? StringConstants.winAndPayNothingSettledAtVenue
                      : StringConstants.winAndYouPay(
                          OpponentFmt.npr(request.resolvedWinnerAmount!),
                        ),
                  style: textTheme.bodyTextSmall?.copyWith(
                    color: BookingsColors.muted,
                  ),
                ),
              if (tooSmall) ...[
                const SizedBox(height: AppDimens.paddingX6),
                Text(
                  StringConstants.rosterTooSmallForFormat(formatSize),
                  style: textTheme.bodyTextSmall?.copyWith(
                    color: LightColor.warningColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.icon, required this.text, this.color});

  final IconData icon;
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    if (text.trim().isEmpty) return const SizedBox.shrink();
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: color ?? BookingsColors.muted),
        const SizedBox(width: AppDimens.paddingX8),
        Expanded(
          child: Text(
            text,
            style: FutsalTheme.getTextTheme(context).bodyTextSmall?.copyWith(
              color: color ?? BookingsColors.ink,
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }
}

class _BottomAction extends StatelessWidget {
  const _BottomAction({
    required this.text,
    required this.busy,
    required this.enabled,
    required this.onTap,
  });

  final String text;
  final bool busy;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => OpponentBottomBar(
    child: OpponentButton(
      label: text,
      height: 48,
      busy: busy,
      onTap: enabled ? onTap : null,
    ),
  );
}
