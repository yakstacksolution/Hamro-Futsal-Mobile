import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:bloc/bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:hamro_futsal/core/helper/bookings_changed_signal.dart';
import 'package:hamro_futsal/core/helper/exception_helper.dart';
import 'package:equatable/equatable.dart';
import 'package:hamro_futsal/features/bookings/data/model/booking_model.dart';
import 'package:hamro_futsal/features/bookings/domain/usecase/get_bookings_use_case.dart';
import 'package:hamro_futsal/features/bookings/domain/model/booking_date_filter.dart';
import 'package:hamro_futsal/features/bookings/domain/model/booking_list_query.dart';
import 'package:hamro_futsal/features/bookings/domain/model/paginated_bookings.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';

part 'booking_event.dart';
part 'booking_state.dart';

/// A page, with the part of the list it belongs to and the day that splits it.
typedef _Read = (PaginatedBookings, BookingPart, DateTime?);

class BookingBloc extends Bloc<BookingEvent, BookingState> {
  BookingBloc(
    this._useCase, {
    DateTime Function()? now,
    Duration settleFor = const Duration(milliseconds: 300),
  }) : _now = now ?? DateTime.now,
       _settleFor = settleFor,
       super(const BookingState()) {
    on<FetchMyBookingsEvent>(_onFetchMyBookings);
    on<FetchFutsalBookingsEvent>(_onFetchFutsalBookings);
    on<ApplyMyBookingsFiltersEvent>(_onApplyMyFilters);
    on<ApplyFutsalBookingsFiltersEvent>(_onApplyFutsalFilters);
    on<SearchBookingsEvent>(_onSearch);
    on<SearchOlderBookingsEvent>(_onSearchOlder);
    on<ReloadBookingsEvent>(_onReload);
    on<FutsalBookingUpdatedEvent>(_onFutsalBookingUpdated);
    on<DecideFutsalBookingEvent>(_onDecide);
    // Asks for nothing by itself: the next look at a list reads it again.
    _changes = BookingsChangedSignal.instance.stream.listen((_) {
      _freshUntil.clear();
      _staleSearch.addAll(<String>['mine', 'futsal']);
    });
  }

  late final StreamSubscription<void> _changes;

  @override
  Future<void> close() {
    _changes.cancel();
    return super.close();
  }

  final GetBookingsUseCase _useCase;
  final DateTime Function() _now;

  /// How long tabs and filters must rest before the server is asked, so that
  /// a quick run through them ends in one request, for the last one.
  final Duration _settleFor;

  /// How long a list just read is shown again without asking the server.
  static const Duration _freshFor = Duration(minutes: 1);

  /// The pause after "too many requests" when the server names none.
  static const Duration _defaultPause = Duration(seconds: 30);

  /// Until when each status of a list needs no reading, by 'list:status'.
  final Map<String, DateTime> _freshUntil = <String, DateTime>{};

  bool _isFresh(String key) => _freshUntil[key]?.isAfter(_now()) ?? false;

  static String _freshKey(String kind, BookingStatusFilter filter) =>
      '$kind:${filter.name}';

  /// Lists already known to be out of date: that they changed is no news.
  final Set<String> _outdated = <String>{};

  /// Forgets that anything of [kind] was read, [except] one status.
  void _expire(String kind, {BookingStatusFilter? except}) {
    for (final BookingStatusFilter filter in BookingStatusFilter.values) {
      if (filter == except) continue;
      _freshUntil.remove(_freshKey(kind, filter));
      _outdated.add(_freshKey(kind, filter));
    }
  }

  /// A booking changed its status: other tabs are out of date, and so are
  /// their numbers, unless the whole list is here to count from.
  void _onMoved(
    Emitter<BookingState> emit,
    String kind,
    BookingStatusFilter onScreen,
  ) {
    _expire(kind, except: onScreen);
    final bool mine = kind == 'mine';
    final Map<BookingStatusFilter, int> counts = <BookingStatusFilter, int>{
      ...?_countsOf(_listOf(kind, BookingStatusFilter.all)),
      onScreen: _listOf(kind, onScreen).total,
    };
    emit(
      mine
          ? state.copyWith(myCounts: counts)
          : state.copyWith(futsalCounts: counts),
    );
  }

