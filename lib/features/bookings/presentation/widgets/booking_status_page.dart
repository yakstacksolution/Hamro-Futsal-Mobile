import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hamro_futsal/core/date_time/app_date_format.dart';
import 'package:hamro_futsal/core/routers/app_router_params.dart';
import 'package:hamro_futsal/core/routers/booking_details_route_args.dart';
import 'package:hamro_futsal/core/theme/app_colors.dart';
import 'package:hamro_futsal/core/theme/futsal_theme.dart';
import 'package:hamro_futsal/core/utils/app_utils.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';
import 'package:hamro_futsal/core/utils/bloc_safe_add.dart';
import 'package:hamro_futsal/core/utils/dimens.dart';
import 'package:hamro_futsal/core/utils/responsive.dart';
import 'package:hamro_futsal/core/widgets/custom_bottom_sheet.dart';
import 'package:hamro_futsal/core/widgets/data_card.dart';
import 'package:hamro_futsal/core/widgets/loading_widget.dart';
import 'package:hamro_futsal/features/bookings/data/model/booking_model.dart';
import 'package:hamro_futsal/features/bookings/presentation/bloc/booking_bloc/booking_bloc.dart';
import 'package:hamro_futsal/features/bookings/presentation/utils/booking_search.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/booking_list_card.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/booking_products_sheet.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/booking_shared_widgets.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/bookings_phone_header.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/bookings_phone_style.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/reject_booking_sheet.dart';
import 'package:hamro_futsal/features/dashboard/presentation/widgets/bottom_navigation_bar.dart';

enum BookingListKind { futsal, mine }

/// The tabs that show how many bookings they hold: the ones still to act on.
const List<BookingStatusFilter> kCountedBookingTabs = <BookingStatusFilter>[
  BookingStatusFilter.pending,
  BookingStatusFilter.confirmed,
];

/// The statuses that have a tab, in order.
const List<BookingStatusFilter> kBookingStatusTabs = <BookingStatusFilter>[
  BookingStatusFilter.all,
  BookingStatusFilter.pending,
  BookingStatusFilter.confirmed,
  BookingStatusFilter.completed,
  BookingStatusFilter.cancelled,
];

class BookingStatusPage extends StatefulWidget {
  const BookingStatusPage({
    super.key,
    required this.kind,
    required this.filter,
    this.searchQuery = '',
    this.dateOrder = BookingDateOrder.descending,
    this.fromDate,
    this.toDate,
    this.countTrailing,
  });

  final BookingListKind kind;
  final BookingStatusFilter filter;

  final String searchQuery;
  final BookingDateOrder dateOrder;
  final DateTime? fromDate;
  final DateTime? toDate;

  /// Beside the number of bookings, on phones.
  final Widget? countTrailing;

  @override
  State<BookingStatusPage> createState() => _BookingStatusPageState();
}

/// A heading of the phone list, or a card under it.
typedef _Row = (BookingGroup, BookingModel?);

class _BookingStatusPageState extends State<BookingStatusPage> {
  BookingListKind get kind => widget.kind;
  BookingStatusFilter get filter => widget.filter;
  String get searchQuery => widget.searchQuery;
  BookingDateOrder get dateOrder => widget.dateOrder;
  DateTime? get fromDate => widget.fromDate;
  DateTime? get toDate => widget.toDate;
  Widget? get countTrailing => widget.countTrailing;

  bool get _isMine => kind == BookingListKind.mine;

  BookingListSlice _slice(BookingState state) =>
      _isMine ? state.mySlice(filter) : state.futsalSlice(filter);

  BookingSearch _search(BookingState state) =>
      _isMine ? state.mySearch : state.futsalSearch;

  /// What the server found for the search showing here. Loading from the first
  /// letter on, though it is asked only once typing rests.
  BookingListSlice _found(BookingState state) {
    final BookingSearch search = _search(state);
    return search.filter == filter && search.query == searchQuery.trim()
        ? search.found
        : _isSearching && _selected(state) == filter
        ? const BookingListSlice(loadStatus: BookingLoadStatus.loading)
        : const BookingListSlice();
  }

  BookingStatusFilter _selected(BookingState state) =>
      _isMine ? state.mySelectedFilter : state.futsalSelectedFilter;

