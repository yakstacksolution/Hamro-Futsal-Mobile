part of 'booking_bloc.dart';

enum BookingLoadStatus { idle, loading, success, failure }

enum BookingStatusFilter {
  all,
  pending,
  confirmed,
  completed,
  cancelled,
  rejected;

  BookingStatus? get status => switch (this) {
    BookingStatusFilter.all => null,
    BookingStatusFilter.pending => BookingStatus.pending,
    BookingStatusFilter.confirmed => BookingStatus.confirmed,
    BookingStatusFilter.completed => BookingStatus.completed,
    BookingStatusFilter.cancelled => BookingStatus.cancelled,
    BookingStatusFilter.rejected => BookingStatus.rejected,
  };

  String get query => switch (this) {
    BookingStatusFilter.all => 'all',
    BookingStatusFilter.pending => 'pending',
    BookingStatusFilter.confirmed => 'confirmed',
    BookingStatusFilter.completed => 'completed',
    BookingStatusFilter.cancelled => 'cancelled',
    BookingStatusFilter.rejected => 'rejected',
  };

  static BookingStatusFilter of(BookingStatus? status) => switch (status) {
    null => BookingStatusFilter.all,
    BookingStatus.pending => BookingStatusFilter.pending,
    BookingStatus.confirmed => BookingStatusFilter.confirmed,
    BookingStatus.completed => BookingStatusFilter.completed,
    BookingStatus.cancelled => BookingStatusFilter.cancelled,
    BookingStatus.rejected => BookingStatusFilter.rejected,
  };
}

/// What the pages of a list run through. Nearest first, a list with more ahead
/// than one page holds is read in two parts: from today on, then back through
/// what is over.
enum BookingPart { whole, ahead, over }

final class BookingListSlice extends Equatable {
  const BookingListSlice({
    this.loadStatus = BookingLoadStatus.idle,
    this.bookings = const <BookingModel>[],
    this.error,
    this.currentPage = 0,
    this.lastPage = 1,
    this.total = 0,
    this.hasMorePages = false,
    this.isLoadingMore = false,
    this.isRefreshing = false,
    this.loadMoreFailed = false,
    this.part = BookingPart.whole,
    this.splitOn,
  });

  /// Large enough that one request opens most lists whole.
  static const int pageSize = 50;

  final BookingLoadStatus loadStatus;
  final List<BookingModel> bookings;
  final String? error;

  /// The last page read, and how many there are, of [part].
  final int currentPage;
  final int lastPage;

  /// Of the whole list, whatever [part] is being read.
  final int total;
  final bool hasMorePages;
  final bool isLoadingMore;

  final bool isRefreshing;

  final bool loadMoreFailed;

  final BookingPart part;

  /// The day the parts meet on, unless the list is read whole.
  final DateTime? splitOn;

  /// Where reading goes on.
  (BookingPart, int) get next =>
      part == BookingPart.ahead && currentPage >= lastPage
      ? (BookingPart.over, 1)
      : (part, currentPage + 1);

  bool get isIdle => loadStatus == BookingLoadStatus.idle;

  bool get isBusy =>
      isRefreshing || isLoadingMore || loadStatus == BookingLoadStatus.loading;

  BookingListSlice copyWith({
    BookingLoadStatus? loadStatus,
    List<BookingModel>? bookings,
    String? error,
    bool clearError = false,
    int? currentPage,
    int? lastPage,
    int? total,
    bool? hasMorePages,
    bool? isLoadingMore,
    bool? isRefreshing,
    bool? loadMoreFailed,
    BookingPart? part,
    DateTime? splitOn,
  }) => BookingListSlice(
    loadStatus: loadStatus ?? this.loadStatus,
    bookings: bookings ?? this.bookings,
    error: clearError ? null : error ?? this.error,
    currentPage: currentPage ?? this.currentPage,
    lastPage: lastPage ?? this.lastPage,
    total: total ?? this.total,
    hasMorePages: hasMorePages ?? this.hasMorePages,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    isRefreshing: isRefreshing ?? this.isRefreshing,
    loadMoreFailed: loadMoreFailed ?? this.loadMoreFailed,
    part: part ?? this.part,
    splitOn: splitOn ?? this.splitOn,
  );