  BookingListSlice _listOf(String kind, BookingStatusFilter filter) =>
      kind == 'mine' ? state.mySlice(filter) : state.futsalSlice(filter);

  BookingStatusFilter _selectedOf(String kind) =>
      kind == 'mine' ? state.mySelectedFilter : state.futsalSelectedFilter;

  /// How many of each status there are, when [all] is every booking.
  static Map<BookingStatusFilter, int>? _countsOf(BookingListSlice all) {
    if (all.loadStatus != BookingLoadStatus.success ||
        all.hasMorePages ||
        all.bookings.length != all.total) {
      return null;
    }
    final Map<BookingStatusFilter, int> counts = <BookingStatusFilter, int>{
      for (final BookingStatusFilter filter in BookingStatusFilter.values)
        filter: 0,
      BookingStatusFilter.all: all.total,
    };
    for (final BookingModel booking in all.bookings) {
      counts.update(
        BookingStatusFilter.of(booking.status),
        (int count) => count + 1,
      );
    }
    return counts;
  }

  Future<void> _onReload(
    ReloadBookingsEvent event,
    Emitter<BookingState> emit,
  ) async {
    final String kind = event.mine ? 'mine' : 'futsal';
    _expire(kind);
    _staleSearch.add(kind);
    // Right here rather than as another event, so that a tab opened in the
    // same moment finds it on its way and does not ask as well.
    await (event.mine
        ? _onFetchMyBookings(
            FetchMyBookingsEvent(filter: event.filter, force: true),
            emit,
          )
        : _onFetchFutsalBookings(
            FetchFutsalBookingsEvent(filter: event.filter, force: true),
            emit,
          ));
  }

  static const int _perPage = BookingListSlice.pageSize;

  final Set<String> _inFlight = <String>{};

  /// Goes up each time a list's filters change. A reply that set out under an
  /// older number answers the old filters, so it is dropped.
  final Map<String, int> _filterVersion = <String, int>{};

  final Set<String> _refetchAfterInFlight = <String>{};

  /// Selects [filter] at once, and waits for the choice to rest when it has to
  /// be read. False when there is nothing to read after all.
  Future<bool> _land(
    Emitter<BookingState> emit, {
    required String kind,
    required BookingStatusFilter filter,
  }) async {
    final bool mine = kind == 'mine';
    BookingStatusFilter selected() =>
        mine ? state.mySelectedFilter : state.futsalSelectedFilter;
    BookingListSlice slice() =>
        mine ? state.mySlice(filter) : state.futsalSlice(filter);
    bool known() => !slice().isIdle && _isFresh(_freshKey(kind, filter));

    if (selected() != filter) {
      emit(
        mine
            ? state.copyWith(mySelectedFilter: filter)
            : state.copyWith(futsalSelectedFilter: filter),
      );
    }
    if (!known()) await Future<void>.delayed(_settleFor);
    if (emit.isDone || selected() != filter) return false;
    if (!known()) return true;
    await _searchOn(emit, kind);
    return false;
  }

  FutureOr<void> _onFetchMyBookings(
    FetchMyBookingsEvent event,
    Emitter<BookingState> emit,
  ) => _fetch(
    emit: emit,
    kind: 'mine',
    filter: event.filter,
    select: event.select,
    force: event.force,
    silent: event.silent,
    loadMore: event.loadMore,
    selected: state.mySelectedFilter,
    sliceOf: (BookingStatusFilter filter) => state.mySlice(filter),
    selectFilter: (BookingStatusFilter filter) =>
        state.copyWith(mySelectedFilter: filter),
    writeSlice: (BookingStatusFilter filter, BookingListSlice slice) =>
        state.withMySlice(filter, slice),
    dateFilter: state.myDateFilter,
    order: state.myOrder,
    request: (BookingStatusFilter filter, BookingListSlice? after) => _read(
      mine: true,
      after: after,
      query: BookingListQuery(
        page: 1,
        perPage: _perPage,
        status: filter.query,
        dateFilter: state.myDateFilter,
        order: state.myOrder,
      ),
    ),
  );

