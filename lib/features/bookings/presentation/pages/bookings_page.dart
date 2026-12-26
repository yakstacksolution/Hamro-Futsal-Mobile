import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hamro_futsal/core/routers/app_router_params.dart';
import 'package:hamro_futsal/core/theme/app_colors.dart';
import 'package:hamro_futsal/core/theme/futsal_theme.dart';
import 'package:hamro_futsal/core/utils/app_utils.dart';
import 'package:hamro_futsal/core/utils/dimens.dart';
import 'package:hamro_futsal/core/utils/responsive.dart';
import 'package:hamro_futsal/features/bookings/data/repositories/booking_repository_impl.dart';
import 'package:hamro_futsal/features/bookings/domain/repository/booking_repository.dart';
import 'package:hamro_futsal/features/bookings/domain/usecase/get_bookings_use_case.dart';
import 'package:hamro_futsal/features/bookings/presentation/bloc/booking_bloc/booking_bloc.dart';
import 'package:hamro_futsal/features/bookings/domain/model/booking_date_filter.dart';
import 'package:hamro_futsal/features/bookings/presentation/utils/booking_search.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/booking_date_filter_widgets.dart';
import 'package:hamro_futsal/features/dashboard/presentation/page/dashboard_screen.dart';
import 'package:hamro_futsal/features/dashboard/presentation/widgets/home_header_style.dart';
import 'package:hamro_futsal/features/dashboard/presentation/widgets/home_search_field.dart';
import 'package:hamro_futsal/features/profile/presentation/profile_bloc/profile_bloc.dart';
import 'package:hamro_futsal/features/public/data/model/public_option_model.dart';
import 'package:hamro_futsal/features/public/data/repositories/public_repository_impl.dart';
import 'package:hamro_futsal/features/public/domain/repository/public_repository.dart';
import 'package:hamro_futsal/features/public/domain/usecase/get_court_options_use_case.dart';
import 'package:hamro_futsal/features/public/presentation/bloc/venue_types/venue_types_cubit.dart';
import 'package:hamro_futsal/features/public/presentation/widgets/venue_type_icon.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/booking_shared_widgets.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/booking_status_page.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/bookings_phone_header.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/bookings_phone_style.dart';

enum _BookingTab { futsal, mine }

class BookingsPage extends StatelessWidget {
  const BookingsPage({super.key, this.repository, this.optionsRepository});

  /// Where the lists come from; the live API unless a test supplies one.
  @visibleForTesting
  final BookingRepository? repository;

  /// Where the vendor's venue types come from, likewise.
  @visibleForTesting
  final PublicRepository? optionsRepository;

  static final ValueNotifier<BookingListKind?> requestedList =
      ValueNotifier<BookingListKind?>(null);

  @override
  Widget build(BuildContext context) {
    final ProfileState profileState = context.watch<ProfileBloc>().state;
    final String role =
        profileState.profile?.data.role.trim().toLowerCase() ?? '';

    if (role.isEmpty) {
      // Which list to show depends on the account role, so the page waits for
      // the profile. If that fetch failed — or came back without a role —
      // there is nothing left to wait for, so show the error with a retry
      // instead of spinning forever.
      final bool fetchFailed = profileState.status == ProfileStatus.failure;
      final bool roleMissing = profileState.profile != null;
      if (fetchFailed || roleMissing) {
        return BookingErrorView(
          message: fetchFailed
              ? (profileState.errorMessage ??
                    StringConstants.couldNotLoadAccountForBookings)
              : StringConstants.accountRoleMissingForBookings,
          onRetry: () =>
              context.read<ProfileBloc>().add(const FetchProfileEvent()),
        );
      }
      return const Center(
        child: CircularProgressIndicator(color: LightColor.secondaryColor),
      );
    }
    // Anyone but a vendor is a player, as on the home and profile pages: only
    // their own bookings, with no lists to switch between.
    final bool isCandidate = role != 'vendor';

    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<BookingBloc>(
          create: (_) =>
              BookingBloc(
                GetBookingsUseCase(repository ?? BookingRepositoryImpl()),
              )..add(
                isCandidate
                    ? const FetchMyBookingsEvent()
                    : const FetchFutsalBookingsEvent(),
              ),
        ),
        // Players have no venues, so theirs is never loaded.
        BlocProvider<VenueTypesCubit>(
          create: (_) {
            final VenueTypesCubit cubit = VenueTypesCubit.mine(
              GetCourtOptionsUseCase(
                optionsRepository ?? PublicRepositoryImpl(),
              ),
            );
            if (!isCandidate) cubit.load();
            return cubit;
          },
        ),
      ],
      child: _BookingsView(isCandidate: isCandidate),
    );
  }
}

