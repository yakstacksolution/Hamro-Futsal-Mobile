import 'package:flutter/material.dart';
import 'package:hamro_futsal/features/dashboard/presentation/widgets/home_header_style.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hamro_futsal/core/date_time/app_date_format.dart';
import 'package:hamro_futsal/core/utils/kathmandu_time.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';
import 'package:hamro_futsal/features/bookings/data/model/booking_model.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/bookings_phone_style.dart';
import 'package:hamro_futsal/features/vendor_operations/domain/ops_models.dart';
import 'package:hamro_futsal/features/vendor_operations/presentation/bloc/vendor_ops_bloc.dart';
import 'package:hamro_futsal/features/vendor_operations/presentation/widgets/ops_home_style.dart';
import 'package:hamro_futsal/features/vendor_operations/presentation/widgets/ops_summary_charts.dart';

/// What Availability below shows, in one card: how full it is, how its bookings
/// are paid, and the money. The day of every court, or one court's week.
class OpsDayOverview extends StatelessWidget {
  const OpsDayOverview({super.key});

  /// From here on everything fits side by side.
  static const double _wide = 760;

  static bool _changed(VendorOpsState a, VendorOpsState b) {
    if (a.view != b.view || a.date != b.date || a.courts != b.courts) {
      return true;
    }
    return b.view == OpsAvailabilityView.day
        ? a.summary != b.summary || a.bookingsLoading != b.bookingsLoading
        : a.weekCourtId != b.weekCourtId ||
              a.weekStartMode != b.weekStartMode ||
              a.venueIds != b.venueIds ||
              a.weekBookings != b.weekBookings ||
              a.weekSlots != b.weekSlots ||
              a.weekSlotsLoading != b.weekSlotsLoading ||
              a.board?.nowMinute != b.board?.nowMinute;
  }

  /// Null while the court's week is not here.
  static OpsSummary? _weekOf(VendorOpsState state) {
    final OpsCourt? court = state.tableCourt;
    if (court == null) return null;
    final OpsCourtWeekAvailability? live = state.weekSlotsFor(
      court.id,
      state.weekStart,
    );
    if (live == null) return null;
    return summarizeWeek(
      buildWeekTable(
        court: court,
        bookings: state.weekBookings,
        weekStart: state.weekStart,
        today: KathmanduClock.today(),
        nowMinute: KathmanduClock.minuteOfDay(),
        server: live,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<VendorOpsBloc, VendorOpsState>(
      buildWhen: _changed,
      builder: (BuildContext context, VendorOpsState state) {
        final bool week = state.view == OpsAvailabilityView.week;
        final OpsSummary? s = week ? _weekOf(state) : state.summary;
        final bool busy = week ? state.weekSlotsLoading : state.bookingsLoading;
        final OpsCourt? court = week
            ? state.tableCourt
            : state.courts.length == 1
            ? state.courts.first
            : null;
        final String day = AppDateFormat.format(
          state.date,
          state.isToday ? 'MMM d' : 'EEE, MMM d',
        );
        final String period = week
            ? opsWeekRange(state.weekStart)
            : state.isToday
            ? '${StringConstants.today} · $day'
            : day;
        return AnimatedOpacity(
          duration: const Duration(milliseconds: 150),
          opacity: busy || s == null ? 0.55 : 1,
          child: Container(
            key: const Key('ops-summary'),
            padding: const EdgeInsets.symmetric(
              horizontal: OpsHomeStyle.cardInset,
              vertical: 13,
            ),
            decoration: OpsHomeStyle.card,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _Heading(
                  bookings: s?.bookingCount,
                  period: period,
                  court: court,
                ),
                const SizedBox(height: 12),
                LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints c) {
                    final Widget counts = OpsSummaryCharts(summary: s);
                    final Widget money = _Money(summary: s);
                    return c.maxWidth < _wide
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              counts,
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                child: Divider(
                                  height: 1,
                                  thickness: 1,
                                  color: BookingsColors.divider,
                                ),
                              ),
                              money,
                            ],
                          )
                        : Row(
                            children: <Widget>[
                              Expanded(child: counts),
                              const SizedBox(width: 56),
                              Expanded(child: money),
                            ],
                          );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// In place of a number that is still being read.
const String _unknown = '–';

/// How many bookings, when, and whose courts.
class _Heading extends StatelessWidget {
  const _Heading({
    required this.bookings,
    required this.period,
    required this.court,
  });

  /// Null while it is being read.
  final int? bookings;
  final String period;

  /// Null for all of them.
  final OpsCourt? court;

  @override
  Widget build(BuildContext context) {
    final TextStyle strong = OpsHomeStyle.text(
      size: OpsHomeStyle.label,
      weight: FontWeight.w600,
    );
    final TextStyle quiet = OpsHomeStyle.text(
      size: OpsHomeStyle.small,
      color: HomeHeaderColors.hint,
    );
    final String count = bookings == null ? _unknown : '$bookings';
    final String words = bookings == null
        ? StringConstants.bookings
        : StringConstants.bookingsShown(bookings!).replaceFirst(count, '');
    return Column(
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: <Widget>[
            Text.rich(
              TextSpan(
                text: count,
                style: OpsHomeStyle.text(
                  size: 22,
                  weight: FontWeight.w700,
                  height: 1.25,
                ),
                children: <InlineSpan>[
                  TextSpan(
                    text: ' ${words.trim()}',
                    style: OpsHomeStyle.text(
                      size: OpsHomeStyle.medium,
                      color: HomeHeaderColors.inkMuted,
                      weight: FontWeight.w500,
                      height: 1.25,
                    ),
                  ),
                ],
              ),
              maxLines: 1,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                court?.name ?? StringConstants.allCourts,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: strong,
              ),
            ),
          ],
        ),
        const SizedBox(height: 1),
        Row(
          children: <Widget>[
            Text(period, maxLines: 1, style: quiet),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                court?.venueName ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: quiet,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// What has come in of what the bookings are worth, and what has not.
class _Money extends StatelessWidget {
  const _Money({required this.summary});

  final OpsSummary? summary;

  @override
  Widget build(BuildContext context) {
    final OpsSummary? s = summary;
    Widget line(String text, Color color, FontWeight weight) => FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        text,
        maxLines: 1,
        style: OpsHomeStyle.text(
          size: OpsHomeStyle.label,
          color: color,
          weight: weight,
        ),
      ),
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Flexible(
          flex: 2,
          child: line(
            s == null
                ? _unknown
                : StringConstants.receivedOfTotal(
                    opsRupees(s.paidValue.clamp(0, s.bookingValue)),
                    opsRupees(s.bookingValue),
                  ),
            HomeHeaderColors.ink,
            FontWeight.w500,
          ),
        ),
        if (s != null && s.outstanding > 0) ...<Widget>[
          const SizedBox(width: 10),
          Flexible(
            child: line(
              StringConstants.amountStillDue(opsRupees(s.outstanding)),
              BookingsColors.status(BookingStatus.pending).$2,
              FontWeight.w700,
            ),
          ),
        ],
      ],
    );
  }
}