  FutureOr<void> _onFetchFutsalBookings(
    FetchFutsalBookingsEvent event,
    Emitter<BookingState> emit,
  ) => _fetch(
    emit: emit,
    kind: 'futsal',
    filter: event.filter,
    select: event.select,
    force: event.force,
    silent: event.silent,
    loadMore: event.loadMore,
    selected: state.futsalSelectedFilter,
    sliceOf: (BookingStatusFilter filter) => state.futsalSlice(filter),
    selectFilter: (BookingStatusFilter filter) =>
        state.copyWith(futsalSelectedFilter: filter),
    writeSlice: (BookingStatusFilter filter, BookingListSlice slice) =>
        state.withFutsalSlice(filter, slice),
    dateFilter: state.futsalDateFilter,
    order: state.futsalOrder,
    request: (BookingStatusFilter filter, BookingListSlice? after) => _read(
      mine: false,
      after: after,
      query: BookingListQuery(
        page: 1,
        perPage: _perPage,
        status: filter.query,
        dateFilter: state.futsalDateFilter,
        order: state.futsalOrder,
        venueTypeId: state.futsalVenueTypeId,
      ),
    ),
  );

  /// The first page of [query], or the one that follows [after].
  ///
  /// The server only sorts one way or the other, so "nearest first" starts at
  /// the far end. When that page reaches back past today, everything ahead is
  /// in it and nothing else is needed. Otherwise the list is read from today
  /// on, and through the past after that.
  Future<Either<AppException, _Read>> _read({
    required bool mine,
    required BookingListQuery query,
    BookingListSlice? after,
  }) async {
    Future<Either<AppException, PaginatedBookings>> ask(BookingListQuery q) =>
        mine ? _useCase.getMyBookings(q) : _useCase.getFutsalBookings(q);

    if (after != null) {
      final (BookingPart part, int page) = after.next;
      final DateTime? day = after.splitOn;
      if (part == BookingPart.whole || day == null) {
        return (await ask(
          query.copyWith(page: page),
        )).map((PaginatedBookings p) => (p, BookingPart.whole, null));
      }
      return (await ask(_partOf(query, part, day).copyWith(page: page))).map(
        (PaginatedBookings p) => (
          _within(
            p,
            query,
            part,
            day,
            total: after.total,
            held: after.bookings.length,
          ),
          part,
          day,
        ),
      );
    }

    final Either<AppException, PaginatedBookings> first = await ask(query);
    final PaginatedBookings? whole = first.fold((_) => null, (p) => p);
    if (whole == null) return first.map((p) => (p, BookingPart.whole, null));
    final _Read asIs = (whole, BookingPart.whole, null);
    final DateTime moment = _now();
    final DateTime today = DateTime(moment.year, moment.month, moment.day);
    bool isOver(BookingModel booking) => booking.date.isBefore(today);
    if (query.order != BookingDateOrder.descending ||
        query.dateFilter.mode == BookingDateMode.day ||
        !whole.hasMorePages ||
        whole.items.isEmpty ||
        whole.items.any(isOver)) {
      return right(asIs);
    }
    return (await ask(_partOf(query, BookingPart.ahead, today))).map(
      // Not what was asked for: better the plain list than one with gaps.
      (PaginatedBookings near) => near.items.isEmpty || near.items.any(isOver)
          ? asIs
          : (
              _within(
                near,
                query,
                BookingPart.ahead,
                today,
                total: whole.total,
                held: 0,
              ),
              BookingPart.ahead,
              today,
            ),
    );
  }

  static bool _hasOver(BookingListQuery query, DateTime day) =>
      query.dateFilter.from?.isBefore(day) ?? true;

  /// [query] for one part of its dates only.
  static BookingListQuery _partOf(
    BookingListQuery query,
    BookingPart part,
    DateTime day,
  ) {
    final BookingDateFilter dates = query.dateFilter;
    return part == BookingPart.ahead
        ? query.copyWith(
            dateFilter: BookingDateFilter.range(
              from: _hasOver(query, day) ? day : dates.from,
              to: dates.to,
            ),
            order: BookingDateOrder.ascending,
          )
        : query.copyWith(
            dateFilter: BookingDateFilter.range(
              from: dates.from,
              to: DateTime(day.year, day.month, day.day - 1),
            ),
            order: BookingDateOrder.descending,
          );
  }

