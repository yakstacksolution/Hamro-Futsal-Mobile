import 'package:hamro_futsal/core/date_time/app_date_format.dart';
import 'package:hamro_futsal/core/utils/currency.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';
import 'package:hamro_futsal/features/bookings/data/model/booking_model.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/booking_details_widgets.dart';

/// "6:00 – 7:00 AM" when both ends share the AM or PM, otherwise both in full.
String compactTimeRange(BookingModel booking) {
  final String start = booking.displayStartTime;
  final String end = booking.displayEndTime;
  final int startCut = start.lastIndexOf(' ');
  final int endCut = end.lastIndexOf(' ');
  if (startCut < 0 ||
      endCut < 0 ||
      start.substring(startCut) != end.substring(endCut)) {
    return booking.displayTimeRange;
  }
  return '${start.substring(0, startCut)} – $end';
}

/// Everything a booking card says, apart from how it looks.
class BookingCardLabels {
  const BookingCardLabels(
    this.booking, {
    required this.forVendor,
    this.nameTheDay = false,
  });

  final BookingModel booking;

  /// A vendor reads who booked; a player reads which venue.
  final bool forVendor;

  /// Whether "Today" or "Tomorrow" goes before the date.
  final bool nameTheDay;

  String get time => compactTimeRange(booking);

  /// "Poush 10, 2083 · 1 h · Futsal".
  String get day => <String>[
    date,
    if (duration.isNotEmpty) duration,
    booking.displayVenueType,
  ].join(' · ');

  String get _venue => booking.futsalName.trim();

  String get title {
    if (!forVendor) {
      return _venue.isEmpty ? StringConstants.futsalCourt : _venue;
    }
    final String player = booking.playerName?.trim() ?? '';
    return player.isEmpty ? StringConstants.unknownPlayer : player;
  }

  /// The court first, so that a long venue name never hides it.
  String get place {
    final String court = booking.courtName.trim();
    return <String>[
      if (court.isNotEmpty) court,
      if (forVendor && _venue.isNotEmpty) _venue,
    ].join(', ');
  }

  String get total => Money.npr(booking.grandTotal);

  String get date {
    final String day = AppDateFormat.date(booking.date);
    if (!nameTheDay) return day;
    final DateTime now = DateTime.now();
    final int days = DateTime.utc(
      booking.date.year,
      booking.date.month,
      booking.date.day,
    ).difference(DateTime.utc(now.year, now.month, now.day)).inDays;
    return switch (days) {
      0 => '${StringConstants.today}, $day',
      1 => '${StringConstants.tomorrow}, $day',
      _ => day,
    };
  }

  /// "1 h", "1 h 30 m". Empty when the times cannot be read.
  String get duration {
    int? minutesOf(String time) {
      final Match? match = RegExp(r'^\s*(\d{1,2}):(\d{2})').firstMatch(time);
      if (match == null) return null;
      return int.parse(match.group(1)!) * 60 + int.parse(match.group(2)!);
    }

    final int? start = minutesOf(booking.startTime);
    final int? end = minutesOf(booking.endTime);
    if (start == null || end == null || start == end) return '';
    // A booking can run past midnight.
    final int length = (end - start) % (24 * 60);
    final int hours = length ~/ 60;
    final int minutes = length % 60;
    return <String>[
      if (hours > 0) StringConstants.hoursShort(hours),
      if (minutes > 0) StringConstants.minutesShort(minutes),
    ].join(' ');
  }

  /// "Walk-in · Recurring": how it was booked, and whether it repeats.
  String get kind => <String>[
    ?bookingTypeLabel(booking.bookingType),
    if (booking.isRecurring) StringConstants.recurring,
  ].join(' · ');

  /// When it was made, which is often not the day of play. The year is named
  /// only when it is not this one, so that the time fits beside the type.
  String get bookedOn {
    final DateTime? at = booking.createdAt;
    if (at == null) return '';
    final bool thisYear =
        AppDateFormat.year(at) == AppDateFormat.year(DateTime.now());
    final String day = thisYear
        ? AppDateFormat.format(at, 'MMM dd')
        : AppDateFormat.date(at);
    return '${StringConstants.bookedOn} $day, ${AppDateFormat.time(at)}';
  }

  /// Still to be paid, worked out as on the details page. Nothing is owed on a
  /// booking that was called off.
  double get due => switch (booking.status) {
    BookingStatus.cancelled || BookingStatus.rejected => 0,
    BookingStatus.completed => booking.amountDueForCollection,
    BookingStatus.confirmed => booking.amountDueForCompletion,
    BookingStatus.pending => booking.remainingBookingBalance,
  };

  /// Under the total: what is left to pay, or that nothing is.
  String get payment {
    final double left = due;
    if (left > 0) return '${Money.npr(left)} ${StringConstants.dueLower}';
    return booking.effectivePaidAmount > 0 ? StringConstants.paid : '';
  }

  String get status => switch (booking.status) {
    BookingStatus.pending => StringConstants.pending,
    BookingStatus.confirmed => StringConstants.confirmed,
    BookingStatus.completed => StringConstants.completed,
    BookingStatus.cancelled => StringConstants.cancelled,
    BookingStatus.rejected => StringConstants.rejected,
  };
}