  /// Whether [found] is what matches, and not simply the list again from a
  /// server that takes no notice of the search.
  static bool _searched(BookingListSlice slice, BookingListSlice found) =>
      found.loadStatus == BookingLoadStatus.success &&
      found.total < slice.total;

  void _load(
    BuildContext context, {
    bool silent = false,
    bool loadMore = false,
    bool force = false,
  }) {
    final BookingBloc bloc = context.read<BookingBloc>();
    bloc.add(
      _isMine
          ? FetchMyBookingsEvent(
              filter: filter,
              silent: silent,
              loadMore: loadMore,
              force: force,
            )
          : FetchFutsalBookingsEvent(
              filter: filter,
              silent: silent,
              loadMore: loadMore,
              force: force,
            ),
    );
  }

  /// The user asked for the latest.
  void _reload(BuildContext context) => context.read<BookingBloc>().add(
    ReloadBookingsEvent(mine: _isMine, filter: filter),
  );

  Future<void> _openDetails(BuildContext context, BookingModel booking) async {
    final BookingBloc bloc = context.read<BookingBloc>();
    await context.pushNamed(
      AppRouterParams.bookingDetails.name,
      queryParameters: <String, String>{'futsal': _isMine ? 'false' : 'true'},
      extra: BookingDetailsRouteArgs(
        booking: booking,
        isFutsalView: !_isMine,
        onBookingUpdated: _isMine
            ? null
            : (BookingModel updated) =>
                  bloc.add(FutsalBookingUpdatedEvent(updated)),
      ),
    );
    // Read again only if something was changed there, or it has been a while.
    if (!context.mounted) return;
    bloc.add(
      _isMine
          ? FetchMyBookingsEvent.select(filter)
          : FetchFutsalBookingsEvent.select(filter),
    );
  }

  void _confirm(BuildContext context, BookingModel booking) {
    // The details page unlocks Accept only after the payment proof has been
    // checked. The same rule holds here, so it opens there for the check.
    if (!booking.isPaymentVerified) {
      AppUtils().showSnackBar(
        context,
        MsgType.info,
        StringConstants.verifyPaymentBeforeConfirming,
      );
      _openDetails(context, booking);
      return;
    }
    HapticFeedback.mediumImpact();
    context.read<BookingBloc>().add(
      DecideFutsalBookingEvent(booking, accept: true),
    );
  }

  Future<void> _decline(BuildContext context, BookingModel booking) async {
    final BookingBloc bloc = context.read<BookingBloc>();
    final RejectBookingResult? result =
        await showAppBottomSheet<RejectBookingResult>(
          context: context,
          builder: (_) => const RejectBookingSheet(),
        );
    if (result == null) return;
    bloc.addIfOpen(
      DecideFutsalBookingEvent(booking, accept: false, note: result.note),
    );
  }

  Future<void> _refresh(BuildContext context) async {
    final BookingBloc bloc = context.read<BookingBloc>();
    final int startTick = bloc.state.refreshTick;
    _reload(context);
    // Wait until the fetch actually completes (refreshTick is bumped on every
    // finished fetch) so the indicator stays up until the new rows are in.
    // Done with an explicit subscription rather than `firstWhere().timeout()`:
    // a Future timeout does not cancel the listener behind it, so a slow fetch
    // left a live stream subscription per pull for the bloc to notify forever.
    final Completer<void> done = Completer<void>();
    final StreamSubscription<BookingState> sub = bloc.stream.listen((
      BookingState state,
    ) {
      if (state.refreshTick != startTick && !done.isCompleted) {
        done.complete();
      }
    });
    // Guarantees the indicator always dismisses.
    final Timer timer = Timer(const Duration(seconds: 15), () {
      if (!done.isCompleted) done.complete();
    });
    try {
      await done.future;
    } finally {
      timer.cancel();
      await sub.cancel();
    }
  }

  EdgeInsets _listPadding(BuildContext context) => EdgeInsets.fromLTRB(
    AppDimens.paddingX16,
    AppDimens.paddingX8,
    AppDimens.paddingX16,
    // The vendor's futsal list carries the manual-booking pill, so its last
    // row has to be able to scroll out from under it. Measured rather than
    // fixed: the bar the pill sits above is content-sized.
    _isMine
        ? AppDimens.sizeX100 + MediaQuery.viewPaddingOf(context).bottom
        : manualBookingFabListInset(context),
  );