  /// [page] of one part, telling the [total] of the whole list and whether any
  /// of that is still to be read. [held] rows were here before it.
  static PaginatedBookings _within(
    PaginatedBookings page,
    BookingListQuery query,
    BookingPart part,
    DateTime day, {
    required int total,
    required int held,
  }) => PaginatedBookings(
    items: page.items,
    currentPage: page.currentPage,
    lastPage: page.hasMorePages
        ? math.max(page.lastPage, page.currentPage + 1)
        : page.currentPage,
    perPage: page.perPage,
    total: total,
    hasMorePages:
        page.hasMorePages ||
        (part == BookingPart.ahead &&
            _hasOver(query, day) &&
            held + page.items.length < total),
  );

  /// Newest search request per list; the answer to an older one is dropped.
  final Map<String, int> _searchRequest = <String, int>{};

  /// Lists whose bookings changed since the server last searched them.
  final Set<String> _staleSearch = <String>{};

  BookingSearch _searchOf(String kind) =>
      kind == 'mine' ? state.mySearch : state.futsalSearch;

  void _emitSearch(
    Emitter<BookingState> emit,
    String kind,
    BookingSearch search,
  ) => emit(
    kind == 'mine'
        ? state.copyWith(mySearch: search)
        : state.copyWith(futsalSearch: search),
  );

  /// Looks for [query] from the start, forgetting what was found before.
  void _restartSearch(Emitter<BookingState> emit, String kind, String query) {
    _searchRequest[kind] = (_searchRequest[kind] ?? 0) + 1;
    _staleSearch.remove(kind);
    _emitSearch(
      emit,
      kind,
      BookingSearch(query: query, filter: _selectedOf(kind)),
    );
  }

  Future<void> _onSearch(
    SearchBookingsEvent event,
    Emitter<BookingState> emit,
  ) async {
    final String kind = event.mine ? 'mine' : 'futsal';
    final String query = event.query.trim();
    if (query == _searchOf(kind).query) return;
    _restartSearch(emit, kind, query);
    await _searchOn(emit, kind);
  }

  Future<void> _onSearchOlder(
    SearchOlderBookingsEvent event,
    Emitter<BookingState> emit,
  ) async {
    final String kind = event.mine ? 'mine' : 'futsal';
    final BookingSearch search = _searchOf(kind);
    if (search.query.isEmpty || search.found.isBusy) return;
    await _askSearch(emit, kind, more: search.found.currentPage > 0);
  }

  /// Asks the server for what is searched, unless it has answered already or
  /// is about to.
  Future<void> _searchOn(Emitter<BookingState> emit, String kind) async {
    if (_searchOf(kind).query.isEmpty) return;
    final BookingStatusFilter filter = _selectedOf(kind);
    if (_searchOf(kind).filter != filter) {
      _restartSearch(emit, kind, _searchOf(kind).query);
    }
    if (!_searchOf(kind).found.isIdle && !_staleSearch.contains(kind)) return;
    await _askSearch(emit, kind, more: false);
  }

  Future<void> _askSearch(
    Emitter<BookingState> emit,
    String kind, {
    required bool more,
  }) async {
    final bool mine = kind == 'mine';
    final int request = (_searchRequest[kind] ?? 0) + 1;
    _searchRequest[kind] = request;
    _staleSearch.remove(kind);
    final BookingSearch search = _searchOf(kind);
    final BookingListQuery query = BookingListQuery(
      page: 1,
      perPage: _perPage,
      status: search.filter.query,
      dateFilter: mine ? state.myDateFilter : state.futsalDateFilter,
      order: mine ? state.myOrder : state.futsalOrder,
      venueTypeId: mine ? null : state.futsalVenueTypeId,
      search: search.query,
    );
    _emitSearch(
      emit,
      kind,
      search.withFound(
        search.found.copyWith(
          loadStatus: search.found.bookings.isEmpty
              ? BookingLoadStatus.loading
              : null,
          isRefreshing: !more,
          isLoadingMore: more,
          loadMoreFailed: false,
          clearError: true,
        ),
      ),
    );

    Either<AppException, _Read> result;
    try {
      result = await _read(
        mine: mine,
        query: query,
        after: more ? search.found : null,
      );
    } catch (error) {
      result = left(_asException(error));
    }
    if (emit.isDone || request != _searchRequest[kind]) return;

    final BookingListSlice found = _searchOf(kind).found;
    _emitSearch(
      emit,
      kind,
      search.withFound(
        result.fold(
          (AppException error) => found.copyWith(
            loadStatus: found.bookings.isEmpty
                ? BookingLoadStatus.failure
                : BookingLoadStatus.success,
            error: error.errorMessage,
            isRefreshing: false,
            isLoadingMore: false,
            loadMoreFailed: true,
          ),
          (_Read read) {
            final (PaginatedBookings next, BookingPart part, DateTime? day) =
                read;
            return BookingListSlice(
              loadStatus: BookingLoadStatus.success,
              bookings: more
                  ? _mergeBookings(found.bookings, next.items)
                  : next.items,
              currentPage: more ? search.found.next.$2 : 1,
              lastPage: next.lastPage,
              total: next.total,
              hasMorePages: next.hasMorePages && next.items.isNotEmpty,
              part: part,
              splitOn: day,
            );
          },
        ),
      ),
    );
  }

