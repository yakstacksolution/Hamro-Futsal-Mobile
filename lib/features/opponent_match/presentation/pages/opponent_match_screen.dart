import 'package:flutter/material.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/bookings_phone_style.dart';
import 'package:hamro_futsal/core/utils/responsive.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/widgets/opponent_common.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hamro_futsal/core/theme/app_colors.dart';
import 'package:hamro_futsal/core/theme/futsal_theme.dart';
import 'package:hamro_futsal/core/utils/app_utils.dart';
import 'package:hamro_futsal/core/utils/dimens.dart';
import 'package:hamro_futsal/core/widgets/custom_app_bar.dart';
import 'package:hamro_futsal/core/widgets/custom_button.dart';
import 'package:hamro_futsal/core/widgets/custom_confirm_dialog.dart';
import 'package:hamro_futsal/features/dashboard/presentation/widgets/home_header_style.dart';
import 'package:hamro_futsal/features/opponent_match/data/repositories/opponent_match_repository_impl.dart';
import 'package:hamro_futsal/features/opponent_match/data/repositories/preview_individual_game_repository.dart';
import 'package:hamro_futsal/features/opponent_match/domain/repository/individual_game_repository.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/bloc/individual_games_cubit/individual_games_cubit.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/widgets/individual_games_view.dart';
import 'package:hamro_futsal/features/opponent_match/data/model/opponent_match_model.dart';
import 'package:hamro_futsal/features/opponent_match/domain/usecase/opponent_match_usecase.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/bloc/opponent_match_bloc/opponent_match_bloc.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/pages/create_opponent_request_page.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/pages/individual_coming_soon_page.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/widgets/opponent_requests_view.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/widgets/opponent_sheets.dart';
import 'package:hamro_futsal/features/opponent_match/presentation/widgets/opponent_teams_view.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';

class OpponentMatchScreen extends StatelessWidget {
  const OpponentMatchScreen({super.key, this.bloc, this.individualGames});

  @visibleForTesting
  final OpponentMatchBloc? bloc;

  /// Where individual games come from; the samples until there is a server.
  /// Given one, the section is on whatever [kIndividualGamesEnabled] says.
  @visibleForTesting
  final IndividualGameRepository? individualGames;

  bool get _gamesOn => kIndividualGamesEnabled || individualGames != null;

  @override
  Widget build(BuildContext context) => HomeHeaderTheme(
    child: !_gamesOn
        ? _teamScope()
        : BlocProvider<IndividualGamesCubit>(
            create: (_) => IndividualGamesCubit(
              individualGames ?? PreviewIndividualGameRepository.instance,
            )..load(),
            child: _teamScope(),
          ),
  );

  Widget _teamScope() {
    final OpponentMatchBloc? injected = bloc;
    if (injected != null) {
      return BlocProvider<OpponentMatchBloc>.value(
        value: injected,
        child: _OpponentMatchView(gamesOn: _gamesOn),
      );
    }
    return BlocProvider(
      create: (_) =>
          OpponentMatchBloc(OpponentMatchUseCase(OpponentMatchRepositoryImpl()))
            ..add(const LoadTeamsEvent())
            ..add(const LoadVenuesEvent())
            ..add(const LoadPositionsEvent())
            ..add(const LoadOpponentLevelsEvent())
            ..add(const LoadOpponentRequestsEvent()),
      child: _OpponentMatchView(gamesOn: _gamesOn),
    );
  }
}

class _OpponentMatchView extends StatefulWidget {
  const _OpponentMatchView({required this.gamesOn});

  /// Off, the individual tab says the games are coming soon.
  final bool gamesOn;

  @override
  State<_OpponentMatchView> createState() => _OpponentMatchViewState();
}