  @override
  List<Object?> get props => <Object?>[
    loadStatus,
    bookings,
    error,
    currentPage,
    lastPage,
    total,
    hasMorePages,
    isLoadingMore,
    isRefreshing,
    loadMoreFailed,
    part,
    splitOn,
  ];
}

/// What a list is being searched for, and what the server found for it. The
/// rows of the list itself are matched on the device and are not in here.
final class BookingSearch extends Equatable {
  const BookingSearch({
    this.query = '',
    this.filter = BookingStatusFilter.all,
    this.found = const BookingListSlice(),
  });

  final String query;

  /// The status it is looked for in.
  final BookingStatusFilter filter;

  /// Idle until the server is asked.
  final BookingListSlice found;

  BookingSearch withFound(BookingListSlice found) =>
      BookingSearch(query: query, filter: filter, found: found);

  @override
  List<Object?> get props => <Object?>[query, filter, found];
}

/// How the last accept or decline from the list ended.
final class BookingDecision extends Equatable {
  const BookingDecision({
    required this.bookingId,
    required this.accepted,
    this.error,
  });

  final int bookingId;
  final bool accepted;

  /// Null when it went through.
  final String? error;

  @override
  List<Object?> get props => <Object?>[bookingId, accepted, error];
}

final class BookingState extends Equatable {
  const BookingState({
    this.myLists = const <BookingStatusFilter, BookingListSlice>{},
    this.mySelectedFilter = BookingStatusFilter.all,
    this.futsalLists = const <BookingStatusFilter, BookingListSlice>{},
    this.futsalSelectedFilter = BookingStatusFilter.all,
    this.myDateFilter = const BookingDateFilter.all(),
    this.futsalDateFilter = const BookingDateFilter.all(),
    this.myOrder = BookingDateOrder.descending,
    this.futsalOrder = BookingDateOrder.descending,
    this.futsalVenueTypeId,
    this.myCounts = const <BookingStatusFilter, int>{},
    this.futsalCounts = const <BookingStatusFilter, int>{},
    this.mySearch = const BookingSearch(),
    this.futsalSearch = const BookingSearch(),
    this.decidingIds = const <int>{},
    this.decision,
    this.refreshTick = 0,
  });

  final Map<BookingStatusFilter, BookingListSlice> myLists;
  final BookingStatusFilter mySelectedFilter;
  final Map<BookingStatusFilter, BookingListSlice> futsalLists;
  final BookingStatusFilter futsalSelectedFilter;

  final BookingDateFilter myDateFilter;
  final BookingDateFilter futsalDateFilter;
  final BookingDateOrder myOrder;
  final BookingDateOrder futsalOrder;

  /// The venue type the vendor's list is narrowed to; null shows them all.
  final int? futsalVenueTypeId;

  /// Bookings per status under the current filters, as far as known.
  final Map<BookingStatusFilter, int> myCounts;
  final Map<BookingStatusFilter, int> futsalCounts;

  final BookingSearch mySearch;
  final BookingSearch futsalSearch;

  /// Bookings whose accept or decline is on its way.
  final Set<int> decidingIds;
  final BookingDecision? decision;

  final int refreshTick;

  BookingListSlice mySlice(BookingStatusFilter filter) =>
      myLists[filter] ?? const BookingListSlice();

  BookingListSlice futsalSlice(BookingStatusFilter filter) =>
      futsalLists[filter] ?? const BookingListSlice();

  BookingListSlice get mySelected => mySlice(mySelectedFilter);
  BookingListSlice get futsalSelected => futsalSlice(futsalSelectedFilter);

  // The selected slice under the names the rest of the app already reads, so
  // callers that only care about "the bookings on screen" stay unchanged.
  BookingLoadStatus get myBookingsStatus => mySelected.loadStatus;
  List<BookingModel> get myBookings => mySelected.bookings;
  String? get myBookingsError => mySelected.error;
  int get myCurrentPage => mySelected.currentPage;
  int get myLastPage => mySelected.lastPage;
  int get myTotal => mySelected.total;
  bool get myHasMorePages => mySelected.hasMorePages;
  bool get myIsLoadingMore => mySelected.isLoadingMore;
  bool get myIsRefreshing => mySelected.isRefreshing;
  BookingStatus? get myStatusFilter => mySelectedFilter.status;