  Future<void> _onApplyMyFilters(
    ApplyMyBookingsFiltersEvent event,
    Emitter<BookingState> emit,
  ) => _applyFilters(
    emit: emit,
    kind: 'mine',
    changed:
        event.dateFilter != state.myDateFilter || event.order != state.myOrder,
    next: () => state.copyWith(
      myDateFilter: event.dateFilter,
      myOrder: event.order,
      myLists: const <BookingStatusFilter, BookingListSlice>{},
      myCounts: const <BookingStatusFilter, int>{},
    ),
    refetch: (BookingStatusFilter filter) =>
        add(FetchMyBookingsEvent(filter: filter, force: true)),
    selected: () => state.mySelectedFilter,
  );

  Future<void> _onApplyFutsalFilters(
    ApplyFutsalBookingsFiltersEvent event,
    Emitter<BookingState> emit,
  ) => _applyFilters(
    emit: emit,
    kind: 'futsal',
    changed:
        event.dateFilter != state.futsalDateFilter ||
        event.order != state.futsalOrder ||
        event.venueTypeId != state.futsalVenueTypeId,
    next: () => state.copyWith(
      futsalDateFilter: event.dateFilter,
      futsalOrder: event.order,
      futsalVenueTypeId: event.venueTypeId,
      clearFutsalVenueTypeId: event.venueTypeId == null,
      futsalLists: const <BookingStatusFilter, BookingListSlice>{},
      futsalCounts: const <BookingStatusFilter, int>{},
    ),
    refetch: (BookingStatusFilter filter) =>
        add(FetchFutsalBookingsEvent(filter: filter, force: true)),
    selected: () => state.futsalSelectedFilter,
  );

  Future<void> _onDecide(
    DecideFutsalBookingEvent event,
    Emitter<BookingState> emit,
  ) async {
    final int id = event.booking.id;
    // One decision per booking: a repeat tap must not send a second request.
    if (state.decidingIds.contains(id)) return;
    emit(
      state.copyWith(
        decidingIds: <int>{...state.decidingIds, id},
        clearDecision: true,
      ),
    );

    String? error;
    try {
      final Either<AppException, BookingModel?> result = event.accept
          ? await _useCase.acceptBooking(bookingId: id)
          : await _useCase.rejectBooking(bookingId: id, note: event.note);
      error = result.fold((AppException e) => e.errorMessage, (_) => null);
    } catch (e) {
      error = _asException(e).errorMessage;
    }
    if (error == null) {
      add(
        FutsalBookingUpdatedEvent(
          event.booking.copyWith(
            status: event.accept
                ? BookingStatus.confirmed
                : BookingStatus.rejected,
          ),
        ),
      );
    }
    emit(
      state.copyWith(
        decidingIds: <int>{...state.decidingIds}..remove(id),
        decision: BookingDecision(
          bookingId: id,
          accepted: event.accept,
          error: error,
        ),
      ),
    );
  }

