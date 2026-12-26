import 'package:flutter/material.dart';
import 'package:hamro_futsal/features/dashboard/presentation/widgets/home_header_style.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hamro_futsal/core/theme/app_colors.dart';
import 'package:hamro_futsal/core/utils/currency.dart';
import 'package:hamro_futsal/core/utils/kathmandu_time.dart';
import 'package:hamro_futsal/core/utils/responsive.dart';
import 'package:hamro_futsal/features/bookings/data/model/booking_model.dart';
import 'package:hamro_futsal/features/vendor_operations/domain/ops_models.dart';
import 'package:hamro_futsal/features/vendor_operations/presentation/bloc/vendor_ops_bloc.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/bookings_phone_style.dart';
import 'package:hamro_futsal/features/vendor_operations/presentation/widgets/ops_home_style.dart';
import 'package:hamro_futsal/features/vendor_operations/presentation/widgets/ops_style.dart';
import 'package:shimmer/shimmer.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';

class OpsCourtCardsSliver extends StatelessWidget {
  const OpsCourtCardsSliver({super.key, required this.onBookingTap});

  final OpsBookingTap onBookingTap;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<VendorOpsBloc, VendorOpsState>(
      buildWhen: (VendorOpsState a, VendorOpsState b) =>
          a.board != b.board ||
          a.bookingsLoading != b.bookingsLoading ||
          a.weekSlots != b.weekSlots ||
          a.weekSlotsLoading != b.weekSlotsLoading ||
          a.weekSlotsError != b.weekSlotsError,
      builder: (BuildContext context, VendorOpsState state) {
        final OpsBoard? board = state.board;
        if (board == null) return const SliverToBoxAdapter();
        if (board.isEmpty) {
          return SliverToBoxAdapter(
            child: _Empty(text: StringConstants.noCourtsMatchFilters),
          );
        }
        final bool awaitingLive = board.venues.any(
          (OpsVenueRow v) => v.courts.any(
            (OpsCourtRow r) =>
                state.daySlotsFor(r.court.id, state.date) == null,
          ),
        );
        if (awaitingLive && state.bookingsError) {
          return SliverToBoxAdapter(
            child: _Empty(text: StringConstants.dateSlotsCouldNotLoad),
          );
        }
        if (awaitingLive) {
          return const SliverToBoxAdapter(child: _CardsSkeleton());
        }

        final DateTime today = KathmanduClock.today();
        final bool isPast =
            board.date.isBefore(today) && !isSameDay(board.date, today);
        return SliverMainAxisGroup(
          slivers: <Widget>[
            if (state.bookingsLoading || state.weekSlotsLoading)
              const SliverToBoxAdapter(
                child: LinearProgressIndicator(minHeight: 2),
              ),
            if (state.weekSlotsError != null)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: OpsLiveSlotsNotice(
                    onRetry: () => context.read<VendorOpsBloc>().add(
                      const VendorOpsRefreshed(),
                    ),
                  ),
                ),
              ),
            // Rebuilds only when the breakpoint flips, not on every scroll
            // frame (sliver constraints change with the scroll offset).
            OpsSliverWidthBuilder<bool>(
              select: (double width) => width >= AppBreakpoints.tablet,
              builder: (BuildContext context, bool wide) {
                final List<OpsCourtRow> courts = <OpsCourtRow>[
                  for (final OpsVenueRow venue in board.venues) ...venue.courts,
                ];
                Widget card(OpsCourtRow row) => RepaintBoundary(
                  // Painted once and reused while the page scrolls.
                  key: ValueKey<int>(row.court.id),
                  child: _CourtCard(
                    row: row,
                    nowMinute: board.nowMinute,
                    isPastDate: isPast,
                    onBookingTap: onBookingTap,
                  ),
                );
                if (wide) {
                  return SliverToBoxAdapter(
                    child: _CardGrid(
                      cards: <Widget>[
                        for (final OpsCourtRow row in courts) card(row),
                      ],
                    ),
                  );
                }
                return SliverList.separated(
                  itemCount: courts.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 14),
                  itemBuilder: (_, int i) => card(courts[i]),
                );
              },
            ),
          ],
        );
      },
    );
  }
}

/// Tablet and desktop: the cards side by side.
class _CardGrid extends StatelessWidget {
  const _CardGrid({required this.cards});