  BookingLoadStatus get futsalBookingsStatus => futsalSelected.loadStatus;
  List<BookingModel> get futsalBookings => futsalSelected.bookings;
  String? get futsalBookingsError => futsalSelected.error;
  int get futsalCurrentPage => futsalSelected.currentPage;
  int get futsalLastPage => futsalSelected.lastPage;
  int get futsalTotal => futsalSelected.total;
  bool get futsalHasMorePages => futsalSelected.hasMorePages;
  bool get futsalIsLoadingMore => futsalSelected.isLoadingMore;
  bool get futsalIsRefreshing => futsalSelected.isRefreshing;
  BookingStatus? get futsalStatusFilter => futsalSelectedFilter.status;

  BookingState withMySlice(
    BookingStatusFilter filter,
    BookingListSlice slice,
  ) => copyWith(
    myLists: <BookingStatusFilter, BookingListSlice>{...myLists, filter: slice},
  );

  BookingState withFutsalSlice(
    BookingStatusFilter filter,
    BookingListSlice slice,
  ) => copyWith(
    futsalLists: <BookingStatusFilter, BookingListSlice>{
      ...futsalLists,
      filter: slice,
    },
  );

  BookingState withCounts(
    Map<BookingStatusFilter, int> counts, {
    required bool mine,
  }) => mine
      ? copyWith(myCounts: <BookingStatusFilter, int>{...myCounts, ...counts})
      : copyWith(
          futsalCounts: <BookingStatusFilter, int>{...futsalCounts, ...counts},
        );

  BookingState copyWith({
    Map<BookingStatusFilter, BookingListSlice>? myLists,
    BookingStatusFilter? mySelectedFilter,
    Map<BookingStatusFilter, BookingListSlice>? futsalLists,
    BookingStatusFilter? futsalSelectedFilter,
    BookingDateFilter? myDateFilter,
    BookingDateFilter? futsalDateFilter,
    BookingDateOrder? myOrder,
    BookingDateOrder? futsalOrder,
    int? futsalVenueTypeId,
    bool clearFutsalVenueTypeId = false,
    Map<BookingStatusFilter, int>? myCounts,
    Map<BookingStatusFilter, int>? futsalCounts,
    BookingSearch? mySearch,
    BookingSearch? futsalSearch,
    Set<int>? decidingIds,
    BookingDecision? decision,
    bool clearDecision = false,
    int? refreshTick,
  }) {
    return BookingState(
      myLists: myLists ?? this.myLists,
      mySelectedFilter: mySelectedFilter ?? this.mySelectedFilter,
      futsalLists: futsalLists ?? this.futsalLists,
      futsalSelectedFilter: futsalSelectedFilter ?? this.futsalSelectedFilter,
      myDateFilter: myDateFilter ?? this.myDateFilter,
      futsalDateFilter: futsalDateFilter ?? this.futsalDateFilter,
      myOrder: myOrder ?? this.myOrder,
      futsalOrder: futsalOrder ?? this.futsalOrder,
      futsalVenueTypeId: clearFutsalVenueTypeId
          ? null
          : futsalVenueTypeId ?? this.futsalVenueTypeId,
      myCounts: myCounts ?? this.myCounts,
      futsalCounts: futsalCounts ?? this.futsalCounts,
      mySearch: mySearch ?? this.mySearch,
      futsalSearch: futsalSearch ?? this.futsalSearch,
      decidingIds: decidingIds ?? this.decidingIds,
      decision: clearDecision ? null : decision ?? this.decision,
      refreshTick: refreshTick ?? this.refreshTick,
    );
  }

  @override
  List<Object?> get props => <Object?>[
    myLists,
    mySelectedFilter,
    futsalLists,
    futsalSelectedFilter,
    myDateFilter,
    futsalDateFilter,
    myOrder,
    futsalOrder,
    futsalVenueTypeId,
    myCounts,
    futsalCounts,
    mySearch,
    futsalSearch,
    decidingIds,
    decision,
    refreshTick,
  ];
}