  void _onFutsalBookingUpdated(
    FutsalBookingUpdatedEvent event,
    Emitter<BookingState> emit,
  ) {
    final Map<BookingStatusFilter, BookingListSlice> next =
        <BookingStatusFilter, BookingListSlice>{};
    final BookingListSlice found = state.futsalSearch.found;
    final BookingModel? known = state.futsalLists.values
        .followedBy(<BookingListSlice>[found])
        .expand((BookingListSlice slice) => slice.bookings)
        .where((BookingModel booking) => booking.id == event.booking.id)
        .firstOrNull;
    final BookingStatusFilter bookingFilter = BookingStatusFilter.of(
      event.booking.status,
    );

    for (final MapEntry<BookingStatusFilter, BookingListSlice> entry
        in state.futsalLists.entries) {
      final BookingStatusFilter filter = entry.key;
      final BookingListSlice slice = entry.value;
      final bool belongs =
          filter == BookingStatusFilter.all || filter == bookingFilter;
      final List<BookingModel> rows = slice.bookings.toList();
      int total = slice.total;
      final int at = rows.indexWhere(
        (BookingModel booking) => booking.id == event.booking.id,
      );
      if (at >= 0) {
        // In its own place: the rest of the list does not move.
        if (belongs) {
          rows[at] = event.booking;
        } else {
          rows.removeAt(at);
          total = math.max(0, total - 1);
        }
      } else if (filter == BookingStatusFilter.all && known == null) {
        rows.insert(0, event.booking);
      }
      next[filter] = slice.copyWith(
        bookings: rows,
        total: total,
        clearError: true,
      );
    }

    final BookingStatusFilter from = BookingStatusFilter.of(known?.status);
    final bool moved = known != null && from != bookingFilter;
    emit(
      state.copyWith(
        futsalLists: next,
        futsalSearch: state.futsalSearch.withFound(
          found.copyWith(
            bookings: <BookingModel>[
              for (final BookingModel row in found.bookings)
                if (row.id != event.booking.id)
                  row
                else if (state.futsalSearch.filter == BookingStatusFilter.all ||
                    state.futsalSearch.filter == bookingFilter)
                  event.booking,
            ],
          ),
        ),
        // One fewer there, one more here: no need to ask for that.
        futsalCounts: moved
            ? state.futsalCounts.map(
                (BookingStatusFilter filter, int count) => MapEntry(
                  filter,
                  filter == from
                      ? math.max(0, count - 1)
                      : filter == bookingFilter
                      ? count + 1
                      : count,
                ),
              )
            : null,
        refreshTick: state.refreshTick + 1,
      ),
    );
    if (moved || known == null) {
      _expire('futsal', except: state.futsalSelectedFilter);
    }
  }

  Future<void> _applyFilters({
    required Emitter<BookingState> emit,
    required String kind,
    required bool changed,
    required BookingState Function() next,
    required void Function(BookingStatusFilter) refetch,
    required BookingStatusFilter Function() selected,
  }) async {
    if (!changed) return;
    // Anything still in flight answers the old query, so its result must not
    // be written into the new one's slices.
    _filterVersion[kind] = (_filterVersion[kind] ?? 0) + 1;
    _expire(kind);
    final int version = _filterVersion[kind]!;
    emit(next());
    _restartSearch(emit, kind, _searchOf(kind).query);
    await Future<void>.delayed(_settleFor);
    if (isClosed || version != _filterVersion[kind]) return;
    refetch(selected());
  }