  final List<Widget> cards;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        const double gap = 16;
        final int columns = columnsFor(
          availableWidth: c.maxWidth,
          minItemWidth: 340,
          spacing: gap,
          maxColumns: context.isLarge ? 4 : 3,
        );
        final double width = (c.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: <Widget>[
            for (final Widget card in cards)
              SizedBox(key: card.key, width: width, child: card),
          ],
        );
      },
    );
  }
}

/// What a court card can be narrowed to.
enum _SlotFilter {
  all,
  booked,
  free,
  paymentDue;

  String get label => switch (this) {
    _SlotFilter.all => StringConstants.all,
    _SlotFilter.booked => StringConstants.booked,
    _SlotFilter.free => StringConstants.available,
    _SlotFilter.paymentDue => StringConstants.due,
  };

  bool matches(OpsCell cell) => switch (this) {
    _SlotFilter.all => true,
    _SlotFilter.booked => cell.kind == OpsCellKind.booked,
    _SlotFilter.free => cell.kind == OpsCellKind.available,
    _SlotFilter.paymentDue => opsOwes(cell),
  };
}

/// One court's day: its bookings and what is still free, as a list.
class _CourtCard extends StatefulWidget {
  const _CourtCard({
    required this.row,
    required this.nowMinute,
    required this.isPastDate,
    required this.onBookingTap,
  });

  final OpsCourtRow row;

  /// Null on any day but today.
  final int? nowMinute;
  final bool isPastDate;
  final OpsBookingTap onBookingTap;

  @override
  State<_CourtCard> createState() => _CourtCardState();
}

class _CourtCardState extends State<_CourtCard> {
  /// A long day opens on this many slots.
  static const int _shortLength = 6;

  _SlotFilter _filter = _SlotFilter.all;
  bool _showAll = false;

  void _onTap(OpsCell cell) {
    switch (cell.kind) {
      case OpsCellKind.available:
        context.read<VendorOpsBloc>().add(VendorOpsSlotToggled(cell));
      case OpsCellKind.booked:
        widget.onBookingTap(cell.booking!);
      case OpsCellKind.closed:
      case OpsCellKind.past:
        break;
    }
  }

  bool _hasEnded(OpsCell cell) =>
      widget.isPastDate ||
      cell.phase == OpsBookingPhase.completed ||
      (widget.nowMinute != null && cell.end <= widget.nowMinute!);

  /// The short list starts at the last booking that ended, so that what comes
  /// next is never pushed out of it by a busy morning.
  List<OpsCell> _short(List<OpsCell> cells) {
    final int next = cells.indexWhere((OpsCell c) => !_hasEnded(c));
    final int from = (next - 1).clamp(0, cells.length - _shortLength);
    return cells.sublist(from, from + _shortLength);
  }

  /// Where a booking stands: over, being played, next, or else its status.
  (String, Color) _status(OpsCell cell, OpsCell? next) {
    if (_hasEnded(cell)) {
      return (StringConstants.slotEnded, HomeHeaderColors.hint);
    }
    if (cell.phase == OpsBookingPhase.inProgress) {
      return (StringConstants.slotNow, BookingsColors.green);
    }
    if (cell.phase == OpsBookingPhase.pending) {
      return (
        StringConstants.pending,
        BookingsColors.status(BookingStatus.pending).$2,
      );
    }
    if (widget.nowMinute != null && cell == next) {
      return (StringConstants.slotNext, BookingsColors.green);
    }
    return (StringConstants.confirmed, HomeHeaderColors.hint);
  }