  EdgeInsets _phoneListPadding(BuildContext context) => EdgeInsets.fromLTRB(
    kBookingsMargin,
    AppDimens.paddingX8,
    kBookingsMargin,
    // The venue list has to scroll clear of its [AddBookingButton].
    _isMine
        ? CustomBottomNavigationBar.heightOf(context) + AppDimens.paddingX16
        : manualBookingFabBottomInset(context) +
              AddBookingButton.height +
              AppDimens.paddingX16,
  );

  /// Whether the cards themselves have to change. Fetching the next page or
  /// refreshing in the background is shown by the footer and the slim line,
  /// which follow the state on their own, so neither disturbs a scroll.
  bool _changesCards(BookingState p, BookingState c) {
    final BookingListSlice before = _slice(p);
    final BookingListSlice after = _slice(c);
    return !identical(before.bookings, after.bookings) ||
        // Whatever it is for: the text here is only as new as the last build,
        // and the search can be ahead of it.
        !identical(_search(p), _search(c)) ||
        before.loadStatus != after.loadStatus ||
        before.error != after.error ||
        before.total != after.total ||
        before.hasMorePages != after.hasMorePages ||
        before.loadMoreFailed != after.loadMoreFailed ||
        // With no cards, whether more are on their way is all there is to show.
        (_items.isEmpty && before.isBusy != after.isBusy) ||
        p.decidingIds != c.decidingIds;
  }

  List<BookingModel>? _arrangedFrom;
  List<BookingModel>? _arrangedWith;
  Object? _arrangedBy;
  List<BookingModel> _items = const <BookingModel>[];
  List<_Row> _rows = const <_Row>[];