  Future<void> _fetch({
    required Emitter<BookingState> emit,
    required String kind,
    required BookingStatusFilter? filter,
    required bool select,
    required bool force,
    required bool silent,
    required bool loadMore,
    required BookingStatusFilter selected,
    required BookingListSlice Function(BookingStatusFilter) sliceOf,
    required BookingState Function(BookingStatusFilter) selectFilter,
    required BookingState Function(BookingStatusFilter, BookingListSlice)
    writeSlice,
    required BookingDateFilter dateFilter,
    required BookingDateOrder order,
    required Future<Either<AppException, _Read>> Function(
      BookingStatusFilter filter,
      BookingListSlice? after,
    )
    request,
  }) async {
    final BookingStatusFilter target = filter ?? selected;

    // Selecting is immediate and never waits on the network: the page swipes to
    // a status that already holds rows and shows them at once.
    if (select && force && target != selected) {
      emit(selectFilter(target));
    }

    BookingListSlice slice = sliceOf(target);

    // Landing on a status read a moment ago shows what is known; one read
    // longer ago is read again behind its rows. `force` (pull-to-refresh, a
    // retry, a change) and `loadMore` always go out.
    if (select &&
        !force &&
        !loadMore &&
        !await _land(emit, kind: kind, filter: target)) {
      return;
    }
    slice = sliceOf(target);

    if (loadMore && (!slice.hasMorePages || slice.isLoadingMore)) return;

    // One request per status at a time. Swiping back and forth, or landing on a
    // page the tab-visible refresh is already loading, must not stack requests
    // — the last one to answer would otherwise decide what is on screen.
    final (BookingPart, int) asked = loadMore
        ? slice.next
        : (BookingPart.whole, 1);
    final int page = asked.$2;
    final int version = _filterVersion[kind] ?? 0;
    final String key = '$kind:$version:${target.name}:${asked.$1.name}:$page';
    if (_inFlight.contains(key)) {
      if (force && !select && !loadMore) _refetchAfterInFlight.add(key);
      return;
    }
    if (loadMore) {
      emit(
        writeSlice(
          target,
          slice.copyWith(isLoadingMore: true, clearError: true),
        ),
      );
    } else if (slice.bookings.isNotEmpty) {
      // Rows already on screen stay there while the new ones are fetched; the
      // page shows a slim progress line instead of blanking to a skeleton.
      //
      // This holds for *every* refetch over rows, not just the ones that asked
      // to be silent. Blanking to the skeleton swaps the ListView out for a
      // different widget, which destroys its ScrollPosition — and a refetch
      // lands most often right in the middle of the pull-to-refresh drag that
      // started it. The replacement position came back (via the page's
      // PageStorageKey) holding the drag's overscroll offset but with no drag
      // and no spring left to carry it home, so the list stayed frozen
      // hundreds of pixels down the screen with the refresh spinner stuck.
      emit(
        writeSlice(
          target,
          slice.copyWith(isRefreshing: true, clearError: true),
        ),
      );
    } else {
      // Nothing to keep — the skeleton is the honest state.
      emit(
        writeSlice(
          target,
          slice.copyWith(
            loadStatus: BookingLoadStatus.loading,
            clearError: true,
          ),
        ),
      );
    }

    _inFlight.add(key);
    Either<AppException, _Read> result;
    try {
      result = await request(target, loadMore ? slice : null);
    } catch (error) {
      // Anything the layers below fail to turn into a Left (a socket drop, a
      // token-refresh crash) would otherwise escape this handler and leave the
      // status on `loading` — an endless skeleton with no way back. Surface it
      // as a failure so the list shows its error view with a retry.
      result = left(_asException(error));
    } finally {
      _inFlight.remove(key);
    }

    if (version != (_filterVersion[kind] ?? 0)) {
      _refetchAfterInFlight.remove(key);
      return;
    }

    final AppException? refusal = result.fold((AppException e) => e, (_) {
      return null;
    });
    if (refusal is TooManyRequestsException) {
      // Asking again at once would only be refused again.
      _freshUntil[_freshKey(kind, target)] = _now().add(
        refusal.retryAfter ?? _defaultPause,
      );
    } else if (refusal == null && !loadMore) {
      _freshUntil[_freshKey(kind, target)] = _now().add(_freshFor);
    }

    slice = sliceOf(target);
    final BookingListSlice before = slice;
    if (loadMore && slice.next != asked) {
      // The list was read anew meanwhile; this page no longer follows its end.
      emit(writeSlice(target, slice.copyWith(isLoadingMore: false)));
      return;
    }
    result.fold(
      (error) => emit(
        writeSlice(
          target,
          slice.copyWith(
            // A failed *next* page — or a failed refresh over rows already on
            // screen — leaves those rows alone. Only a load with nothing behind
            // it falls back to the error view.
            loadStatus: loadMore || slice.bookings.isNotEmpty
                ? BookingLoadStatus.success
                : BookingLoadStatus.failure,
            error: error.errorMessage,
            isLoadingMore: false,
            isRefreshing: false,
            loadMoreFailed: loadMore,
          ),
        ).copyWith(refreshTick: state.refreshTick + 1),
      ),
      (_Read read) {
        final (PaginatedBookings pageResult, BookingPart part, DateTime? day) =
            read;
        final List<BookingModel> rows = loadMore
            ? _mergeBookings(slice.bookings, pageResult.items)
            : pageResult.items;

        // A next page has to actually move the list on. A server that echoes
        // the page it was already given — or reports `has_more_pages` with a
        // `current_page` that never advances — otherwise leaves the list short
        // with `hasMorePages` still set, and the scroll listener sees room
        // below it and asks for the same page again on the very next frame:
        // a request and a full list rebuild every frame, for as long as the
        // page is on screen. That is the lock-up, so pagination ends here
        // instead.
        final bool advanced =
            !loadMore ||
            page == 1 ||
            (pageResult.currentPage > slice.currentPage &&
                rows.length > slice.bookings.length);

        emit(
          writeSlice(
                target,
                slice.copyWith(
                  loadStatus: BookingLoadStatus.success,
                  bookings: rows,
                  // Never step the cursor backwards on a load-more that the server
                  // answered with a stale page — the next request would repeat it.
                  currentPage:
                      loadMore &&
                          part == slice.part &&
                          pageResult.currentPage < slice.currentPage
                      ? slice.currentPage
                      : pageResult.currentPage,
                  lastPage: pageResult.lastPage,
                  total: pageResult.total,
                  hasMorePages: advanced && pageResult.hasMorePages,
                  isLoadingMore: false,
                  isRefreshing: false,
                  loadMoreFailed: false,
                  clearError: true,
                  part: part,
                  splitOn: day,
                ),
              )
              .withCounts(<BookingStatusFilter, int>{
                target: pageResult.total,
              }, mine: kind == 'mine')
              .copyWith(refreshTick: state.refreshTick + 1),
        );
        if (target == BookingStatusFilter.all) {
          final Map<BookingStatusFilter, int>? counts = _countsOf(
            sliceOf(target),
          );
          if (counts != null) {
            emit(state.withCounts(counts, mine: kind == 'mine'));
          }
        }
      },
    );

    if (refusal == null && !loadMore) {
      final bool expected = _outdated.remove(_freshKey(kind, target));
      if (!expected && _hasMoved(before, sliceOf(target))) {
        _onMoved(emit, kind, target);
      }
    }

    if (_refetchAfterInFlight.remove(key)) {
      await _fetch(
        emit: emit,
        kind: kind,
        filter: target,
        select: false,
        force: true,
        silent: true,
        loadMore: false,
        selected: selected,
        sliceOf: sliceOf,
        selectFilter: selectFilter,
        writeSlice: writeSlice,
        dateFilter: dateFilter,
        order: order,
        request: request,
      );
      return;
    }
    // Also when the list could not be read: the search is asked on its own.
    if (target == _selectedOf(kind)) {
      await _searchOn(emit, kind);
    }
  }

