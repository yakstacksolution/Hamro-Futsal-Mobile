import 'package:hamro_futsal/features/bookings/presentation/widgets/bookings_phone_style.dart';
import 'package:hamro_futsal/core/utils/bloc_safe_add.dart';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hamro_futsal/core/theme/app_colors.dart';
import 'package:hamro_futsal/core/theme/futsal_theme.dart';
import 'package:hamro_futsal/core/utils/app_utils.dart';
import 'package:hamro_futsal/core/utils/dimens.dart';
import 'package:hamro_futsal/core/widgets/custom_button.dart';
import 'package:hamro_futsal/core/widgets/custom_delete_dialog.dart';
import 'package:hamro_futsal/features/dashboard/presentation/widgets/home_header_style.dart';
import 'package:hamro_futsal/features/message/presentation/pages/chat_launcher.dart';
import 'package:hamro_futsal/features/opponent_match/data/model/opponent_match_model.dart';
import 'package:hamro_futsal/features/opponent_match/data/model/opponent_request_tab.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/bloc/accept_request_bloc/accept_request_bloc.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/bloc/opponent_match_bloc/opponent_match_bloc.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/pages/accept_opponent_request_page.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/pages/opponent_invitations_page.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/pages/opponent_match_details_page.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/utils/opponent_ui_utils.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/widgets/opponent_common.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';

const Duration kAcceptWindow = Duration(minutes: 20);

enum RequestFilter { open, mine, invitations, settled }

extension RequestFilterX on RequestFilter {
  String get label => switch (this) {
    RequestFilter.open => StringConstants.needOpponent,
    RequestFilter.mine => StringConstants.myRequests,
    RequestFilter.invitations => StringConstants.invitations,
    RequestFilter.settled => StringConstants.totalSettled,
  };

  /// One plain sentence on what the section is for.
  String get hint => switch (this) {
    RequestFilter.open => StringConstants.opponentHintOpen,
    RequestFilter.mine => StringConstants.opponentHintMine,
    RequestFilter.invitations => StringConstants.opponentHintAsked,
    RequestFilter.settled => StringConstants.opponentHintConfirmed,
  };

  OpponentRequestTab get tab => switch (this) {
    RequestFilter.open => OpponentRequestTab.needOpponent,
    RequestFilter.mine => OpponentRequestTab.myRequests,
    RequestFilter.invitations => OpponentRequestTab.invitations,
    RequestFilter.settled => OpponentRequestTab.settled,
  };
}

bool _isMine(OpponentRequestModel r) =>
    r.isMine ||
    r.status == RequestStatus.sent ||
    r.status == RequestStatus.draft ||
    r.status == RequestStatus.pendingApproval;

class OpponentRequestsView extends StatefulWidget {
  const OpponentRequestsView({
    super.key,
    required this.filter,
    required this.onFilter,
    required this.onCompleteDraft,
  });

  final RequestFilter filter;
  final ValueChanged<RequestFilter> onFilter;

  final ValueChanged<OpponentRequestModel> onCompleteDraft;

  @override
  State<OpponentRequestsView> createState() => _OpponentRequestsViewState();
}

class _OpponentRequestsViewState extends State<OpponentRequestsView> {
  late final PageController _pageCtrl;

  RequestFilter get filter => widget.filter;
  ValueChanged<OpponentRequestModel> get onCompleteDraft =>
      widget.onCompleteDraft;

  @override
  void initState() {
    super.initState();
    _pageCtrl = PageController(initialPage: widget.filter.index);
  }

