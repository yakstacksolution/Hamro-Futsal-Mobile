part of 'booking_bloc.dart';

abstract class BookingEvent extends Equatable {
  const BookingEvent();

  @override
  List<Object?> get props => <Object?>[];
}

class FetchMyBookingsEvent extends BookingEvent {
  const FetchMyBookingsEvent({
    this.silent = false,
    this.loadMore = false,
    this.filter,
    this.select = false,
    this.force = false,
  });

  const FetchMyBookingsEvent.select(
    BookingStatusFilter filter, {
    bool force = false,
  }) : this(filter: filter, select: true, force: force, silent: true);

  final bool silent;
  final bool loadMore;
  final BookingStatusFilter? filter;

  final bool select;

  final bool force;

  @override
  List<Object?> get props => <Object?>[silent, loadMore, filter, select, force];
}

class FetchFutsalBookingsEvent extends BookingEvent {
  const FetchFutsalBookingsEvent({
    this.silent = false,
    this.loadMore = false,
    this.filter,
    this.select = false,
    this.force = false,
  });

  const FetchFutsalBookingsEvent.select(
    BookingStatusFilter filter, {
    bool force = false,
  }) : this(filter: filter, select: true, force: force, silent: true);

  final bool silent;
  final bool loadMore;
  final BookingStatusFilter? filter;
  final bool select;
  final bool force;

  @override
  List<Object?> get props => <Object?>[silent, loadMore, filter, select, force];
}

class ApplyMyBookingsFiltersEvent extends BookingEvent {
  const ApplyMyBookingsFiltersEvent({
    required this.dateFilter,
    required this.order,
  });

  final BookingDateFilter dateFilter;
  final BookingDateOrder order;

  @override
  List<Object?> get props => <Object?>[dateFilter, order];
}

class ApplyFutsalBookingsFiltersEvent extends BookingEvent {
  const ApplyFutsalBookingsFiltersEvent({
    required this.dateFilter,
    required this.order,
    this.venueTypeId,
  });

  final BookingDateFilter dateFilter;
  final BookingDateOrder order;

  /// The whole filter is replaced, so null means every venue type.
  final int? venueTypeId;

  @override
  List<Object?> get props => <Object?>[dateFilter, order, venueTypeId];
}

/// The user asked for the latest, or something new is known to be there: reads
/// [filter] again and lets every other status of the list be read again too.
class ReloadBookingsEvent extends BookingEvent {
  const ReloadBookingsEvent({required this.mine, this.filter});

  final bool mine;

  /// Null for the selected one.
  final BookingStatusFilter? filter;

  @override
  List<Object?> get props => <Object?>[mine, filter];
}

/// What is being looked for in a list; empty when the search is over. The
/// server is asked only when nothing already here matches.
class SearchBookingsEvent extends BookingEvent {
  const SearchBookingsEvent({required this.mine, required this.query});

  final bool mine;
  final String query;

  @override
  List<Object?> get props => <Object?>[mine, query];
}

/// The next page of what the server finds for the search, or the first one.
class SearchOlderBookingsEvent extends BookingEvent {
  const SearchOlderBookingsEvent({required this.mine});

  final bool mine;

  @override
  List<Object?> get props => <Object?>[mine];
}

class FutsalBookingUpdatedEvent extends BookingEvent {
  const FutsalBookingUpdatedEvent(this.booking);

  final BookingModel booking;

  @override
  List<Object?> get props => <Object?>[booking];
}

/// The vendor accepts or declines a pending booking from the list.
class DecideFutsalBookingEvent extends BookingEvent {
  const DecideFutsalBookingEvent(
    this.booking, {
    required this.accept,
    this.note,
  });

  final BookingModel booking;
  final bool accept;
  final String? note;

  @override
  List<Object?> get props => <Object?>[booking, accept, note];
}
