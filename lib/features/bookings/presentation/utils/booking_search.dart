import 'package:hamro_futsal/core/date_time/app_date_format.dart';
import 'package:hamro_futsal/features/bookings/data/model/booking_model.dart';
import 'package:hamro_futsal/features/bookings/domain/model/booking_list_query.dart';
import 'package:hamro_futsal/features/vendor_operations/domain/ops_models.dart'
    show kMinutesPerDay, parseMinuteOfDay;

// The order is part of the request now, so it lives with the rest of the
// query. Re-exported because everything that sorts already imports it here.
export 'package:hamro_futsal/features/bookings/domain/model/booking_list_query.dart'
    show BookingDateOrder;

/// Whether [query] is in what a booking says about itself: as typed, or each of
/// its words somewhere ("sunita court b"). Phone numbers match however they are
/// spaced, and a booking code with or without its #.
bool bookingMatchesSearch(BookingModel booking, String query) {
  String clean(String? value) =>
      (value ?? '').trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');
  final String wanted = clean(query).replaceFirst(RegExp('^# ?'), '');
  if (wanted.isEmpty) return true;

  final String date =
      '${booking.date.day.toString().padLeft(2, '0')}/'
      '${booking.date.month.toString().padLeft(2, '0')}/'
      '${booking.date.year}';
  final List<String> values = <String?>[
    booking.bookingRef,
    booking.futsalName,
    booking.futsalAddress,
    booking.courtName,
    booking.displayVenueType,
    booking.playerName,
    booking.playerPhone,
    booking.playerEmail,
    booking.status.value,
    booking.paymentStatus,
    booking.displayTimeRange,
    date,
    booking.date.toIso8601String(),
    // As the cards write it, in the calendar they use.
    AppDateFormat.date(booking.date),
    if (AppDateFormat.isBs) AppDateFormat.format(booking.date, 'dd/MM/yyyy'),
  ].map(clean).toList(growable: false);

  if (values.any((String value) => value.contains(wanted))) return true;
  if (booking.id > 0 && wanted == '${booking.id}') return true;

  if (RegExp(r'^\+?[\d\s()-]+$').hasMatch(wanted)) {
    final String number = _digits(wanted);
    if (number.length >= 5 && _digits(booking.playerPhone).contains(number)) {
      return true;
    }
  }

  final List<String> words = wanted.split(' ');
  if (words.length < 2) return false;
  // A single letter has to be a word of its own, or "court a" would find every
  // court.
  final Set<String> whole = <String>{
    for (final String value in values) ...value.split(RegExp(r'[\s,]+')),
  };
  return words.every(
    (String word) => word.length == 1
        ? whole.contains(word)
        : values.any((String value) => value.contains(word)),
  );
}

/// The digits of a phone number, without Nepal's country code.
String _digits(String? phone) {
  final String digits = (phone ?? '').replaceAll(RegExp(r'\D'), '');
  return digits.length == 13 && digits.startsWith('977')
      ? digits.substring(3)
      : digits;
}

bool bookingFallsWithinDateRange(
  BookingModel booking, {
  DateTime? fromDate,
  DateTime? toDate,
}) {
  final DateTime bookingDate = DateTime(
    booking.date.year,
    booking.date.month,
    booking.date.day,
  );
  final DateTime? normalizedFrom = fromDate == null
      ? null
      : DateTime(fromDate.year, fromDate.month, fromDate.day);
  final DateTime? normalizedTo = toDate == null
      ? null
      : DateTime(toDate.year, toDate.month, toDate.day);

  if (normalizedFrom != null && bookingDate.isBefore(normalizedFrom)) {
    return false;
  }
  if (normalizedTo != null && bookingDate.isAfter(normalizedTo)) {
    return false;
  }
  return true;
}

/// By when they are played. [BookingDateOrder.descending], the usual order,
/// puts the nearest first: what is on now or next, then further ahead, and
/// after that what is over, latest first. Ascending runs through time.
List<BookingModel> sortBookingsByDate(
  Iterable<BookingModel> bookings,
  BookingDateOrder order, {
  DateTime? now,
}) {
  final DateTime moment = now ?? DateTime.now();
  final List<(BookingModel, DateTime, bool)> rows =
      <(BookingModel, DateTime, bool)>[
        for (final BookingModel booking in bookings)
          (booking, _startOf(booking), !_endOf(booking).isAfter(moment)),
      ];
  rows.sort((
    (BookingModel, DateTime, bool) left,
    (BookingModel, DateTime, bool) right,
  ) {
    final (BookingModel a, DateTime startA, bool overA) = left;
    final (BookingModel b, DateTime startB, bool overB) = right;
    int comparison = startA.compareTo(startB);
    if (comparison == 0) comparison = a.id.compareTo(b.id);
    if (order == BookingDateOrder.ascending) return comparison;
    if (overA != overB) return overA ? 1 : -1;
    return overA ? -comparison : comparison;
  });
  return <BookingModel>[
    for (final (BookingModel booking, _, _) in rows) booking,
  ];
}

DateTime _startOf(BookingModel booking) =>
    _at(booking.date, parseMinuteOfDay(booking.startTime) ?? 0);

/// The end of the day when no time is given: it may still be to come.
DateTime _endOf(BookingModel booking) {
  final int start = parseMinuteOfDay(booking.startTime) ?? 0;
  final int end = parseMinuteOfDay(booking.endTime) ?? kMinutesPerDay;
  // Ending at or before its start, it runs past midnight.
  return _at(booking.date, end > start ? end : end + kMinutesPerDay);
}

DateTime _at(DateTime day, int minute) =>
    DateTime(day.year, day.month, day.day, 0, minute);

/// The headings of the phone list.
enum BookingGroup { needsConfirmation, today, tomorrow, upcoming, earlier }

/// Splits [bookings] under their headings, keeping their order inside each and
/// leaving out empty ones.
///
/// Nearest first, today leads and the past closes the list. Oldest first, the
/// list simply runs through time.
List<(BookingGroup, List<BookingModel>)> groupBookings(
  Iterable<BookingModel> bookings, {
  required bool pendingFirst,
  required BookingDateOrder order,
  DateTime? now,
}) {
  final DateTime moment = now ?? DateTime.now();
  final DateTime today = DateTime.utc(moment.year, moment.month, moment.day);
  final Map<BookingGroup, List<BookingModel>> groups =
      <BookingGroup, List<BookingModel>>{};
  for (final BookingModel booking in bookings) {
    final int days = DateTime.utc(
      booking.date.year,
      booking.date.month,
      booking.date.day,
    ).difference(today).inDays;
    final BookingGroup group =
        pendingFirst && booking.status == BookingStatus.pending
        ? BookingGroup.needsConfirmation
        : switch (days) {
            0 => BookingGroup.today,
            1 => BookingGroup.tomorrow,
            > 1 => BookingGroup.upcoming,
            _ => BookingGroup.earlier,
          };
    (groups[group] ??= <BookingModel>[]).add(booking);
  }
  final List<BookingGroup> sequence = order == BookingDateOrder.descending
      ? BookingGroup.values
      : const <BookingGroup>[
          BookingGroup.needsConfirmation,
          BookingGroup.earlier,
          BookingGroup.today,
          BookingGroup.tomorrow,
          BookingGroup.upcoming,
        ];
  return <(BookingGroup, List<BookingModel>)>[
    for (final BookingGroup group in sequence)
      if (groups[group] case final List<BookingModel> rows) (group, rows),
  ];
}