  /// Whether reading a list again showed bookings come, gone or in another
  /// status. Its first reading tells nothing.
  static bool _hasMoved(BookingListSlice before, BookingListSlice after) {
    if (before.bookings.isEmpty && before.currentPage == 0) return false;
    if (before.total != after.total) return true;
    final Map<int, BookingStatus> known = <int, BookingStatus>{
      for (final BookingModel booking in before.bookings)
        booking.id: booking.status,
    };
    return after.bookings.any(
      (BookingModel booking) =>
          known[booking.id] != null && known[booking.id] != booking.status,
    );
  }

  List<BookingModel> _mergeBookings(
    List<BookingModel> existing,
    List<BookingModel> incoming,
  ) {
    final Map<int, BookingModel> byId = <int, BookingModel>{
      for (final BookingModel booking in existing) booking.id: booking,
      for (final BookingModel booking in incoming) booking.id: booking,
    };
    return byId.values.toList(growable: false);
  }

  AppException _asException(Object error) {
    if (error is AppException && error.errorMessage.trim().isNotEmpty) {
      return error;
    }
    final String message = error is SocketException || error is TimeoutException
        ? StringConstants.noInternetCheckNetwork
        : StringConstants.somethingWentWrongLoadingBookings;
    return DefaultException(errorMessage: message, statusCode: 0);
  }
}