  @override
  Widget build(BuildContext context) {
    final OpsCourtDaySummary summary = summarizeCourtDay(
      widget.row,
      nowMinute: widget.nowMinute,
      isPastDate: widget.isPastDate,
    );
    // Hours that went by unbooked have nothing left to do on them; the card
    // at the top counts them.
    final List<OpsCell> slots = widget.row.cells
        .where((OpsCell c) => c.kind != OpsCellKind.past)
        .toList();
    // A tab that would leave the list as it is, or empty, is not offered.
    final Map<_SlotFilter, int> tabs = <_SlotFilter, int>{
      for (final _SlotFilter f in _SlotFilter.values)
        if (slots.where(f.matches).length case final int count
            when f == _SlotFilter.all ||
                f == _filter ||
                (count > 0 && count < slots.length))
          f: count,
    };
    final List<OpsCell> matching = slots.where(_filter.matches).toList();
    // One more than the short list is simply shown.
    final bool isLong = matching.length > _shortLength + 1;
    final List<OpsCell> shown = isLong && !_showAll
        ? _short(matching)
        : matching;

    return Container(
      decoration: OpsHomeStyle.card,
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            _CourtHeader(summary: summary, total: slots.length),
            if (summary.isClosed)
              _Note(summary.closedReason!)
            else ...<Widget>[
              if (tabs.length > 1)
                _FilterTabs(
                  tabs: tabs,
                  selected: _filter,
                  onSelected: (_SlotFilter f) => setState(() => _filter = f),
                )
              else
                const SizedBox(height: 8),
              Divider(
                height: 1,
                thickness: 1,
                color: BookingsColors.cardBorder,
              ),
              if (shown.isEmpty)
                _Note(
                  _filter == _SlotFilter.all
                      ? StringConstants.noSlotsLeftOnDay
                      : StringConstants.nothingHere,
                )
              else
                for (int i = 0; i < shown.length; i++) ...<Widget>[
                  if (i > 0) const _RowDivider(),
                  _SlotRow(
                    cell: shown[i],
                    courtName: summary.court.name,
                    status: _status(shown[i], summary.next),
                    isLast: !isLong && i == shown.length - 1,
                    onTap: () => _onTap(shown[i]),
                  ),
                ],
              if (isLong) ...<Widget>[
                const _RowDivider(),
                _ShowAllButton(
                  label: _showAll
                      ? StringConstants.showFewer
                      : StringConstants.showAllCount(matching.length),
                  onTap: () => setState(() => _showAll = !_showAll),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

/// Venue, court and slot length, with what is free. Opens the court's week.
class _CourtHeader extends StatelessWidget {
  const _CourtHeader({required this.summary, required this.total});

  final OpsCourtDaySummary summary;
  final int total;

  @override
  Widget build(BuildContext context) {
    final OpsCourt court = summary.court;
    final int minutes = court.slotMinutes;
    final String slotLength = minutes % 60 == 0
        ? StringConstants.hourSlots(minutes ~/ 60)
        : StringConstants.slotsDuration(formatDuration(minutes));
    final (String state, Color ink) = summary.isClosed
        ? (StringConstants.closed, HomeHeaderColors.hint)
        : summary.isFull
        ? (
            StringConstants.full,
            BookingsColors.status(BookingStatus.pending).$2,
          )
        : (
            StringConstants.freeOfTotal(summary.freeSlots, total),
            BookingsColors.status(BookingStatus.confirmed).$2,
          );
    return Semantics(
      button: true,
      hint: StringConstants.oneCourtWholeWeek,
      child: InkWell(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
        onTap: () => context.read<VendorOpsBloc>()
          ..add(VendorOpsWeekCourtChanged(court.id))
          ..add(const VendorOpsViewChanged(OpsAvailabilityView.week)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            OpsHomeStyle.cardInset,
            14,
            OpsHomeStyle.cardInset - 4,
            6,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      court.venueName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: OpsHomeStyle.text(
                        size: OpsHomeStyle.medium,
                        weight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    state,
                    style: OpsHomeStyle.text(
                      size: OpsHomeStyle.label,
                      color: ink,
                      weight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 2),
                  // There is more behind it: the court's week.
                  BookingsIcon(
                    BookingsGlyph.chevronRight,
                    size: 16,
                    color: HomeHeaderColors.hint,
                  ),
                ],
              ),
              Text(
                '${court.name} · $slotLength',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: OpsHomeStyle.text(
                  size: OpsHomeStyle.small,
                  color: HomeHeaderColors.hint,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterTabs extends StatelessWidget {
  const _FilterTabs({
    required this.tabs,
    required this.selected,
    required this.onSelected,
  });

  /// The tabs to offer, each with how many slots it holds.
  final Map<_SlotFilter, int> tabs;
  final _SlotFilter selected;
  final ValueChanged<_SlotFilter> onSelected;

  Widget _tab(_SlotFilter filter, int count) {
    final bool active = filter == selected;
    final Color ink = active ? BookingsColors.green : HomeHeaderColors.hint;
    return Semantics(
      button: true,
      selected: active,
      child: InkWell(
        onTap: () => onSelected(filter),
        child: Container(
          height: 40,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                width: 2,
                color: active ? BookingsColors.greenFill : Colors.transparent,
              ),
            ),
          ),
          child: Text.rich(
            TextSpan(
              text: filter.label,
              style: OpsHomeStyle.text(
                size: OpsHomeStyle.label,
                color: ink,
                weight: FontWeight.w500,
              ),
              children: <InlineSpan>[
                // No count beats a zero.
                if (count > 0)
                  TextSpan(
                    text: ' $count',
                    style: OpsHomeStyle.text(
                      size: OpsHomeStyle.label,
                      color: ink,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.symmetric(horizontal: OpsHomeStyle.cardInset),
    child: Row(
      children: <Widget>[
        for (final MapEntry<_SlotFilter, int> tab in tabs.entries) ...<Widget>[
          if (tab.key != _SlotFilter.all) const SizedBox(width: 22),
          _tab(tab.key, tab.value),
        ],
      ],
    ),
  );
}

/// One slot. All of it can be tapped: a booking opens, a free one is picked.
class _SlotRow extends StatelessWidget {
  const _SlotRow({
    required this.cell,
    required this.courtName,
    required this.status,
    required this.isLast,
    required this.onTap,
  });

  final OpsCell cell;
  final String courtName;

  /// How a booking stands, and the colour to say it in.
  final (String, Color) status;
  final bool isLast;
  final VoidCallback onTap;

  bool get _isBooked => cell.kind == OpsCellKind.booked;
  bool get _isFree => cell.kind == OpsCellKind.available;

  String get _duration => cell.minutes % 60 == 0
      ? StringConstants.hoursLong(cell.minutes ~/ 60)
      : formatDuration(cell.minutes);

  String get _name {
    final String name = cell.booking?.playerName?.trim() ?? '';
    return name.isEmpty ? StringConstants.booked : name;
  }

  String _semantics(bool selected) {
    final String time = formatMinuteOfDay(cell.start);
    final String slot = switch (cell.kind) {
      OpsCellKind.available => StringConstants.availableSlotSemantics(
        time,
        selected: selected,
        price: cell.price == null
            ? StringConstants.priceOnConfirmationLower
            : Money.npr(cell.price!),
      ),
      OpsCellKind.booked => StringConstants.bookedSlotSemantics(
        time,
        opsPhaseStyle(cell.phase!).label,
        _name,
        opsPaymentLabel(cell.payment!),
      ),
      OpsCellKind.closed => StringConstants.closedSlotSemantics(time),
      OpsCellKind.past => StringConstants.pastSlotSemantics(time),
    };
    return '$courtName, $slot';
  }

  @override
  Widget build(BuildContext context) {
    // Watches only this slot, so picking one redraws just this row.
    final bool selected =
        _isFree &&
        context.select<VendorOpsBloc, bool>(
          (VendorOpsBloc b) => b.state.selection.containsKey(cell.slotKey),
        );
    return Semantics(
      button: _isBooked || _isFree,
      selected: selected,
      label: _semantics(selected),
      excludeSemantics: true,
      child: InkWell(
        borderRadius: isLast
            ? const BorderRadius.vertical(bottom: Radius.circular(14))
            : null,
        onTap: _isBooked || _isFree ? onTap : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: OpsHomeStyle.cardInset,
              vertical: 10,
            ),
            child: Row(
              children: <Widget>[
                SizedBox(
                  width: 82,
                  child: _TwoLines(
                    formatMinuteOfDay(cell.start),
                    _duration,
                    weight: FontWeight.w700,
                  ),
                ),
                Expanded(child: _what()),
                if (_isBooked) ...<Widget>[
                  const SizedBox(width: 12),
                  _money(),
                ] else if (_isFree) ...<Widget>[
                  const SizedBox(width: 12),
                  _BookLabel(selected: selected),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Who has the slot, or what it costs.
  Widget _what() {
    if (_isBooked) {
      return _TwoLines(_name, status.$1, secondColor: status.$2);
    }
    if (_isFree) {
      return _TwoLines(
        StringConstants.available,
        cell.price == null ? '' : opsRupees(cell.price!),
        color: BookingsColors.green,
      );
    }
    return _TwoLines(
      cell.note ?? StringConstants.closed,
      '',
      color: HomeHeaderColors.hint,
      weight: FontWeight.w400,
    );
  }

  /// A booking's price, over what is still to be paid of it.
  Widget _money() {
    final BookingModel booking = cell.booking!;
    final bool owes = opsOwes(cell);
    return _TwoLines(
      opsRupees(booking.amount),
      !owes
          ? StringConstants.paid
          : booking.balanceDue > 0
          ? StringConstants.amountStillDue(opsRupees(booking.balanceDue))
          : StringConstants.paymentDue,
      secondColor: BookingsColors.status(
        owes ? BookingStatus.pending : BookingStatus.confirmed,
      ).$2,
      atEnd: true,
    );
  }
}

/// A line of a slot's row, with a quieter one under it.
class _TwoLines extends StatelessWidget {
  const _TwoLines(
    this.first,
    this.second, {
    this.color,
    this.secondColor,
    this.weight = FontWeight.w500,
    this.atEnd = false,
  });

  final String first;
  final String second;
  final Color? color;
  final Color? secondColor;
  final FontWeight weight;
  final bool atEnd;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: atEnd
        ? CrossAxisAlignment.end
        : CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      Text(
        first,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: OpsHomeStyle.text(
          size: OpsHomeStyle.medium,
          color: color,
          weight: weight,
        ),
      ),
      if (second.isNotEmpty) ...<Widget>[
        const SizedBox(height: 1),
        Text(
          second,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: OpsHomeStyle.text(
            size: OpsHomeStyle.small,
            color: secondColor ?? HomeHeaderColors.hint,
          ),
        ),
      ],
    ],
  );
}

/// Drawn as a button; the row it sits in takes the tap.
class _BookLabel extends StatelessWidget {
  const _BookLabel({required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) => Container(
    constraints: const BoxConstraints(minWidth: 64, minHeight: 34),
    padding: const EdgeInsets.symmetric(horizontal: 14),
    decoration: BoxDecoration(
      color: selected ? BookingsColors.greenFill : BookingsColors.surface,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(
        color: selected ? BookingsColors.greenFill : BookingsColors.fieldBorder,
      ),
    ),
    child: Center(
      widthFactor: 1,
      heightFactor: 1,
      child: Text(
        selected ? StringConstants.selected : StringConstants.bookSlot,
        style: OpsHomeStyle.text(
          size: OpsHomeStyle.label,
          color: selected ? Colors.white : BookingsColors.green,
          weight: FontWeight.w500,
        ),
      ),
    ),
  );
}

class _RowDivider extends StatelessWidget {
  const _RowDivider();

  @override
  Widget build(BuildContext context) => Divider(
    height: 1,
    thickness: 1,
    indent: OpsHomeStyle.cardInset,
    endIndent: OpsHomeStyle.cardInset,
    color: BookingsColors.divider,
  );
}

class _ShowAllButton extends StatelessWidget {
  const _ShowAllButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: const BorderRadius.vertical(bottom: Radius.circular(14)),
    onTap: onTap,
    child: SizedBox(
      height: 48,
      child: Center(
        child: Text(
          label,
          style: OpsHomeStyle.text(
            size: OpsHomeStyle.label,
            color: BookingsColors.green,
            weight: FontWeight.w500,
          ),
        ),
      ),
    ),
  );
}

/// In place of the slots when there are none to list.
class _Note extends StatelessWidget {
  const _Note(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(
      OpsHomeStyle.cardInset,
      14,
      OpsHomeStyle.cardInset,
      18,
    ),
    child: Text(
      text,
      style: OpsHomeStyle.text(
        size: OpsHomeStyle.label,
        color: HomeHeaderColors.hint,
      ),
    ),
  );
}

class _CardsSkeleton extends StatelessWidget {
  const _CardsSkeleton();

  @override
  Widget build(BuildContext context) {
    Widget bone(double h, {double? w, double r = 8}) => Container(
      height: h,
      width: w,
      decoration: BoxDecoration(
        color: LightColor.skeletonBaseColor,
        borderRadius: BorderRadius.circular(r),
      ),
    );
    return Semantics(
      label: StringConstants.loadingCourtsSlots,
      child: ExcludeSemantics(
        child: Shimmer.fromColors(
          baseColor: LightColor.skeletonBaseColor,
          highlightColor: LightColor.skeletonHighlightColor,
          child: LayoutBuilder(
            builder: (BuildContext context, BoxConstraints c) {
              final int columns = c.maxWidth >= 1100
                  ? 3
                  : c.maxWidth >= 700
                  ? 2
                  : 1;
              const double gap = 14;
              final double width = (c.maxWidth - gap * (columns - 1)) / columns;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Wrap(
                    spacing: gap,
                    runSpacing: gap,
                    children: <Widget>[
                      for (int i = 0; i < columns.clamp(2, 3); i++)
                        SizedBox(width: width, child: bone(300, r: 14)),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: OpsHomeStyle.card,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: OpsHomeStyle.text(
          size: OpsHomeStyle.label,
          color: HomeHeaderColors.hint,
        ),
      ),
    );
  }
}