class _BookingsView extends StatefulWidget {
  const _BookingsView({required this.isCandidate});

  final bool isCandidate;

  @override
  State<_BookingsView> createState() => _BookingsViewState();
}

class _BookingsViewState extends State<_BookingsView>
    with SingleTickerProviderStateMixin {
  _BookingTab _activeTab = _BookingTab.futsal;
  // A TabController keeps the bar and the view in lock-step: tapping a tab and
  // swiping both drive the same index, so the underline, filters, date control
  // and the walk-in FAB switch with the gesture instead of after it settles.
  late final TabController _tabController;
  // One page per status, per list. The pager and the chips are two views of
  // the same selection: tapping a chip animates the pager, swiping the pager
  // selects the chip.
  // Held in notifiers rather than in setState fields: a page change concerns
  // only the chip strip, and rebuilding the whole screen for it (tab bar,
  // search box, both pagers and every page inside them) is what made the swipe
  // stutter.
  final ValueNotifier<BookingStatusFilter> _futsalFilterVN =
      ValueNotifier<BookingStatusFilter>(BookingStatusFilter.all);
  final ValueNotifier<BookingStatusFilter> _myFilterVN =
      ValueNotifier<BookingStatusFilter>(BookingStatusFilter.all);
  late final PageController _futsalPageCtrl = PageController();
  late final PageController _myPageCtrl = PageController();

  /// How long typing must rest before the server is asked.
  static const Duration _searchAfter = Duration(seconds: 3);

  /// What is here already narrows sooner than that.
  static const Duration _narrowAfter = Duration(milliseconds: 300);
  Timer? _searchDebounce;
  Timer? _narrowDebounce;
  // Nearest first: what is played next is what vendors and players look for
  // when they open the list.
  BookingDateOrder _dateOrder = BookingDateOrder.descending;

  // A date filter per list. One value covers day, month and range — see
  // [BookingDateFilter] — so there is no mode flag to fall out of step with
  // the dates it applies to.
  //
  // The two lists keep separate filters because they answer different
  // questions: a vendor works through the venue's day, a player looks back
  // over their own bookings. The order is shared — it is how a list is read,
  // not what it holds.
  BookingDateFilter _futsalDateFilter = const BookingDateFilter.all();
  BookingDateFilter _myDateFilter = const BookingDateFilter.all();
  final TextEditingController _futsalSearchController = TextEditingController();
  final TextEditingController _mySearchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();

  static const List<BookingStatusFilter> _visibleFilters = kBookingStatusTabs;

  static String _filterLabel(BookingStatusFilter filter) => switch (filter) {
    BookingStatusFilter.all => StringConstants.all,
    BookingStatusFilter.pending => StringConstants.pending,
    BookingStatusFilter.confirmed => StringConstants.confirmed,
    BookingStatusFilter.completed => StringConstants.completed,
    BookingStatusFilter.cancelled => StringConstants.cancelled,
    BookingStatusFilter.rejected => StringConstants.rejected,
  };

  ValueNotifier<BookingStatusFilter> get _activeFilterVN =>
      _showsMyBookings ? _myFilterVN : _futsalFilterVN;

  TextEditingController get _activeSearchController =>
      _showsMyBookings ? _mySearchController : _futsalSearchController;

  BookingListKind get _activeKind =>
      _showsMyBookings ? BookingListKind.mine : BookingListKind.futsal;

  bool get _showsMyBookings =>
      widget.isCandidate || _activeTab == _BookingTab.mine;

  BookingDateFilter get _activeDateFilter =>
      _showsMyBookings ? _myDateFilter : _futsalDateFilter;

  void _setActiveDateFilter(
    BookingDateFilter filter, {
    BookingDateOrder? order,
  }) {
    final BookingDateOrder nextOrder = order ?? _dateOrder;
    setState(() {
      _dateOrder = nextOrder;
      if (_showsMyBookings) {
        _myDateFilter = filter;
      } else {
        _futsalDateFilter = filter;
      }
    });
    // The window and the order are the server's filters now, so the list has
    // to be asked again rather than re-sifted on the device. The bloc drops
    // the cached statuses and starts the visible one from page 1.
    final BookingBloc bloc = context.read<BookingBloc>();
    if (_showsMyBookings) {
      bloc.add(
        ApplyMyBookingsFiltersEvent(dateFilter: filter, order: nextOrder),
      );
    } else {
      bloc.add(
        ApplyFutsalBookingsFiltersEvent(
          dateFilter: filter,
          order: nextOrder,
          venueTypeId: bloc.state.futsalVenueTypeId,
        ),
      );
    }
  }

  void _onVenueTypeSelected(int? venueTypeId) {
    context.read<BookingBloc>().add(
      ApplyFutsalBookingsFiltersEvent(
        dateFilter: _futsalDateFilter,
        order: _dateOrder,
        venueTypeId: venueTypeId,
      ),
    );
  }

  /// With a single type there is nothing to choose between.
  static bool _offersVenueTypes(VenueTypesState state) =>
      state.types.length > 1;

  /// A type the vendor no longer has must not keep filtering unseen.
  void _onVenueTypesChanged(BuildContext context, VenueTypesState state) {
    if (state.status != VenueTypesStatus.success) return;
    final int? selected = context.read<BookingBloc>().state.futsalVenueTypeId;
    if (selected == null) return;
    final bool stillOffered =
        _offersVenueTypes(state) &&
        state.types.any((PublicOptionModel t) => t.idAsInt == selected);
    if (!stillOffered) _onVenueTypeSelected(null);
  }

  ValueNotifier<BookingStatusFilter> _filterVNFor(BookingListKind kind) =>
      kind == BookingListKind.mine ? _myFilterVN : _futsalFilterVN;

  int _visibleFilterIndex(BookingStatusFilter filter) {
    final int index = _visibleFilters.indexOf(filter);
    return index < 0 ? 0 : index;
  }

  PageController _pageCtrlFor(BookingListKind kind) =>
      kind == BookingListKind.mine ? _myPageCtrl : _futsalPageCtrl;

  bool _kindIsVisible(BookingListKind kind) =>
      widget.isCandidate ? kind == BookingListKind.mine : kind == _activeKind;

  @override
  void initState() {
    super.initState();
    if (widget.isCandidate) _activeTab = _BookingTab.mine;
    // A notification tapped while the page was not built yet decides which
    // tab it opens on, so the request is consumed before the controller is
    // created rather than animated away afterwards.
    final _BookingTab? requested = _takeRequestedTab();
    if (requested != null) _activeTab = requested;
    _tabController = TabController(
      length: _BookingTab.values.length,
      initialIndex: _activeTab.index,
      vsync: this,
    )..addListener(_handleTabChanged);

    // Tabs stay alive inside the dashboard's IndexedStack, so re-fetch the
    // latest bookings automatically whenever this tab becomes visible again
    // (also recovers from a fetch that failed while offline).
    DashboardScreen.selectedNavIndex.addListener(_refreshOnTabVisible);
    BookingsPage.requestedList.addListener(_applyRequestedList);
    WidgetsBinding.instance.addPostFrameCallback((_) => _refreshCurrentTab());
  }

  void _onDecision(BuildContext context, BookingState state) {
    final BookingDecision decision = state.decision!;
    final String? error = decision.error;
    AppUtils().showSnackBar(
      context,
      error == null ? MsgType.success : MsgType.error,
      error ??
          (decision.accepted
              ? StringConstants.bookingAcceptedSuccessfully
              : StringConstants.bookingRejectedSuccessfully),
    );
    // Also after a failure: the booking may have changed in the meantime.
    context.read<BookingBloc>().add(
      FetchFutsalBookingsEvent(filter: _futsalFilterVN.value, force: true),
    );
  }

  _BookingTab? _takeRequestedTab() {
    final BookingListKind? requested = BookingsPage.requestedList.value;
    if (requested == null) return null;
    BookingsPage.requestedList.value = null;
    if (widget.isCandidate) return null;
    return requested == BookingListKind.mine
        ? _BookingTab.mine
        : _BookingTab.futsal;
  }

  void _applyRequestedList() {
    final _BookingTab? tab = _takeRequestedTab();
    if (tab == null || !mounted) return;
    // Opened for a booking that was just made or changed.
    _reload(mine: tab == _BookingTab.mine);
    if (tab != _activeTab) _tabController.animateTo(tab.index);
  }

  @override
  void dispose() {
    DashboardScreen.selectedNavIndex.removeListener(_refreshOnTabVisible);
    BookingsPage.requestedList.removeListener(_applyRequestedList);
    _tabController
      ..removeListener(_handleTabChanged)
      ..dispose();
    _futsalSearchController.dispose();
    _mySearchController.dispose();
    _searchFocus.dispose();
    _searchDebounce?.cancel();
    _narrowDebounce?.cancel();
    _myFilterVN.dispose();
    _futsalFilterVN.dispose();
    _futsalPageCtrl.dispose();
    _myPageCtrl.dispose();
    super.dispose();
  }

  void _refreshOnTabVisible() {
    if (!mounted || DashboardScreen.selectedNavIndex.value != 1) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || DashboardScreen.selectedNavIndex.value != 1) return;
      _refreshCurrentTab();
      // A venue added since may have brought a new type.
      if (!widget.isCandidate) context.read<VenueTypesCubit>().load();
    });
  }

  /// Shows the list on screen, read again if that was a while ago.
  void _refreshCurrentTab() {
    if (!mounted) return;
    context.read<BookingBloc>().add(
      _showsMyBookings
          ? FetchMyBookingsEvent.select(_myFilterVN.value)
          : FetchFutsalBookingsEvent.select(_futsalFilterVN.value),
    );
  }

  /// Reads the list again whatever is known: something new is in it.
  void _reload({required bool mine}) =>
      context.read<BookingBloc>().add(ReloadBookingsEvent(mine: mine));

  void _handleTabChanged() {
    if (widget.isCandidate) return;
    final _BookingTab tab = _BookingTab.values[_tabController.index];
    if (tab == _activeTab) return;

    // Typed just before switching: it belongs to the list being left.
    if (_searchDebounce?.isActive ?? false) _applySearch();
    setState(() => _activeTab = tab);

    _refreshCurrentTab();
  }

  void _onFilterSelected(BookingStatusFilter filter) {
    final BookingListKind kind = _activeKind;
    final ValueNotifier<BookingStatusFilter> filterVN = _filterVNFor(kind);
    final int target = _visibleFilterIndex(filter);
    if (filterVN.value == filter) {
      if (filter == BookingStatusFilter.all) _clearNarrowingFilters();
      return;
    }
    final PageController controller = _pageCtrlFor(kind);
    if (!controller.hasClients) {
      _onStatusPageChanged(kind, target);
      return;
    }
    final int current = (controller.page ?? controller.initialPage.toDouble())
        .round();
    if ((target - current).abs() > 1) {
      controller.jumpToPage(target);
    } else {
      controller.animateToPage(
        target,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _onStatusPageChanged(BookingListKind kind, int index) {
    final BookingStatusFilter filter = _visibleFilters[index];
    final ValueNotifier<BookingStatusFilter> filterVN = _filterVNFor(kind);
    if (filter == filterVN.value) return;

    filterVN.value = filter;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final BookingBloc bloc = context.read<BookingBloc>();
      if (kind == BookingListKind.mine) {
        bloc.add(FetchMyBookingsEvent.select(filter));
      } else {
        bloc.add(FetchFutsalBookingsEvent.select(filter));
      }
    });
    // The search stays from tab to tab; only the date window ends on All.
    if (filter == BookingStatusFilter.all &&
        _kindIsVisible(kind) &&
        _activeDateFilter.isActive) {
      _setActiveDateFilter(const BookingDateFilter.all());
    }
  }

  void _clearNarrowingFilters() {
    _clearSearch();
    if (_activeDateFilter.isActive) {
      _setActiveDateFilter(const BookingDateFilter.all());
    }
  }

  void _onSearchChanged(String text) {
    _searchDebounce?.cancel();
    _narrowDebounce?.cancel();
    if (text.trim().isEmpty) {
      _applySearch();
      return;
    }
    _narrowDebounce = Timer(_narrowAfter, () {
      if (mounted) setState(() {});
    });
    _searchDebounce = Timer(_searchAfter, () {
      if (mounted) _applySearch();
    });
  }

  /// Asks the server now: typing has rested, or Search was pressed.
  void _applySearch() {
    _searchDebounce?.cancel();
    _narrowDebounce?.cancel();
    setState(() {});
    context.read<BookingBloc>().add(
      SearchBookingsEvent(
        mine: _showsMyBookings,
        query: _activeSearchController.text,
      ),
    );
  }

  Future<void> _openDateFilter() async {
    final BookingDateFilterResult? result = await showBookingDateFilterSheet(
      context,
      current: _activeDateFilter,
      currentOrder: _dateOrder,
    );
    if (result == null || !mounted) return;
    _setActiveDateFilter(result.filter, order: result.order);
  }

  void _stepActiveDate(int steps) =>
      _setActiveDateFilter(_activeDateFilter.stepped(steps));

  void _clearActiveDateFilter() =>
      _setActiveDateFilter(const BookingDateFilter.all());

  void _clearSearch() {
    if (_activeSearchController.text.isEmpty) return;
    _activeSearchController.clear();
    _applySearch();
  }

  Future<void> _openManualBooking() async {
    final bool? created = await context.pushNamed<bool>(
      AppRouterParams.manualBooking.name,
    );
    if (created != true || !mounted) return;
    _reload(mine: false);
  }

  @override
  Widget build(BuildContext context) =>
      BlocListener<VenueTypesCubit, VenueTypesState>(
        listener: _onVenueTypesChanged,
        child: BlocListener<BookingBloc, BookingState>(
          listenWhen: (BookingState p, BookingState c) =>
              c.decision != null && p.decision != c.decision,
          listener: _onDecision,
          child: _buildPage(context),
        ),
      );

  Widget _buildPage(BuildContext context) {
    if (!context.isTabletOrWider) return _buildPhone(context);
    if (!widget.isCandidate && _activeTab == _BookingTab.futsal) {
      return Stack(
        children: <Widget>[
          _buildWideBody(context),
          Positioned(
            right: AppDimens.paddingX16,

            bottom: manualBookingFabBottomInset(context),
            child: SizedBox(
              height: kManualBookingFabHeight,
              child: FloatingActionButton.extended(
                key: const Key('manual-booking-fab'),
                heroTag: 'manual-booking-fab',
                onPressed: _openManualBooking,
                backgroundColor: LightColor.secondaryColor,
                foregroundColor: LightColor.inverseTextColor,
                elevation: 0,
                extendedPadding: const EdgeInsets.symmetric(horizontal: 16),
                shape: const StadiumBorder(),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: Text(
                  StringConstants.manualBooking,
                  style: FutsalTheme.getTextTheme(context).bodyTextSmall
                      ?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: LightColor.inverseTextColor,
                      ),
                ),
              ),
            ),
          ),
        ],
      );
    }
    return _buildWideBody(context);
  }

  Widget _buildPhone(BuildContext context) {
    // The home page's typeface, so the two read as one app.
    return HomeHeaderTheme(
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: ColoredBox(
              color: BookingsColors.page,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  ColoredBox(
                    color: BookingsColors.surface,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            kBookingsMargin,
                            AppDimens.paddingX12,
                            kBookingsMargin,
                            9,
                          ),
                          child: Column(
                            children: <Widget>[
                              const BookingsTitleRow(),
                              const SizedBox(height: AppDimens.paddingX12),
                              if (!widget.isCandidate) ...<Widget>[
                                BookingsListSwitch(
                                  controller: _tabController,
                                  labels: <String>[
                                    StringConstants.venueBookings,
                                    StringConstants.myBookingsLower,
                                  ],
                                ),
                                const SizedBox(height: AppDimens.paddingX12),
                              ],
                              _searchField(
                                _showsMyBookings
                                    ? StringConstants.venueCourtOrBookingId
                                    : StringConstants.playerCourtOrBookingId,
                              ),
                              // The applied window, with the stepping its mode allows.
                              if (_activeDateFilter.isActive) ...<Widget>[
                                const SizedBox(height: AppDimens.paddingX10),
                                BookingDateFilterStrip(
                                  filter: _activeDateFilter,
                                  onStep: _stepActiveDate,
                                  onEdit: _openDateFilter,
                                  onClear: _clearActiveDateFilter,
                                ),
                              ],
                            ],
                          ),
                        ),
                        _phoneStatusTabs(),
                      ],
                    ),
                  ),
                  Expanded(
                    child: widget.isCandidate
                        ? _statusPager(BookingListKind.mine)
                        : TabBarView(
                            controller: _tabController,
                            children: <Widget>[
                              _statusPager(BookingListKind.futsal),
                              _statusPager(BookingListKind.mine),
                            ],
                          ),
                  ),
                ],
              ),
            ),
          ),
          // Walk-ins go into the venue's list, so only there.
          if (!_showsMyBookings)
            Positioned(
              right: kBookingsMargin,
              bottom: manualBookingFabBottomInset(context),
              child: AddBookingButton(
                key: const Key('add-booking-button'),
                onPressed: _openManualBooking,
              ),
            ),
        ],
      ),
    );
  }

  Widget _phoneStatusTabs() => ValueListenableBuilder<BookingStatusFilter>(
    valueListenable: _activeFilterVN,
    builder: (_, BookingStatusFilter selected, _) =>
        BlocSelector<BookingBloc, BookingState, Map<BookingStatusFilter, int>>(
          selector: (BookingState state) =>
              _showsMyBookings ? state.myCounts : state.futsalCounts,
          builder: (_, Map<BookingStatusFilter, int> counts) =>
              BookingsStatusTabs(
                labels: <String>[
                  for (final BookingStatusFilter filter in _visibleFilters)
                    _filterLabel(filter),
                ],
                counts: <int?>[
                  for (final BookingStatusFilter filter in _visibleFilters)
                    kCountedBookingTabs.contains(filter)
                        ? counts[filter]
                        : null,
                ],
                selected: _visibleFilterIndex(selected),
                onSelected: (int index) =>
                    _onFilterSelected(_visibleFilters[index]),
              ),
        ),
  );

  /// "All sports ⌄": the vendor's venue types as a menu.
  Widget _sportsMenu() => _withVenueTypes(
    (List<PublicOptionModel> types, int? selected) => PopupMenuButton<int>(
      key: const Key('booking-sports-menu'),
      tooltip: StringConstants.venueType,
      initialValue: selected ?? 0,
      position: PopupMenuPosition.under,
      color: BookingsColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: BookingsColors.cardBorder),
      ),
      // A menu cannot return null for "all", which reads as dismissed.
      onSelected: (int id) => _onVenueTypeSelected(id == 0 ? null : id),
      itemBuilder: (BuildContext context) => <PopupMenuEntry<int>>[
        _sportItem(context, 0, StringConstants.allSports, selected == null),
        for (final PublicOptionModel type in types)
          _sportItem(
            context,
            type.idAsInt!,
            type.name,
            selected == type.idAsInt,
          ),
      ],
      child: Builder(
        builder: (BuildContext context) => SizedBox(
          height: 44,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 170),
                child: Text(
                  types
                          .where((PublicOptionModel t) => t.idAsInt == selected)
                          .firstOrNull
                          ?.name ??
                      StringConstants.allSports,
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
              const SizedBox(width: 6),
              BookingsIcon(
                BookingsGlyph.chevronDown,
                size: 17,
                color: BookingsColors.ink,
              ),
            ],
          ),
        ),
      ),
    ),
  );

  PopupMenuItem<int> _sportItem(
    BuildContext context,
    int id,
    String label,
    bool isSelected,
  ) => PopupMenuItem<int>(
    key: ValueKey<String>('booking-venue-type-$id'),
    value: id,
    child: Row(
      children: <Widget>[
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: bookingsText(
              context,
              size: 14,
              color: isSelected ? BookingsColors.green : BookingsColors.ink,
              weight: isSelected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
        if (isSelected) ...<Widget>[
          const SizedBox(width: 16),
          Icon(Icons.check_rounded, size: 18, color: BookingsColors.green),
        ],
      ],
    ),
  );

  /// Tablet and desktop: the lists and the statuses move into a panel on the
  /// left, and the bookings take the rest of the width. The phone keeps its
  /// tabs and chips across the top.
  Widget _buildWideBody(BuildContext context) {
    final double panelWidth = context.isDesktop ? 248 : 200;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          width: panelWidth,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppDimens.paddingX16,
              AppDimens.paddingX20,
              0,
              AppDimens.paddingX20,
            ),
            child: _sidePanel(context),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const SizedBox(height: AppDimens.paddingX20),
              _searchAndFilterSection(),
              const SizedBox(height: AppDimens.paddingX12),
              Expanded(
                child: widget.isCandidate
                    ? _statusPager(BookingListKind.mine)
                    : TabBarView(
                        controller: _tabController,
                        // The panel switches lists; a sideways drag here
                        // belongs to the status pager inside.
                        physics: const NeverScrollableScrollPhysics(),
                        children: <Widget>[
                          _statusPager(BookingListKind.futsal),
                          _statusPager(BookingListKind.mine),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _sidePanel(BuildContext context) {
    void selectTab(_BookingTab tab) {
      if (widget.isCandidate || tab == _activeTab) return;
      _tabController.index = tab.index;
    }

    return Container(
      key: const Key('bookings-side-panel'),
      padding: const EdgeInsets.all(AppDimens.paddingX8),
      decoration: BoxDecoration(
        color: LightColor.cardColor,
        borderRadius: BorderRadius.circular(AppDimens.radiusX12),
        border: Border.all(color: LightColor.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _PanelLabel(StringConstants.bookings),
          if (!widget.isCandidate)
            _PanelItem(
              key: const Key('bookings-panel-futsal'),
              icon: Icons.stadium_outlined,
              label: StringConstants.futsalBookings,
              isSelected: !_showsMyBookings,
              onTap: () => selectTab(_BookingTab.futsal),
            ),
          _PanelItem(
            key: const Key('bookings-panel-mine'),
            icon: Icons.event_note_outlined,
            label: StringConstants.myBookings,
            isSelected: _showsMyBookings,
            onTap: () => selectTab(_BookingTab.mine),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppDimens.paddingX8),
            child: Divider(height: 1, color: LightColor.dividerColor),
          ),
          _PanelLabel(StringConstants.status),
          ValueListenableBuilder<BookingStatusFilter>(
            valueListenable: _activeFilterVN,
            builder: (_, BookingStatusFilter selected, __) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (final BookingStatusFilter filter in _visibleFilters)
                  _PanelItem(
                    key: Key('bookings-panel-status-${filter.name}'),
                    icon: _filterIcon(filter),
                    label: _filterLabel(filter),
                    isSelected: selected == filter,
                    onTap: () => _onFilterSelected(filter),
                  ),
              ],
            ),
          ),
          if (!_showsMyBookings) _venueTypePanel(),
        ],
      ),
    );
  }

  static IconData _filterIcon(BookingStatusFilter filter) => switch (filter) {
    BookingStatusFilter.all => Icons.list_alt_rounded,
    BookingStatusFilter.pending => Icons.hourglass_top_rounded,
    BookingStatusFilter.confirmed => Icons.check_circle_outline_rounded,
    BookingStatusFilter.completed => Icons.task_alt_rounded,
    BookingStatusFilter.cancelled => Icons.cancel_outlined,
    BookingStatusFilter.rejected => Icons.block_rounded,
  };

  /// The home page's own search field, with the date filter as its filter.
  Widget _searchField(String hintText) => HomeSearchField(
    fieldKey: const Key('booking-search-field'),
    controller: _activeSearchController,
    focusNode: _searchFocus,
    hintText: hintText,
    onChanged: _onSearchChanged,
    onSubmitted: (_) => _applySearch(),
    onClear: _clearSearch,
    clearTooltip: StringConstants.clearSearch,
    onFilterTap: _openDateFilter,
    filterCount: _activeDateFilter.isActive ? 1 : 0,
    filterTooltip: _activeDateFilter.isActive
        ? StringConstants.editDateFilter
        : StringConstants.filterByDate,
  );

  Widget _searchAndFilterSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: AppUtils().getPadding(
            symmetricHorizontal: AppDimens.paddingX16,
          ),
          // The home page's typeface as well, so the two fields match.
          child: HomeHeaderTheme(
            child: _searchField(
              _showsMyBookings
                  ? StringConstants.searchVenueCourtOrBookingId
                  : StringConstants.searchCourtPlayerOrBookingId,
            ),
          ),
        ),
        // The applied window, with the stepping its mode allows.
        if (_activeDateFilter.isActive) ...<Widget>[
          const SizedBox(height: AppDimens.paddingX10),
          Padding(
            padding: AppUtils().getPadding(
              symmetricHorizontal: AppDimens.paddingX16,
            ),
            child: BookingDateFilterStrip(
              filter: _activeDateFilter,
              onStep: _stepActiveDate,
              onEdit: _openDateFilter,
              onClear: _clearActiveDateFilter,
            ),
          ),
        ],
      ],
    );
  }

  Widget _statusPager(BookingListKind kind) {
    final bool isMine = kind == BookingListKind.mine;
    final ValueNotifier<BookingStatusFilter> filterVN = _filterVNFor(kind);
    final PageController controller = _pageCtrlFor(kind);

    if (!controller.hasClients) {
      final int target = _visibleFilterIndex(filterVN.value);
      if (target != 0) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || !controller.hasClients) return;
          if ((controller.page ?? 0).round() != target) {
            controller.jumpToPage(target);
          }
        });
      }
    }

    return PageView.builder(
      controller: controller,
      physics: const BouncingScrollPhysics(),
      itemCount: _visibleFilters.length,
      onPageChanged: (int index) => _onStatusPageChanged(kind, index),

      itemBuilder: (BuildContext context, int index) {
        final BookingStatusFilter filter = _visibleFilters[index];

        return RepaintBoundary(
          child: BookingStatusPage(
            kind: kind,
            filter: filter,
            searchQuery: isMine
                ? _mySearchController.text
                : _futsalSearchController.text,
            dateOrder: _dateOrder,
            fromDate: isMine
                ? _myDateFilter.fromDate
                : _futsalDateFilter.fromDate,
            toDate: isMine ? _myDateFilter.toDate : _futsalDateFilter.toDate,
            countTrailing: isMine ? null : _sportsMenu(),
          ),
        );
      },
    );
  }

  /// Rebuilds [builder] with the vendor's venue types and the selected one;
  /// takes no space while there is nothing to choose between.
  Widget _withVenueTypes(
    Widget Function(List<PublicOptionModel> types, int? selected) builder,
  ) => BlocBuilder<VenueTypesCubit, VenueTypesState>(
    builder: (BuildContext context, VenueTypesState types) =>
        !_offersVenueTypes(types)
        ? const SizedBox.shrink()
        : BlocSelector<BookingBloc, BookingState, int?>(
            selector: (BookingState state) => state.futsalVenueTypeId,
            builder: (BuildContext context, int? selected) =>
                builder(types.types, selected),
          ),
  );

  /// The same choice as [_sportsMenu], as rows of the side panel.
  Widget _venueTypePanel() => _withVenueTypes(
    (List<PublicOptionModel> types, int? selected) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppDimens.paddingX8),
          child: Divider(height: 1, color: LightColor.dividerColor),
        ),
        _PanelLabel(StringConstants.venueType),
        _PanelItem(
          icon: Icons.apps_rounded,
          label: StringConstants.allVenueTypes,
          isSelected: selected == null,
          onTap: () => _onVenueTypeSelected(null),
        ),
        for (final PublicOptionModel type in types)
          _PanelItem(
            key: ValueKey<String>('booking-venue-type-${type.id}'),
            icon: VenueTypeIcon.fallbackFor(type),
            label: type.name,
            isSelected: selected == type.idAsInt,
            onTap: () => _onVenueTypeSelected(type.idAsInt),
          ),
      ],
    ),
  );
}

