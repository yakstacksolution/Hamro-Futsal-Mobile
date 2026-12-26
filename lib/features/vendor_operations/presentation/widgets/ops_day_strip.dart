import 'package:flutter/material.dart';
import 'package:hamro_futsal/features/dashboard/presentation/widgets/home_header_style.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hamro_futsal/core/date_time/app_date_format.dart';
import 'package:hamro_futsal/core/utils/kathmandu_time.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';
import 'package:hamro_futsal/core/widgets/custom_date_picker.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/bookings_phone_style.dart';
import 'package:hamro_futsal/features/vendor_operations/domain/ops_models.dart';
import 'package:hamro_futsal/features/vendor_operations/presentation/bloc/vendor_ops_bloc.dart';
import 'package:hamro_futsal/features/vendor_operations/presentation/widgets/ops_home_style.dart';

/// Seven days to choose from, counted from today. The arrows move by seven;
/// the range above them opens the calendar for any other day.
class OpsDayStrip extends StatelessWidget {
  const OpsDayStrip({super.key, required this.date});

  final DateTime date;

  /// Between one day and the next.
  static const double _dayGap = 10;

  static DateTime _plus(DateTime day, int days) =>
      DateTime(day.year, day.month, day.day + days);

  Future<void> _pick(BuildContext context) async {
    final VendorOpsBloc bloc = context.read<VendorOpsBloc>();
    final DateTime today = KathmanduClock.today();
    final DateTime? picked = await showCustomDatePicker(
      context,
      title: StringConstants.selectDate,
      initialDate: date,
      minDate: DateTime(today.year - 1, today.month, today.day),
      maxDate: DateTime(today.year + 1, today.month, today.day),
    );
    if (picked != null) bloc.add(VendorOpsDateChanged(picked));
  }

  @override
  Widget build(BuildContext context) {
    final DateTime today = KathmanduClock.today();
    final DateTime first = weekStartFor(date, OpsWeekStart.today, today: today);
    void go(DateTime day) =>
        context.read<VendorOpsBloc>().add(VendorOpsDateChanged(day));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Semantics(
                  button: true,
                  label: StringConstants.selectedDateChange(
                    AppDateFormat.date(date),
                  ),
                  excludeSemantics: true,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => _pick(context),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Text(
                        opsWeekRange(first, withYear: true),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: OpsHomeStyle.text(
                          size: OpsHomeStyle.medium,
                          weight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (!isSameDay(date, today))
              TextButton(
                onPressed: () => go(today),
                style: TextButton.styleFrom(
                  foregroundColor: BookingsColors.green,
                  minimumSize: const Size(0, 36),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                ),
                child: Text(
                  StringConstants.today,
                  style: OpsHomeStyle.text(
                    size: OpsHomeStyle.medium,
                    color: BookingsColors.green,
                    weight: FontWeight.w500,
                  ),
                ),
              ),
            OpsIconButton(
              glyph: BookingsGlyph.chevronLeft,
              tooltip: StringConstants.previousWeek,
              boxed: false,
              onPressed: () => go(_plus(date, -7)),
            ),
            // The last arrow lines up with the edge of the cards.
            Transform.translate(
              offset: const Offset(10, 0),
              child: OpsIconButton(
                glyph: BookingsGlyph.chevronRight,
                tooltip: StringConstants.nextWeek,
                boxed: false,
                onPressed: () => go(_plus(date, 7)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: <Widget>[
            for (int i = 0; i < 7; i++) ...<Widget>[
              if (i > 0) const SizedBox(width: _dayGap),
              Expanded(
                child: _DayTile(
                  day: _plus(first, i),
                  selected: isSameDay(_plus(first, i), date),
                  onTap: () => go(_plus(first, i)),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _DayTile extends StatelessWidget {
  const _DayTile({
    required this.day,
    required this.selected,
    required this.onTap,
  });

  final DateTime day;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(10);
    final Color ink = selected ? Colors.white : HomeHeaderColors.ink;
    return Semantics(
      button: true,
      selected: selected,
      label: '${AppDateFormat.weekdayName(day)}, ${AppDateFormat.date(day)}',
      excludeSemantics: true,
      child: Material(
        color: selected ? BookingsColors.greenFill : BookingsColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(
            color: selected
                ? BookingsColors.greenFill
                : BookingsColors.cardBorder,
          ),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: selected ? null : onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                children: <Widget>[
                  Text(
                    AppDateFormat.weekdayShort(day),
                    style: OpsHomeStyle.text(
                      size: OpsHomeStyle.small,
                      color: ink,
                    ),
                  ),
                  Text(
                    AppDateFormat.day(day),
                    style: OpsHomeStyle.text(
                      size: OpsHomeStyle.large,
                      color: ink,
                      weight: FontWeight.w700,
                      height: 1.25,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