class _OpponentMatchViewState extends State<_OpponentMatchView>
    with SingleTickerProviderStateMixin {
  // Requests come first — sending one is the primary action (via the FAB);
  // team management lives on its own tab.
  late final TabController _tabCtrl;
  RequestFilter _requestFilter = RequestFilter.open;

  /// Playing alone instead of with a team.
  bool _individual = false;
  bool _showMyGames = false;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this)
      // Rebuild so the subtitle and tab badges track the active tab,
      // including swipes on the TabBarView.
      ..addListener(() {
        if (mounted) setState(() {});
      });
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  void _setFilter(RequestFilter filter, {bool force = false}) {
    setState(() => _requestFilter = filter);
    context.read<OpponentMatchBloc>().add(
      LoadOpponentRequestsEvent(tab: filter.tab, force: force),
    );
  }

  Future<void> _hostGame() async {
    final OpponentMatchBloc bloc = context.read<OpponentMatchBloc>();
    final IndividualGamesCubit games = context.read<IndividualGamesCubit>();
    final bool? posted = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => BlocProvider<OpponentMatchBloc>.value(
          value: bloc,
          child: HomeHeaderTheme(
            child: CreateOpponentRequestPage.individual(games: games),
          ),
        ),
      ),
    );
    if (posted != true || !mounted) return;
    setState(() => _showMyGames = true);
    AppUtils().showSnackBar(
      context,
      MsgType.success,
      StringConstants.soloPosted,
    );
  }

  void _openDraft(OpponentRequestModel draft) =>
      _openCreateRequest(draft: draft);

  Future<void> _openCreateRequest({OpponentRequestModel? draft}) async {
    final bloc = context.read<OpponentMatchBloc>();
    // Sending a request needs a team — steer the user to create one first.
    if (bloc.state.teams.isEmpty) {
      if (bloc.state.teamsStatus == OpponentMatchStatus.loading ||
          bloc.state.teamsStatus == OpponentMatchStatus.initial) {
        _showSnack(StringConstants.teamsStillLoading);
        return;
      }
      final bool create = await showConfirmDialog(
        context: context,
        title: StringConstants.createYourTeamFirst,
        message: StringConstants.youNeedATeamToChallengeOpponents,
        confirmText: StringConstants.createTeam,
        icon: Icons.groups_2_outlined,
      );
      if (!create || !mounted) return;
      _tabCtrl.animateTo(1);
      _openCreateTeamSheet(bloc);
      return;
    }
    final sent = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        // Share the bloc with the new route so the form reads teams/venues
        // and dispatches the send event on the same instance.
        builder: (_) => BlocProvider.value(
          value: bloc,
          child: HomeHeaderTheme(
            child: CreateOpponentRequestPage(draft: draft),
          ),
        ),
      ),
    );
    if (sent != true || !mounted) return;
    // The request I just published lands in "My Requests" as pending — show it
    // there. The publish confirmation itself comes from the server, surfaced by
    // the state listener below, so nothing is announced here.
    _setFilter(RequestFilter.mine, force: true);
    _tabCtrl.animateTo(0);
  }

  void _openCreateTeamSheet(OpponentMatchBloc bloc) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: LightColor.transparentColor,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: CreateTeamSheet(
          onCreate: (name) {
            bloc.add(CreateTeamEvent(name));
            Navigator.pop(ctx);
          },
        ),
      ),
    );
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            msg,
            style: FutsalTheme.getTextTheme(context).bodyTextMedium?.copyWith(
              color: LightColor.inverseTextColor,
              fontWeight: FontWeight.w500,
            ),
          ),
          backgroundColor: LightColor.secondaryColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimens.radiusX12),
          ),
          margin: AppUtils().getMargin(
            horizontal: AppDimens.paddingX16,
            vertical: AppDimens.paddingX12,
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  /// The four request sections, then my teams.
  Widget _sectionTabs(OpponentMatchState state) => OpponentSectionTabs(
    labels: <String>[
      for (final RequestFilter filter in RequestFilter.values) filter.label,
      StringConstants.myTeams,
    ],
    counts: <int>[
      for (final RequestFilter filter in RequestFilter.values)
        state.totalFor(filter.tab),
      state.teams.length,
    ],
    selectedIndex: _tabCtrl.index == 1
        ? RequestFilter.values.length
        : _requestFilter.index,
    onSelected: (int i) {
      if (i == RequestFilter.values.length) {
        _tabCtrl.animateTo(1);
        return;
      }
      _tabCtrl.animateTo(0);
      _setFilter(RequestFilter.values[i]);
    },
  );

  bool get _comingSoon => _individual && !widget.gamesOn;

  bool get _hasMainAction =>
      !_comingSoon && (_individual || _tabCtrl.index == 0);
  VoidCallback get _mainAction => _individual ? _hostGame : _openCreateRequest;
  String get _mainActionLabel => _individual
      ? StringConstants.soloHostGame
      : StringConstants.findAnOpponent;

  Widget _teamBody(OpponentMatchState state) => Column(
    children: <Widget>[
      _sectionTabs(state),
      Expanded(
        child: TabBarView(
          controller: _tabCtrl,
          // The request sections swipe among themselves.
          physics: const NeverScrollableScrollPhysics(),
          children: <Widget>[
            _RequestsTabBody(
              state: state,
              filter: _requestFilter,
              onFilter: _setFilter,
              onCompleteDraft: _openDraft,
            ),
            _TeamsTabBody(state: state),
          ],
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: BookingsColors.page,
      appBar: CustomAppBar(
        title: StringConstants.opponentMatch,
        backgroundColor: BookingsColors.page,
        actions: <Widget>[
          // Nothing to explain about what is not there yet.
          if (!_comingSoon)
            IconButton(
              tooltip: StringConstants.howItWorks,
              icon: Icon(
                Icons.help_outline_rounded,
                size: 22,
                color: BookingsColors.ink,
              ),
              onPressed: () => OpponentHowItWorksSheet.show(
                context,
                individual: _individual,
              ),
            ),
          const SizedBox(width: AppDimens.paddingX4),
        ],
      ),
      // Requests tab only: "Find an Opponent" starts a request, which is not
      // what the Teams tab is for — there the bottom bar below adds a team.
      // Tablet / desktop carry it in the page header instead, inside the
      // content column rather than in the window's corner.
      floatingActionButton: !_hasMainAction || context.isTabletOrWider
          ? null
          : SizedBox(
              height: 48,
              child: FloatingActionButton.extended(
                onPressed: _mainAction,
                backgroundColor: BookingsColors.greenFill,
                foregroundColor: LightColor.inverseTextColor,
                elevation: 2,
                extendedPadding: const EdgeInsets.symmetric(horizontal: 18),
                shape: const StadiumBorder(),
                icon: const Icon(Icons.add_rounded, size: 20),
                label: Text(
                  _mainActionLabel,
                  style: bookingsText(
                    context,
                    size: 14,
                    color: LightColor.inverseTextColor,
                    weight: FontWeight.w600,
                  ),
                ),
              ),
            ),
      bottomNavigationBar: _individual || _tabCtrl.index != 1
          ? null
          : _NewTeamBottomBar(
              onTap: () =>
                  _openCreateTeamSheet(context.read<OpponentMatchBloc>()),
            ),
      body: SafeArea(
        top: false,
        child: BlocConsumer<OpponentMatchBloc, OpponentMatchState>(
          // Surface mutation errors (create team, send request…) and server
          // confirmations (a deleted request) as a top snack, without
          // disturbing the page.
          listenWhen: (prev, curr) =>
              (curr.errorMessage != null &&
                  prev.errorMessage != curr.errorMessage) ||
              (curr.successMessage != null &&
                  prev.successMessage != curr.successMessage),
          listener: (context, state) {
            if (state.successMessage != null) {
              AppUtils().showSnackBar(
                context,
                MsgType.success,
                state.successMessage!,
              );
              // One-shot: clear it so re-entering the screen doesn't repeat it.
              context.read<OpponentMatchBloc>().add(
                const ClearOpponentMessagesEvent(),
              );
              return;
            }
            if (state.errorMessage != null) {
              AppUtils().showSnackBar(
                context,
                MsgType.error,
                state.errorMessage!,
              );
            }
          },
          builder: (context, state) {
            // Phone: full width. Tablet / desktop: one centred column, so the
            // header, tabs, chips and cards share the same edges.
            return Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: OpponentLayout.maxContentWidth(context),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                      child: Row(
                        children: <Widget>[
                          Flexible(
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: context.isTabletOrWider
                                    ? 360
                                    : double.infinity,
                              ),
                              child: BookingsSegmentedChoice(
                                labels: <String>[
                                  StringConstants.matchModeTeam,
                                  StringConstants.matchModeIndividual,
                                ],
                                selectedIndex: _individual ? 1 : 0,
                                onSelected: (int i) =>
                                    setState(() => _individual = i == 1),
                              ),
                            ),
                          ),
                          if (context.isTabletOrWider &&
                              _hasMainAction) ...<Widget>[
                            const Spacer(),
                            SizedBox(
                              width: 180,
                              child: OpponentButton(
                                label: _mainActionLabel,
                                onTap: _mainAction,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Expanded(
                      child: _comingSoon
                          ? IndividualComingSoonPage(
                              onPlayWithTeam: () =>
                                  setState(() => _individual = false),
                            )
                          : _individual
                          ? IndividualGamesView(
                              showMine: _showMyGames,
                              onSection: (bool mine) =>
                                  setState(() => _showMyGames = mine),
                            )
                          : _teamBody(state),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _NewTeamBottomBar extends StatelessWidget {
  const _NewTeamBottomBar({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OpponentMatchBloc, OpponentMatchState>(
      buildWhen: (OpponentMatchState previous, OpponentMatchState current) =>
          previous.teams.isEmpty != current.teams.isEmpty,
      builder: (BuildContext context, OpponentMatchState state) {
        if (state.teams.isEmpty) return const SizedBox.shrink();
        return Container(
          decoration: BoxDecoration(
            color: BookingsColors.surface,
            border: Border(top: BorderSide(color: BookingsColors.cardBorder)),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: AppUtils().getPadding(
                symmetricHorizontal: AppDimens.paddingX20,
                symmetricVertical: AppDimens.paddingX12,
              ),
              // Full width on a phone; a button-sized width, centred, on a
              // tablet or desktop window. heightFactor 1: a bottom bar may be
              // as tall as the screen, and a plain Center filled all of it,
              // covering the team list.
              child: Center(
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: context.isTabletOrWider ? 420 : double.infinity,
                  ),
                  child: CustomButton(
                    text: StringConstants.newTeam,
                    icon: Icons.add_rounded,
                    minHeight: AppDimens.sizeX46,
                    borderRadius: AppDimens.radiusX12,
                    onPressed: onTap,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RequestsTabBody extends StatelessWidget {
  const _RequestsTabBody({
    required this.state,
    required this.filter,
    required this.onFilter,
    required this.onCompleteDraft,
  });

  final OpponentMatchState state;
  final RequestFilter filter;
  final ValueChanged<RequestFilter> onFilter;
  final ValueChanged<OpponentRequestModel> onCompleteDraft;

  @override
  Widget build(BuildContext context) {
    // Per-section loading and errors are handled inside OpponentRequestsView,
    // which knows which tab is selected; only a hard failure of the default
    // section with nothing to show takes over the whole body.
    final tab = filter.tab;
    if (state.statusFor(tab) == OpponentMatchStatus.failure &&
        state.requestsFor(tab).isEmpty &&
        state.errorFor(tab) == null) {
      return _LoadError(
        message:
            state.errorMessage ?? StringConstants.couldNotLoadOpponentRequests,
        onRetry: () => context.read<OpponentMatchBloc>().add(
          LoadOpponentRequestsEvent(tab: tab, force: true),
        ),
      );
    }
    return OpponentRequestsView(
      filter: filter,
      onFilter: onFilter,
      onCompleteDraft: onCompleteDraft,
    );
  }
}

class _TeamsTabBody extends StatelessWidget {
  const _TeamsTabBody({required this.state});

  final OpponentMatchState state;

  @override
  Widget build(BuildContext context) {
    if (state.teamsStatus == OpponentMatchStatus.initial ||
        state.teamsStatus == OpponentMatchStatus.loading) {
      return const Center(
        child: CircularProgressIndicator(color: LightColor.secondaryColor),
      );
    }
    if (state.teamsStatus == OpponentMatchStatus.failure &&
        state.teams.isEmpty) {
      return _LoadError(
        message: state.errorMessage ?? StringConstants.couldNotLoadYourTeams,
        onRetry: () => context.read<OpponentMatchBloc>()
          ..add(const LoadTeamsEvent())
          ..add(const LoadVenuesEvent()),
      );
    }
    return const OpponentTeamsView();
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.message, required this.onRetry});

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