  /// Filters, sorts and groups the bookings, but only when they, the criteria
  /// or the day changed since the last time.
  void _arrange(BookingListSlice slice, BookingListSlice found) {
    final DateTime now = DateTime.now();
    final Object by = (
      searchQuery,
      dateOrder,
      fromDate,
      toDate,
      kind,
      filter,
      DateTime(now.year, now.month, now.day),
      AppDateFormat.isBs,
    );
    if (identical(_arrangedFrom, slice.bookings) &&
        identical(_arrangedWith, found.bookings) &&
        _arrangedBy == by) {
      return;
    }
    _arrangedFrom = slice.bookings;
    _arrangedWith = found.bookings;
    _arrangedBy = by;
    _items = _visible(slice, found);
    // Headings and cards in one flat list, so only what is on screen is built.
    _rows = <_Row>[
      for (final (BookingGroup group, List<BookingModel> bookings)
          in groupBookings(
            _items,
            pendingFirst: !_isMine,
            order: dateOrder,
            now: now,
          )) ...<_Row>[
        (group, null),
        for (final BookingModel booking in bookings) (group, booking),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) {
    return _refreshBar(
      BlocBuilder<BookingBloc, BookingState>(
        buildWhen: _changesCards,
        builder: _buildBody,
      ),
    );
  }

  Widget _buildBody(BuildContext context, BookingState state) {
    final BookingListSlice slice = _slice(state);
    if (!context.isTabletOrWider) return _phone(context, state, slice);
    final BookingListSlice found = _found(state);

    if (slice.loadStatus == BookingLoadStatus.idle ||
        slice.loadStatus == BookingLoadStatus.loading) {
      return BookingSkeletonLoader(showBookedBy: !_isMine);
    }

    if (slice.loadStatus == BookingLoadStatus.failure) {
      return BookingErrorView(
        message:
            slice.error ??
            (_isMine
                ? StringConstants.failedToLoadBookings
                : StringConstants.failedToLoadFutsalBookings),
        onRetry: () => _reload(context),
      );
    }

    _arrange(slice, found);
    final List<BookingModel> sorted = _items;

    // In the vendor's "All" view, pending bookings come first — they are
    // the ones waiting on a decision — keeping the date order within each
    // group.
    final List<BookingModel> items =
        !_isMine && filter == BookingStatusFilter.all
        ? <BookingModel>[
            ...sorted.where(
              (BookingModel b) => b.status == BookingStatus.pending,
            ),
            ...sorted.where(
              (BookingModel b) => b.status != BookingStatus.pending,
            ),
          ]
        : sorted;

    if (items.isEmpty && _mayFindMore(slice, found)) {
      return _notFoundYet(
        context,
        slice,
        found,
        loading: BookingSkeletonLoader(showBookedBy: !_isMine),
      );
    }

    if (items.isEmpty) {
      return _empty(
        context,
        byVenueType: !_isMine && state.futsalVenueTypeId != null,
      );
    }

    // Search and the date range narrow the rows on device, so a page can
    // come back with plenty of rows and show very few. Such a list is
    // often too short to scroll, and auto-pagination is deliberately tied
    // to real downward scrolling — so the remaining pages are offered as
    // an action instead of being fetched behind the user's back.
    final bool offerLoadMore = _offersMore(slice, found, items);

    return NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: RefreshIndicator(
        color: LightColor.secondaryColor,
        onRefresh: () => _refresh(context),
        child: ListView.separated(
          // Each status page keeps its own scroll offset while the others
          // stay built beside it.
          key: PageStorageKey<String>('${kind.name}-${filter.name}'),
          // Clamping, not bouncing. A bouncing list can sit at a
          // negative offset — content pushed down off the bottom of the
          // screen — and only a running spring brings it back. Lose that
          // spring (a rebuild, a muted ticker) and the list is stranded
          // there for good, which is what "the page is stuck and blank"
          // was. Clamping physics cannot represent that offset at all,
          // and it is the physics a Material RefreshIndicator expects.
          physics: const AlwaysScrollableScrollPhysics(
            parent: ClampingScrollPhysics(),
          ),
          padding: _listPadding(context),
          // The footer decides for itself whether it shows anything.
          itemCount: items.length + 1,
          separatorBuilder: (_, int i) => i == items.length - 1
              ? const SizedBox.shrink()
              : const SizedBox(height: AppDimens.paddingX10),
          itemBuilder: (BuildContext context, int i) {
            if (i == items.length) {
              return _footer(
                offerMore: offerLoadMore,
                gap: AppDimens.paddingX10,
              );
            }
            final BookingModel booking = items[i];
            return BookingCard(
              booking: booking,
              // The vendor's list leads with the venue, so it names the
              // customer too; a player's own list would just name them.
              showBookedBy: !_isMine,
              // The vendor's own list is where add-ons are sold and a
              // booking is closed out, so the quick actions live on the
              // card there; the customer's list has nothing to act on.
              footer:
                  !_isMine &&
                      (bookingSupportsProducts(booking) ||
                          bookingCanComplete(booking))
                  ? _BookingCardActions(
                      booking: booking,
                      onChanged: () =>
                          _load(context, silent: true, force: true),
                    )
                  : null,
              onTap: () => _openDetails(context, booking),
            );
          },
        ),
      ),
    );
  }

  List<BookingModel> _visible(BookingListSlice slice, BookingListSlice found) {
    // The server may have looked at more than is shown here. When it did not
    // search, its rows are matched like the rest.
    final bool searched = _searched(slice, found);
    final Map<int, BookingModel> rows = <int, BookingModel>{
      for (final BookingModel booking in found.bookings)
        if (searched || bookingMatchesSearch(booking, searchQuery))
          booking.id: booking,
      for (final BookingModel booking in slice.bookings)
        if (bookingMatchesSearch(booking, searchQuery)) booking.id: booking,
    };
    return sortBookingsByDate(
      rows.values.where(
        (BookingModel booking) => bookingFallsWithinDateRange(
          booking,
          fromDate: fromDate,
          toDate: toDate,
        ),
      ),
      dateOrder,
    );
  }

  bool get _isSearching => searchQuery.trim().isNotEmpty;

  /// Whether the server may hold matches that are not here.
  bool _mayFindMore(BookingListSlice slice, BookingListSlice found) =>
      _isSearching &&
      (found.isBusy ||
          found.loadMoreFailed ||
          (found.isIdle ? slice.hasMorePages : found.hasMorePages));

  Widget _notFoundYet(
    BuildContext context,
    BookingListSlice slice,
    BookingListSlice found, {
    required Widget loading,
  }) {
    if (slice.isBusy || found.isBusy) return loading;
    if (found.loadMoreFailed) {
      return BookingErrorView(
        message: found.error ?? StringConstants.failedToLoadBookings,
        onRetry: () => _loadMore(context),
      );
    }
    return BookingEmptyView(
      icon: Icons.search_rounded,
      title: StringConstants.noMatchingBookings,
      subtitle: found.isIdle
          ? StringConstants.searchedLatestBookings(
              slice.bookings.length,
              slice.total,
            )
          : _emptySubtitle(byVenueType: false),
      action: _loadMoreButton(context, StringConstants.searchOlderBookings),
    );
  }

  /// A search goes on among what the server finds, the list among its pages.
  void _loadMore(BuildContext context) => _isSearching
      ? context.read<BookingBloc>().add(SearchOlderBookingsEvent(mine: _isMine))
      : _load(context, silent: true, loadMore: true);

  Widget _loadMoreButton(
    BuildContext context,
    String label, {
    IconData icon = Icons.expand_more_rounded,
  }) => TextButton.icon(
    onPressed: () => _loadMore(context),
    icon: Icon(icon),
    label: Text(label),
  );

  Widget _phone(
    BuildContext context,
    BookingState state,
    BookingListSlice slice,
  ) {
    final bool loaded = slice.loadStatus == BookingLoadStatus.success;
    final BookingListSlice found = _found(state);
    if (loaded) _arrange(slice, found);
    final List<BookingModel> items = loaded ? _items : const <BookingModel>[];
    // The server knows how many there are, also of what it searched while more
    // pages of that are to come. Otherwise the rows here are counted.
    final int count = !_isSearching
        ? slice.total
        : _searched(slice, found) && found.hasMorePages
        ? found.total
        : items.length;

    return Column(
      children: <Widget>[
        const SizedBox(height: 6),
        SizedBox(
          height: 44,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: kBookingsMargin),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    loaded ? StringConstants.bookingsShown(count) : '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: bookingsText(
                      context,
                      size: 14,
                      color: BookingsColors.muted,
                    ),
                  ),
                ),
                ?countTrailing,
              ],
            ),
          ),
        ),
        Expanded(
          child: switch (slice.loadStatus) {
            BookingLoadStatus.idle ||
            BookingLoadStatus.loading => const BookingListSkeleton(),
            BookingLoadStatus.failure => BookingErrorView(
              message:
                  slice.error ??
                  (_isMine
                      ? StringConstants.failedToLoadBookings
                      : StringConstants.failedToLoadFutsalBookings),
              onRetry: () => _reload(context),
            ),
            BookingLoadStatus.success
                when items.isEmpty && _mayFindMore(slice, found) =>
              _notFoundYet(
                context,
                slice,
                found,
                loading: const BookingListSkeleton(),
              ),
            BookingLoadStatus.success when items.isEmpty => _empty(
              context,
              byVenueType: !_isMine && state.futsalVenueTypeId != null,
            ),
            BookingLoadStatus.success => _phoneList(
              context,
              state,
              items,
              offerMore: _offersMore(slice, found, items),
            ),
          },
        ),
      ],
    );
  }

  bool _offersMore(
    BookingListSlice slice,
    BookingListSlice found,
    List<BookingModel> items,
  ) => _isSearching
      ? _mayFindMore(slice, found)
      : slice.hasMorePages && items.length < slice.bookings.length;

  static String _groupLabel(BookingGroup group) => switch (group) {
    BookingGroup.needsConfirmation => StringConstants.needsYourConfirmation,
    BookingGroup.today => StringConstants.today,
    BookingGroup.tomorrow => StringConstants.tomorrow,
    BookingGroup.upcoming => StringConstants.upcoming,
    BookingGroup.earlier => StringConstants.earlier,
  };

  Widget _phoneList(
    BuildContext context,
    BookingState state,
    List<BookingModel> items, {
    required bool offerMore,
  }) {
    // Stays while cards come and go, for what finishes after a request.
    final BuildContext pageContext = context;
    final List<_Row> rows = _rows;

    return NotificationListener<ScrollNotification>(
      onNotification: _onScroll,
      child: RefreshIndicator(
        color: BookingsColors.greenFill,
        onRefresh: () => _refresh(context),
        child: ListView.builder(
          key: PageStorageKey<String>('${kind.name}-${filter.name}'),
          // Clamping for the same reason as the wide list below it.
          physics: const AlwaysScrollableScrollPhysics(
            parent: ClampingScrollPhysics(),
          ),
          padding: _phoneListPadding(context),
          // The footer decides for itself whether it shows anything.
          itemCount: rows.length + 1,
          itemBuilder: (BuildContext context, int i) {
            if (i == rows.length) {
              return _footer(offerMore: offerMore);
            }
            final (BookingGroup group, BookingModel? booking) = rows[i];
            if (booking == null) {
              return Padding(
                padding: EdgeInsets.only(top: i == 0 ? 0 : 23, bottom: 11.5),
                child: Text(
                  _groupLabel(group),
                  style: bookingsText(
                    context,
                    size: 16,
                    color: BookingsColors.ink,
                    weight: FontWeight.w700,
                    height: 1.3,
                  ),
                ),
              );
            }
            final bool decides = group == BookingGroup.needsConfirmation;
            final bool followsCard = rows[i - 1].$2 != null;
            void reload() => _load(pageContext, silent: true, force: true);
            return Padding(
              padding: EdgeInsets.only(top: followsCard ? 12 : 0),
              child: BookingListCard(
                key: ValueKey<int>(booking.id),
                booking: booking,
                forVendor: !_isMine,
                nameTheDay: decides,
                isDeciding: state.decidingIds.contains(booking.id),
                onTap: () => _openDetails(context, booking),
                onDecline: decides ? () => _decline(context, booking) : null,
                onConfirm: decides ? () => _confirm(context, booking) : null,
                onProducts: !_isMine && bookingSupportsProducts(booking)
                    ? () => _addProducts(pageContext, booking, reload)
                    : null,
                onComplete: !_isMine && bookingCanComplete(booking)
                    ? () => _complete(pageContext, booking, reload)
                    : null,
              ),
            );
          },
        ),
      ),
    );
  }

  bool _nextPageQueued = false;

  /// Asks the state of the moment, not the one the list was built with.
  bool _onScroll(ScrollNotification notification) {
    // One frame can bring several notifications; one request answers them all.
    if (_nextPageQueued) return false;
    final BookingState state = context.read<BookingBloc>().state;
    final BookingListSlice slice = _slice(state);
    final BookingListSlice found = _found(state);
    // A page of a list that was not searched may hold no match, which leaves
    // it just as short: every move of the finger would read another. There the
    // button asks instead.
    if (_isSearching && !_searched(slice, found)) return false;
    if (_shouldLoadMore(notification, _isSearching ? found : slice)) {
      _nextPageQueued = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _nextPageQueued = false;
        if (mounted) _loadMore(context);
      });
    }
    return false;
  }

  bool _shouldLoadMore(
    ScrollNotification notification,
    BookingListSlice slice,
  ) {
    if (notification.depth != 0 ||
        notification.metrics.axis != Axis.vertical ||
        notification.metrics.extentAfter >= 300 ||
        // The user has to have actually scrolled down. Without this, the
        // pull-to-refresh drag itself qualified: on a short list `extentAfter`
        // is already 0 at the top, so every overscroll notification of the
        // pull — dozens in one gesture — fired another next-page request.
        notification.metrics.extentBefore <= 0 ||
        !slice.hasMorePages ||
        // Anything already in flight for this status, and — crucially — a
        // *failed* next page. `loadMoreFailed` leaves `hasMorePages` set so
        // the footer can offer a retry; without this guard the room left
        // below the short list matched again on the very next frame and the
        // same failing request went out every frame, which is what locked
        // the screen up. The retry is the user's to press.
        slice.isLoadingMore ||
        slice.isRefreshing ||
        slice.loadMoreFailed) {
      return false;
    }
    return notification is ScrollUpdateNotification ||
        notification is OverscrollNotification;
  }

  Widget _refreshBar(Widget child) {
    // The shape is the same whether or not a refresh is running. Adding the
    // Column only while `isRefreshing` re-parented [child], so the
    // RefreshIndicator and the ListView's ScrollPosition were torn down and
    // rebuilt in the middle of the pull that started the refresh: the gesture
    // died with them, the offset jumped and the spinner never resolved.
    // The line itself gets a boundary so its animation repaints 2px, not the
    // whole page.
    return Column(
      children: <Widget>[
        SizedBox(
          height: 2,
          child: BlocSelector<BookingBloc, BookingState, bool>(
            selector: (BookingState state) => _slice(state).isRefreshing,
            builder: (_, bool isRefreshing) => isRefreshing
                ? const RepaintBoundary(
                    child: LinearProgressIndicator(
                      minHeight: 2,
                      backgroundColor: Colors.transparent,
                      color: LightColor.secondaryColor,
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ),
        Expanded(child: child),
      ],
    );
  }

  Widget _empty(BuildContext context, {required bool byVenueType}) {
    final bool hasCriteria =
        byVenueType ||
        filter != BookingStatusFilter.all ||
        searchQuery.trim().isNotEmpty ||
        fromDate != null ||
        toDate != null;

    return RefreshIndicator(
      color: LightColor.secondaryColor,
      onRefresh: () => _refresh(context),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) => ListView(
          physics: const AlwaysScrollableScrollPhysics(
            parent: ClampingScrollPhysics(),
          ),
          padding: context.isTabletOrWider
              ? _listPadding(context)
              : _phoneListPadding(context),
          children: <Widget>[
            ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: BookingEmptyView(
                icon: Icons.calendar_month_outlined,
                title: hasCriteria
                    ? StringConstants.noMatchingBookings
                    : _isMine
                    ? StringConstants.noBookingsYet
                    : StringConstants.noFutsalBookingsYet,
                subtitle: hasCriteria
                    ? _emptySubtitle(byVenueType: byVenueType)
                    : _isMine
                    ? StringConstants.upcomingCourtBookingsAppearHere
                    : StringConstants.venueBookingsAppearHere,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _emptySubtitle({required bool byVenueType}) {
    final bool narrowed =
        searchQuery.trim().isNotEmpty || fromDate != null || toDate != null;
    if (byVenueType && !narrowed) {
      return StringConstants.noBookingsForVenueType;
    }
    if (filter == BookingStatusFilter.all) {
      return StringConstants.tryDifferentSearchOrDateRange;
    }
    final String status = filter.query;
    return narrowed
        ? StringConstants.noStatusBookingsMatch(status)
        : StringConstants.youHaveNoStatusBookings(status);
  }

  /// The end of the list: the next page on its way, or a button for it.
  /// [offerMore] when too few rows may show for scrolling to ask for more.
  Widget _footer({required bool offerMore, double gap = 0}) =>
      BlocSelector<BookingBloc, BookingState, (bool, bool)>(
        selector: (BookingState state) {
          if (_isSearching) {
            final BookingListSlice found = _found(state);
            return (found.isBusy, found.loadMoreFailed);
          }
          final BookingListSlice slice = _slice(state);
          return (slice.isLoadingMore, slice.loadMoreFailed);
        },
        builder: (BuildContext context, (bool, bool) more) {
          final (bool isLoading, bool failed) = more;
          if (!isLoading && !failed && !offerMore) {
            return const SizedBox.shrink();
          }
          return Padding(
            padding: EdgeInsets.only(top: gap),
            child: _footerContent(
              context,
              isLoading: isLoading,
              failed: failed,
            ),
          );
        },
      );

  Widget _footerContent(
    BuildContext context, {
    required bool isLoading,
    required bool failed,
  }) {
    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.all(AppDimens.paddingX16),
        child: Center(
          child: CustomLoading(
            color: LightColor.secondaryColor,
            size: 24,
            strokeWidth: 3,
            secondCircleColor: LightColor.secondaryLight,
            thirdCircleColor: LightColor.secondaryLight,
          ),
        ),
      );
    }
    return Center(
      child: failed
          ? _loadMoreButton(
              context,
              StringConstants.couldNotLoadMoreRetry,
              icon: Icons.refresh_rounded,
            )
          : _loadMoreButton(
              context,
              _isSearching
                  ? StringConstants.searchOlderBookings
                  : StringConstants.loadMoreBookings,
            ),
    );
  }
}

/// Sells add-ons on a confirmed booking. [context] should outlive the card,
/// which can leave the list once the booking changes.
/// The save answers with the booking, so only its card changes and the list
/// keeps its place. [onChanged] reads the list again when it does not.
Future<void> _addProducts(
  BuildContext context,
  BookingModel booking,
  VoidCallback onChanged,
) async {
  final BookingBloc bloc = context.read<BookingBloc>();
  final BookingProductsResult? result = await openBookingProductsSheet(
    context,
    booking,
  );
  if (result == null) return;
  if (result.booking case final BookingModel saved) {
    bloc.addIfOpen(FutsalBookingUpdatedEvent(booking.withProductsFrom(saved)));
  } else if (context.mounted) {
    onChanged();
  }
}

Future<void> _complete(
  BuildContext context,
  BookingModel booking,
  VoidCallback onChanged,
) async {
  // Captured before the sheet: the list must take the result even if this
  // card has been rebuilt away by the time the request returns.
  final BookingBloc bloc = context.read<BookingBloc>();
  await runBookingCompletionOnce(booking.id, () async {
    final BookingCompleteResult? result = await showBookingCompleteSheet(
      context,
      booking,
    );
    if (result == null || !context.mounted) return;
    final BookingCompletionResponse completion = await completeBooking(
      booking.id,
      result: result,
    );
    if (completion.success) {
      // The response is the completed booking: show it at once — it leaves
      // the Confirmed list and appears completed under All — then refetch.
      bloc.addIfOpen(
        FutsalBookingUpdatedEvent(completion.completedFrom(booking)),
      );
    }
    if (!context.mounted) return;
    AppUtils().showSnackBar(
      context,
      completion.success ? MsgType.success : MsgType.error,
      completion.success
          ? StringConstants.bookingConfirmedToCompleted
          : StringConstants.couldNotCompleteBooking,
    );
    if (completion.success) onChanged();
  });
}

class _BookingCardActions extends StatelessWidget {
  const _BookingCardActions({required this.booking, required this.onChanged});

  final BookingModel booking;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final bool canAdd = bookingSupportsProducts(booking);
    final bool canComplete = bookingCanComplete(booking);
    final int count = booking.extraItemsCount;

    return Row(
      children: <Widget>[
        if (canAdd)
          Expanded(
            child: _CardAction(
              icon: count > 0
                  ? Icons.shopping_bag_rounded
                  : Icons.add_shopping_cart_rounded,
              label: count > 0
                  ? StringConstants.products
                  : StringConstants.addProducts,
              // The count is what the vendor scans for on a busy list, so it
              // reads as a badge rather than as part of the label.
              badge: count > 0 ? '$count' : null,
              color: LightColor.secondaryColor,
              onTap: () => _addProducts(context, booking, onChanged),
            ),
          ),
        if (canAdd && canComplete) const SizedBox(width: AppDimens.paddingX8),
        if (canComplete)
          Expanded(
            child: _CardAction(
              icon: Icons.check_rounded,
              label: StringConstants.completeSetup,
              color: LightColor.secondaryColor,
              // Closing the booking out is the end of the flow, so it carries
              // the only filled surface on the card.
              filled: true,
              onTap: () => _complete(context, booking, onChanged),
            ),
          ),
      ],
    );
  }
}

class _CardAction extends StatelessWidget {
  const _CardAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.badge,
    this.filled = false,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  final String? badge;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final Color foreground = filled ? LightColor.onBrandSurface : color;
    return Material(
      color: filled ? color : color.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(AppDimens.radiusX10),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        splashColor: foreground.withValues(alpha: 0.12),
        highlightColor: foreground.withValues(alpha: 0.06),
        child: Container(
          height: AppDimens.sizeX36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppDimens.radiusX10),
            border: filled
                ? null
                : Border.all(color: color.withValues(alpha: 0.22)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: AppDimens.paddingX10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(icon, size: AppDimens.sizeX16, color: foreground),
              const SizedBox(width: AppDimens.paddingX6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: FutsalTheme.getTextTheme(context).bodyTextSmall
                      ?.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
              if (badge != null) ...[
                const SizedBox(width: AppDimens.paddingX6),
                CountBadge(
                  count: badge!,
                  background: filled
                      ? foreground.withValues(alpha: 0.22)
                      : color.withValues(alpha: 0.16),
                  foreground: foreground,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