/// A small section title inside the tablet/desktop side panel.
class _PanelLabel extends StatelessWidget {
  const _PanelLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimens.paddingX10,
        AppDimens.paddingX6,
        AppDimens.paddingX10,
        AppDimens.paddingX6,
      ),
      child: Text(
        text.toUpperCase(),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: FutsalTheme.getTextTheme(context).bodyMiniSubTitle?.copyWith(
          color: LightColor.hintTextColor,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}

/// One row of the side panel: a list or a status. The selected row takes the
/// brand tint, a lighter version of the dashboard rail's active pill so the
/// two never read as the same level of navigation.
class _PanelItem extends StatelessWidget {
  const _PanelItem({
    super.key,
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color foreground = isSelected
        ? LightColor.brandTextColor
        : LightColor.secondaryTextColor;
    return Semantics(
      button: true,
      selected: isSelected,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppDimens.radiusX10),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimens.paddingX10,
              vertical: AppDimens.paddingX10,
            ),
            decoration: BoxDecoration(
              color: isSelected
                  ? LightColor.categoryContainer(LightColor.secondaryColor)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(AppDimens.radiusX10),
            ),
            child: Row(
              children: <Widget>[
                Icon(icon, size: AppDimens.sizeX18, color: foreground),
                const SizedBox(width: AppDimens.paddingX10),
                Expanded(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: FutsalTheme.getTextTheme(context).bodyTextSmall
                        ?.copyWith(
                          color: isSelected
                              ? LightColor.primaryTextColor
                              : LightColor.secondaryTextColor,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