  @override
  void didUpdateWidget(covariant OpponentRequestsView oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The parent owns the selection, so a chip tap (or a programmatic jump
    // like "show my new request") arrives here as a new filter — animate the
    // pager onto it. Guard on the current page so the animation that a swipe
    // already performed is not re-run on top of itself.
    final int target = widget.filter.index;
    if (oldWidget.filter == widget.filter) return;
    if (!_pageCtrl.hasClients || _pageCtrl.page?.round() == target) return;
    _pageCtrl.animateToPage(
      target,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    final RequestFilter next = RequestFilter.values[index];
    if (next == widget.filter) return;
    widget.onFilter(next);
  }

  int _chatPeerId(OpponentRequestModel r) =>
      _isMine(r) ? r.acceptedByUserId : r.requesterUserId;

  Future<void> _openAcceptFlow(
    BuildContext context,
    OpponentRequestModel request,
  ) async {
    final bloc = context.read<OpponentMatchBloc>();
    final OpponentRequestModel? updated = await Navigator.of(context)
        .push<OpponentRequestModel>(
          MaterialPageRoute(
            builder: (_) => MultiBlocProvider(
              providers: [
                BlocProvider.value(value: bloc),
                BlocProvider(
                  create: (_) => AcceptOpponentRequestBloc(bloc.useCase),
                ),
              ],
              child: HomeHeaderTheme(
                child: AcceptOpponentRequestPage(request: request),
              ),
            ),
          ),
        );
    if (updated != null) bloc.addIfOpen(RequestAcceptedEvent(updated));
  }

  void _openInvitations(BuildContext context, OpponentRequestModel request) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider.value(
          value: context.read<OpponentMatchBloc>(),
          child: HomeHeaderTheme(
            child: OpponentInvitationsPage(requestId: request.id),
          ),
        ),
      ),
    );
  }

  void _openMatchDetails(BuildContext context, OpponentRequestModel request) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider.value(
          value: context.read<OpponentMatchBloc>(),
          child: HomeHeaderTheme(
            child: OpponentMatchDetailsPage(requestId: request.id),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OpponentMatchBloc, OpponentMatchState>(
      builder: (context, state) {
        final bloc = context.read<OpponentMatchBloc>();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimens.paddingX20,
                AppDimens.paddingX14,
                AppDimens.paddingX20,
                AppDimens.paddingX12,
              ),
              child: Text(
                filter.hint,
                style: FutsalTheme.getTextTheme(
                  context,
                ).bodyTextSmall?.copyWith(color: BookingsColors.muted),
              ),
            ),
            Expanded(
              // One page per section, swipeable left/right. Every page is
              // built from the same state, so a section already fetched is
              // there the moment it is swiped to; one not fetched yet shows
              // its own spinner while [_onPageChanged] triggers its call.
              child: PageView.builder(
                controller: _pageCtrl,
                physics: const BouncingScrollPhysics(),
                itemCount: RequestFilter.values.length,
                onPageChanged: _onPageChanged,
                itemBuilder: (_, int page) => _sectionPage(
                  context,
                  state,
                  bloc,
                  RequestFilter.values[page],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _sectionPage(
    BuildContext context,
    OpponentMatchState state,
    OpponentMatchBloc bloc,
    RequestFilter pageFilter,
  ) {
    final List<OpponentRequestModel> requests = state.requestsFor(
      pageFilter.tab,
    );
    final OpponentRequestTab tab = pageFilter.tab;
    final bool loadingMore = state.isLoadingMore(tab);
    // One trailing slot carries the next-page spinner, so the list itself
    // shows that more is coming rather than ending abruptly.
    final bool hasFooter = loadingMore || state.hasMoreFor(tab);

    return _RequestsTabGate(
      filter: pageFilter,
      state: state,
      child: requests.isEmpty
          ? _EmptyRequests(
              filter: pageFilter,
              onFindMatch: () => widget.onFilter(RequestFilter.open),
            )
          : NotificationListener<ScrollNotification>(
              // Ask for the next page a little before the end, so the rows are
              // usually there by the time the user reaches them.
              onNotification: (ScrollNotification n) {
                if (n.metrics.axis != Axis.vertical) return false;
                if (n.metrics.pixels >= n.metrics.maxScrollExtent - 320) {
                  context.read<OpponentMatchBloc>().add(
                    LoadMoreOpponentRequestsEvent(tab),
                  );
                }
                return false;
              },
              child: LayoutBuilder(
                builder: (BuildContext context, BoxConstraints constraints) {
                  final EdgeInsets padding = EdgeInsets.fromLTRB(
                    // Room for the "Post a match" button to float clear of the
                    // last card.
                    AppDimens.paddingX20,
                    AppDimens.paddingX2,
                    AppDimens.paddingX20,
                    96,
                  );
                  // Phone: one card per row. Tablet / desktop: rows of
                  // [columns] cards, still built lazily row by row.
                  final int columns = OpponentLayout.gridColumns(
                    context,
                    constraints.maxWidth - padding.horizontal,
                    // A request card reads well at phone width: two across
                    // on a tablet, three on desktop.
                    minCardWidth: OpponentLayout.requestCardMinWidth,
                  );
                  final int rows = (requests.length / columns).ceil();
                  Widget card(
                    OpponentRequestModel request,
                  ) => OpponentRequestCard(
                    key: ValueKey(request.id),
                    request: request,
                    settled: pageFilter == RequestFilter.settled,
                    onAccept: () => _openAcceptFlow(context, request),
                    // No chat on Settled or Invitations: those rows carry the
                    // requester as the only user id, and on my own request
                    // that is me — the icon would open a thread with myself.
                    // A settled match is chatted about from View Match
                    // Details, which has the room's conversation id.
                    onMessage:
                        pageFilter != RequestFilter.settled &&
                            pageFilter != RequestFilter.invitations &&
                            _chatPeerId(request) > 0
                        ? () => ChatLauncher.startDirectUser(
                            context,
                            userId: _chatPeerId(request),
                          )
                        : null,
                    onDelete: () =>
                        bloc.add(DeleteOpponentRequestEvent(request)),
                    onInvitations: () => _openInvitations(context, request),
                    onMatchDetails: () => _openMatchDetails(context, request),
                    onComplete: () => onCompleteDraft(request),
                    // The deadline passed on-device: re-fetch so the card
                    // reflects the server's (swept) status.
                    onExpire: () => bloc.add(
                      LoadOpponentRequestsEvent(
                        tab: pageFilter.tab,
                        force: true,
                      ),
                    ),
                  );
                  return ListView.separated(
                    // Each page keeps its own scroll offset while the pager
                    // moves between them.
                    key: PageStorageKey<RequestFilter>(pageFilter),
                    physics: const BouncingScrollPhysics(),
                    padding: padding,
                    itemCount: rows + (hasFooter ? 1 : 0),
                    separatorBuilder: (_, __) => SizedBox(
                      height: columns == 1
                          ? AppDimens.paddingX12
                          : OpponentLayout.gap,
                    ),
                    itemBuilder: (_, int row) {
                      if (row >= rows) {
                        return _LoadMoreFooter(loading: loadingMore);
                      }
                      if (columns == 1) return card(requests[row]);
                      return OpponentGridRow(
                        columns: columns,
                        equalHeight: true,
                        children: <Widget>[
                          for (
                            int i = row * columns;
                            i < requests.length && i < (row + 1) * columns;
                            i++
                          )
                            card(requests[i]),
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

class _LoadMoreFooter extends StatelessWidget {
  const _LoadMoreFooter({required this.loading});

  final bool loading;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppDimens.paddingX16),
    child: Center(
      child: loading
          ? const SizedBox(
              width: AppDimens.sizeX20,
              height: AppDimens.sizeX20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: LightColor.secondaryColor,
              ),
            )
          : const SizedBox(height: AppDimens.sizeX20),
    ),
  );
}

class _RequestsTabGate extends StatelessWidget {
  const _RequestsTabGate({
    required this.filter,
    required this.state,
    required this.child,
  });

  final RequestFilter filter;
  final OpponentMatchState state;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tab = filter.tab;
    if (state.requestsFor(tab).isNotEmpty) return child;

    // `initial` means the fetch was just dispatched by opening this section —
    // spin rather than flash the empty state.
    final status = state.statusFor(tab);
    if (status == OpponentMatchStatus.loading ||
        status == OpponentMatchStatus.initial) {
      return const Center(
        child: CircularProgressIndicator(color: LightColor.secondaryColor),
      );
    }
    if (status == OpponentMatchStatus.failure) {
      return _MyRequestsError(
        message:
            state.errorFor(tab) ?? StringConstants.couldNotLoadTheseRequests,
        onRetry: () => context.read<OpponentMatchBloc>().add(
          LoadOpponentRequestsEvent(tab: tab, force: true),
        ),
      );
    }
    return child;
  }
}

class _MyRequestsError extends StatelessWidget {
  const _MyRequestsError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);
    return Center(
      child: Padding(
        padding: AppUtils().getPadding(all: AppDimens.paddingX32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off_rounded,
              size: 40,
              color: BookingsColors.muted,
            ),
            const SizedBox(height: AppDimens.paddingX14),
            Text(
              message,
              textAlign: TextAlign.center,
              style: textTheme.bodyTextMedium?.copyWith(
                color: BookingsColors.muted,
              ),
            ),
            const SizedBox(height: AppDimens.paddingX18),
            CustomButton(
              text: StringConstants.retry,
              icon: Icons.refresh_rounded,
              onPressed: onRetry,
            ),
          ],
        ),
      ),
    );
  }
}

class OpponentRequestCard extends StatefulWidget {
  const OpponentRequestCard({
    super.key,
    required this.request,
    required this.settled,
    required this.onAccept,
    required this.onDelete,
    required this.onExpire,
    required this.onInvitations,
    required this.onMatchDetails,
    required this.onComplete,
    this.onMessage,
  });

  final OpponentRequestModel request;

  final bool settled;

  final VoidCallback onAccept;
  final VoidCallback onDelete;
  final VoidCallback onExpire;

  final VoidCallback onInvitations;

  final VoidCallback onMatchDetails;

  final VoidCallback onComplete;

  final VoidCallback? onMessage;

  @override
  State<OpponentRequestCard> createState() => _OpponentRequestCardState();
}

class _OpponentRequestCardState extends State<OpponentRequestCard> {
  Timer? _ticker;
  Duration _remaining = Duration.zero;

  DateTime? _target;

  DateTime? get _deadline =>
      widget.request.acceptDeadline ??
      widget.request.createdAt?.add(kAcceptWindow);

  bool get _hasCountdown =>
      widget.request.status == RequestStatus.fresh &&
      !widget.request.hasAcceptWindowClosed &&
      (widget.request.acceptRemaining != null || _deadline != null);

  @override
  void initState() {
    super.initState();
    _recompute(initial: true);
  }

  @override
  void didUpdateWidget(covariant OpponentRequestCard old) {
    super.didUpdateWidget(old);
    if (old.request.status != widget.request.status ||
        old.request.acceptDeadline != widget.request.acceptDeadline ||
        old.request.acceptRemaining != widget.request.acceptRemaining ||
        old.request.acceptExpired != widget.request.acceptExpired ||
        old.request.createdAt != widget.request.createdAt) {
      _ticker?.cancel();
      _ticker = null;
      _target = null;
      _recompute(initial: true);
    }
  }

  void _recompute({bool initial = false}) {
    if (!_hasCountdown) {
      _target = null;
      if (_remaining != Duration.zero) {
        setState(() => _remaining = Duration.zero);
      }
      return;
    }
    // The timestamp is the countdown: every tick re-measures it against now.
    // A payload with seconds but no timestamp is anchored once instead
    // (didUpdateWidget clears it), so those seconds keep falling too.
    _target =
        _deadline ??
        (_target ??
            (widget.request.acceptRemaining == null
                ? null
                : DateTime.now().add(widget.request.acceptRemaining!)));
    final DateTime? target = _target;
    if (target == null) return;
    final remaining = target.difference(DateTime.now());
    if (remaining.inSeconds <= 0) {
      _ticker?.cancel();
      _ticker = null;
      if (mounted) setState(() => _remaining = Duration.zero);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onExpire();
      });
      return;
    }
    if (initial) {
      _remaining = remaining;
      _ticker ??= Timer.periodic(
        const Duration(seconds: 1),
        (_) => _recompute(),
      );
    } else if (mounted) {
      setState(() => _remaining = remaining);
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  String _invitationsLabel(OpponentRequestModel request) {
    final int count = request.invitationCount;
    return count == 0
        ? StringConstants.awaitingInvitations
        : StringConstants.teamsWantToPlayPickOne(count);
  }

  String _draftProgressLabel(OpponentRequestModel request) {
    final String next = switch (request.mainStep) {
      <= 1 => StringConstants.matchDetailsLower,
      2 => StringConstants.theVenue,
      _ => StringConstants.theCostSplit,
    };
    return StringConstants.draftNotPublishedFinishStep(next);
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final bool confirmed = await showDeleteDialog(
      context: context,
      title: StringConstants.removeRequest,
      message: StringConstants.removeRequestConfirmation(widget.request.team),
      confirmText: StringConstants.remove,
    );
    if (confirmed) widget.onDelete();
  }

  static String _priceText(
    OpponentRequestModel request, {
    required bool isDraft,
  }) {
    final String total = OpponentFmt.npr(request.totalFee);

    if (isDraft) {
      // Nothing is split until the request is published, so a draft only ever
      // shows the court fee its venue step captured (if it got that far).
      return request.totalFee > 0
          ? StringConstants.courtFeeSplitNotSetYet(total)
          : StringConstants.courtFeeNotSetYetMessage;
    }

    if (request.isResultCost) {
      final int? loser = request.resolvedLoserAmount;
      if (loser == null) {
        // The rule is set but the server has not quantified the sides yet.
        return request.totalFee > 0
            ? StringConstants.loserPaysTotal(total)
            : StringConstants.decidedByMatchResult;
      }
      return StringConstants.loserPaysOfTotal(OpponentFmt.npr(loser), total);
    }

    if (request.myPct == null) {
      return StringConstants.ifLoserTotal(
        OpponentFmt.npr(request.yourShare),
        total,
      );
    }
    return StringConstants.youPayOfTotal(
      OpponentFmt.npr(request.yourShare),
      total,
    );
  }

  /// "Today · 6:00 PM – 7:00 PM", said once.
  static String _whenText(OpponentRequestModel request) {
    if (request.slot.isNotEmpty) {
      return '${OpponentFmt.friendlyDate(request.dateTime)} · ${request.slot}';
    }
    return request.status.isDraft
        ? StringConstants.kickOffTimeNotSetYet
        : OpponentFmt.friendlyDateTime(request.dateTime);
  }

  /// A confirmed match names both teams; anything else names who posted it.
  static String _titleText(OpponentRequestModel request) {
    if (!request.isMatchConfirmed) return request.team;
    final String opponent =
        request.selectedInvitation?.teamName.trim().isNotEmpty == true
        ? request.selectedInvitation!.teamName.trim()
        : request.acceptedByTeamName;
    return opponent.isEmpty
        ? request.team
        : '${request.team} ${StringConstants.versusAbbr.toLowerCase()} '
              '$opponent';
  }

  /// The single next thing to do, or a line saying what is being waited for.
  Widget _footer(BuildContext context, OpponentRequestModel request) {
    final bool mine = _isMine(request);
    Widget row(Widget primary) => Row(
      children: <Widget>[
        Expanded(child: primary),
        const SizedBox(width: AppDimens.paddingX8),
        _DeleteButton(onTap: () => _confirmDelete(context)),
      ],
    );

    if (request.status.isDraft) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _FooterNote(label: _draftProgressLabel(request)),
          const SizedBox(height: AppDimens.paddingX8),
          row(
            _ActionButton(
              label: StringConstants.finishAndPost,
              onTap: widget.onComplete,
            ),
          ),
        ],
      );
    }
    if (request.status.isAwaitingApproval) {
      return row(
        _FooterNote(label: StringConstants.submittedWaitingForApproval),
      );
    }
    // Both teams open the same confirmed-match view (fixture, venue, chat).
    if (widget.settled || request.isMatchConfirmed) {
      return _ActionButton(
        label: StringConstants.viewMatchDetailsTitle,
        onTap: widget.onMatchDetails,
      );
    }
    if (request.status == RequestStatus.expired) {
      return _FooterNote(label: StringConstants.closedAcceptWindowExpired);
    }
    if (request.status == RequestStatus.invitationSent) {
      return mine
          ? _ActionButton(
              label: _invitationsLabel(request),
              onTap: widget.onInvitations,
            )
          : _FooterNote(label: StringConstants.acceptanceSentWaitingForPick);
    }
    // There is no decline: a match the user does not want is left alone, and
    // its countdown closes it.
    if (request.status.isOpen) {
      return _ActionButton(
        label: StringConstants.acceptRequestTitle,
        onTap: widget.onAccept,
      );
    }
    if (request.status == RequestStatus.sent) {
      return row(
        _ActionButton(
          label: _invitationsLabel(request),
          quiet: request.invitationCount == 0,
          onTap: widget.onInvitations,
        ),
      );
    }
    return _FooterNote(label: request.status.label);
  }

  @override
  Widget build(BuildContext context) {
    final request = widget.request;
    final bool mine = _isMine(request);
    final showCountdown = _hasCountdown && _remaining.inSeconds > 0;
    final bool canJoin = !mine && request.status.isOpen;

    return Material(
      color: BookingsColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimens.radiusX14),
        side: BorderSide(color: BookingsColors.cardBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        // The card does what its button does.
        onTap: request.isMatchConfirmed
            ? widget.onMatchDetails
            : request.status.isDraft
            ? widget.onComplete
            : request.status.isAwaitingApproval
            ? null
            : mine
            ? widget.onInvitations
            : canJoin
            ? widget.onAccept
            : null,
        onLongPress: () => _confirmDelete(context),
        child: Padding(
          padding: const EdgeInsets.all(17),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            // A grid row stretches its cards to the tallest one; the actions
            // then stay on the bottom edge, level across the row. A lone
            // card (phone) has no spare height, so nothing moves.
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              _titleText(request),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: bookingsText(
                                context,
                                size: 17,
                                color: BookingsColors.ink,
                                weight: FontWeight.w600,
                                height: 1.3,
                              ),
                            ),
                            if (request.summary.isNotEmpty) ...<Widget>[
                              const SizedBox(height: 2),
                              Text(
                                request.summary,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: bookingsText(
                                  context,
                                  size: 14,
                                  color: BookingsColors.muted,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      // The section already says where another team's match
                      // stands; only my own posts differ from one another.
                      if (mine && !widget.settled) ...<Widget>[
                        const SizedBox(width: 10),
                        Padding(
                          padding: const EdgeInsets.only(top: 3),
                          child: OpponentStatusBadge(status: request.status),
                        ),
                      ],
                      if (widget.onMessage != null) ...<Widget>[
                        const SizedBox(width: 8),
                        _MessageIconButton(onTap: widget.onMessage!),
                      ],
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    _whenText(request),
                    style: bookingsText(
                      context,
                      size: 15,
                      color: BookingsColors.ink,
                      weight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    request.venue.isNotEmpty
                        ? request.venue
                        : StringConstants.venueNotChosenYet,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: bookingsText(
                      context,
                      size: 14,
                      color: BookingsColors.muted,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Divider(height: 1, color: BookingsColors.divider),
                  const SizedBox(height: 12),
                  Text(
                    _priceText(request, isDraft: request.status.isDraft),
                    style: bookingsText(
                      context,
                      size: 14,
                      color: BookingsColors.ink,
                      weight: FontWeight.w500,
                    ),
                  ),
                  if (showCountdown) ...<Widget>[
                    const SizedBox(height: 2),
                    Text(
                      '${StringConstants.acceptWithin} '
                      '${OpponentFmt.countdown(_remaining)}',
                      style:
                          bookingsText(
                            context,
                            size: 14,
                            color: _remaining.inMinutes < 5
                                ? LightColor.redColor
                                : BookingsColors.muted,
                          ).copyWith(
                            fontFeatures: const <FontFeature>[
                              FontFeature.tabularFigures(),
                            ],
                          ),
                    ),
                  ],
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: _footer(context, request),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FooterNote extends StatelessWidget {
  const _FooterNote({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Text(
    label,
    style: FutsalTheme.getTextTheme(
      context,
    ).bodyTextSmall?.copyWith(color: BookingsColors.muted, height: 1.35),
  );
}

class _MessageIconButton extends StatelessWidget {
  const _MessageIconButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onTap,
    tooltip: StringConstants.chat,
    padding: EdgeInsets.zero,
    alignment: Alignment.topRight,
    constraints: const BoxConstraints.tightFor(width: 44, height: 44),
    icon: const Icon(
      Icons.chat_bubble_outline_rounded,
      size: AppDimens.sizeX20,
      color: LightColor.secondaryColor,
    ),
  );
}

class _DeleteButton extends StatelessWidget {
  const _DeleteButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onTap,
    tooltip: StringConstants.delete,
    icon: Icon(
      Icons.delete_outline_rounded,
      size: 22,
      color: BookingsColors.muted,
    ),
  );
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.onTap,
    this.quiet = false,
  });

  final String label;
  final VoidCallback onTap;

  /// Nothing to act on yet: outlined instead of filled.
  final bool quiet;

  @override
  Widget build(BuildContext context) =>
      OpponentButton(label: label, onTap: onTap, outlined: quiet);
}

class _EmptyRequests extends StatelessWidget {
  const _EmptyRequests({required this.filter, required this.onFindMatch});

  final RequestFilter filter;
  final VoidCallback onFindMatch;

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);
    final (title, body) = switch (filter) {
      RequestFilter.open => (
        StringConstants.nothingToActOn,
        StringConstants.openRequestsWillAppearHere,
      ),
      RequestFilter.mine => (
        StringConstants.noRequestsSent,
        StringConstants.noRequestsSentMessage,
      ),
      RequestFilter.invitations => (
        StringConstants.noInvitationsYet,
        StringConstants.noInvitationsYetMessage,
      ),
      RequestFilter.settled => (
        StringConstants.noSettledRequests,
        StringConstants.noSettledRequestsMessage,
      ),
    };

    return Center(
      child: Padding(
        padding: AppUtils().getPadding(all: AppDimens.paddingX32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              style: bookingsText(
                context,
                size: 17,
                color: BookingsColors.ink,
                weight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppDimens.paddingX6),
            Text(
              body,
              textAlign: TextAlign.center,
              style: textTheme.bodyTextSmall?.copyWith(
                color: BookingsColors.muted,
              ),
            ),
            // "Post a match" already floats over every section; these two also
            // need a way to the matches that can be joined.
            if (filter == RequestFilter.invitations ||
                filter == RequestFilter.settled) ...<Widget>[
              const SizedBox(height: AppDimens.paddingX18),
              SizedBox(
                width: 220,
                child: _ActionButton(
                  label: StringConstants.seeOpenMatches,
                  quiet: true,
                  onTap: onFindMatch,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
