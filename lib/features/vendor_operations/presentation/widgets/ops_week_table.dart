import 'package:hamro_futsal/core/date_time/app_date_format.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/bookings_phone_style.dart';
import 'package:hamro_futsal/features/dashboard/presentation/widgets/home_header_style.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hamro_futsal/core/theme/app_colors.dart';
import 'package:hamro_futsal/core/utils/currency.dart';
import 'package:hamro_futsal/core/utils/kathmandu_time.dart';
import 'package:hamro_futsal/features/bookings/data/model/booking_model.dart';
import 'package:hamro_futsal/features/vendor_operations/domain/ops_models.dart';
import 'package:hamro_futsal/features/vendor_operations/presentation/bloc/vendor_ops_bloc.dart';
import 'package:hamro_futsal/features/vendor_operations/presentation/widgets/ops_home_style.dart';
import 'package:hamro_futsal/features/vendor_operations/presentation/widgets/ops_style.dart';
import 'package:shimmer/shimmer.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';

/// One court's week: a row per slot, a column per day.
class OpsWeekTableView extends StatelessWidget {
  const OpsWeekTableView({
    super.key,
    required this.onBookingTap,
    this.rightInset = 0,
    this.stickyTop = 0,
    this.showWeekControls = true,
  });

  final OpsBookingTap onBookingTap;

  final double stickyTop;

  final bool showWeekControls;

  final double rightInset;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<VendorOpsBloc, VendorOpsState>(
      buildWhen: (VendorOpsState a, VendorOpsState b) =>
          a.weekCourtId != b.weekCourtId ||
          // Back to a week already loaded changes nothing else.
          a.weekStartMode != b.weekStartMode ||
          a.weekBookings != b.weekBookings ||
          a.weekSlots != b.weekSlots ||
          a.weekSlotsLoading != b.weekSlotsLoading ||
          a.weekSlotsError != b.weekSlotsError ||
          // Not the selection: each cell watches its own.
          a.date != b.date ||
          a.courts != b.courts ||
          a.venueIds != b.venueIds ||
          a.board?.nowMinute != b.board?.nowMinute,
      builder: (BuildContext context, VendorOpsState state) {
        final VendorOpsBloc bloc = context.read<VendorOpsBloc>();
        final List<OpsCourt> courts = state.filterableCourts;
        final OpsCourt? court = state.tableCourt;
        if (court == null) {
          return _Message(
            icon: Icons.filter_alt_off_rounded,
            text: StringConstants.noCourtsMatchVenueFilter,
          );
        }

        final OpsCourtWeekAvailability? live = state.weekSlotsFor(
          court.id,
          state.weekStart,
        );

        final EdgeInsets margin = EdgeInsets.only(right: rightInset);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (courts.length > 1) ...<Widget>[
              _CourtPicker(
                courts: courts,
                selected: court,
                rightInset: rightInset,
              ),
              SizedBox(height: showWeekControls ? 8 : 14),
            ],
            if (showWeekControls) ...<Widget>[
              Padding(
                padding: margin,
                child: _WeekNavigator(
                  weekStart: state.weekStart,
                  mode: state.weekStartMode,
                ),
              ),
              const SizedBox(height: 8),
            ],
            LayoutBuilder(
              builder: (BuildContext context, BoxConstraints c) {
                if (live == null && state.weekSlotsError != null) {
                  return Padding(
                    padding: margin,
                    child: _Message(
                      icon: Icons.cloud_off_rounded,
                      text: state.weekSlotsError!,
                      actionLabel: StringConstants.retry,
                      onAction: () => bloc.add(const VendorOpsRefreshed()),
                    ),
                  );
                }
                // Days that have to be scrolled run to the screen's edge, so
                // as many as possible show; a whole week keeps the margin.
                final double bleed = _TableState.fits(c.maxWidth - rightInset)
                    ? 0
                    : rightInset;
                return Padding(
                  padding: bleed > 0 ? EdgeInsets.zero : margin,
                  child: live == null
                      ? _TableSkeleton(
                          bleed: bleed,
                          rowCount: _skeletonRows(court, state.weekStart),
                        )
                      : Stack(
                          children: <Widget>[
                            RepaintBoundary(
                              child: _Table(
                                key: const Key('ops-week-table'),
                                bleed: bleed,
                                focusDay: state.date
                                    .difference(state.weekStart)
                                    .inDays,
                                stickyTop: stickyTop,
                                weekInCorner: showWeekControls,
                                table: buildWeekTable(
                                  court: court,
                                  bookings: state.weekBookings,
                                  weekStart: state.weekStart,
                                  today: KathmanduClock.today(),
                                  nowMinute: KathmanduClock.minuteOfDay(),
                                  server: live,
                                ),
                                onBookingTap: onBookingTap,
                              ),
                            ),
                            if (state.weekSlotsLoading)
                              const Positioned(
                                left: 0,
                                right: 0,
                                top: 0,
                                child: LinearProgressIndicator(minHeight: 2),
                              ),
                          ],
                        ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}

int _skeletonRows(OpsCourt court, DateTime weekStart) {
  final int rows = buildWeekTable(
    court: court,
    bookings: const <BookingModel>[],
    weekStart: weekStart,
    today: KathmanduClock.today(),
    nowMinute: KathmanduClock.minuteOfDay(),
  ).rows.length;
  return rows > 0 ? rows : 8;
}

// ───────────────────────────── Controls ─────────────────────────────

class _CourtPicker extends StatelessWidget {
  const _CourtPicker({
    required this.courts,
    required this.selected,
    required this.rightInset,
  });

  final List<OpsCourt> courts;
  final OpsCourt selected;
  final double rightInset;

  static const double _gap = 8;

  /// Two courts share the width; more of them scroll, the next one in sight.
  double _tileWidth(double available) {
    final double half = (available - _gap) / 2;
    return courts.length == 2 ? half.clamp(130, 220) : half.clamp(130, 158);
  }

  @override
  Widget build(BuildContext context) {
    final VendorOpsBloc bloc = context.read<VendorOpsBloc>();
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints c) {
        final double width = _tileWidth(c.maxWidth - rightInset);
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.only(right: rightInset),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                for (final OpsCourt court in courts) ...<Widget>[
                  if (court != courts.first) const SizedBox(width: _gap),
                  SizedBox(
                    width: width,
                    child: _CourtTile(
                      court: court,
                      selected: court.id == selected.id,
                      onTap: () =>
                          bloc.add(VendorOpsWeekCourtChanged(court.id)),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

/// A court to look at. The chosen one is outlined in green.
class _CourtTile extends StatelessWidget {
  const _CourtTile({
    required this.court,
    required this.selected,
    required this.onTap,
  });

  final OpsCourt court;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    const BorderRadius radius = OpsHomeStyle.cardRadius;
    return Semantics(
      button: true,
      selected: selected,
      label: '${court.name}, ${court.venueName}',
      excludeSemantics: true,
      child: Material(
        color: selected ? HomeHeaderColors.greenSoft : BookingsColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: selected
              ? BorderSide(color: BookingsColors.greenFill)
              : BorderSide(
                  color: BookingsColors.cardBorder,
                  width: OpsHomeStyle.cardLine,
                ),
        ),
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _line(
                  court.name,
                  size: OpsHomeStyle.medium,
                  color: HomeHeaderColors.ink,
                  weight: FontWeight.w700,
                ),
                _line(court.venueName, color: HomeHeaderColors.hint),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _line(
    String text, {
    required Color color,
    double size = OpsHomeStyle.small,
    FontWeight weight = FontWeight.w400,
  }) => Text(
    text,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: OpsHomeStyle.text(size: size, color: color, weight: weight),
  );
}

class OpsWeekControls extends StatelessWidget {
  const OpsWeekControls({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<VendorOpsBloc, VendorOpsState>(
      buildWhen: (VendorOpsState a, VendorOpsState b) =>
          a.weekStart != b.weekStart ||
          a.weekStartMode != b.weekStartMode ||
          a.date != b.date,
      builder: (BuildContext context, VendorOpsState state) => _WeekNavigator(
        weekStart: state.weekStart,
        mode: state.weekStartMode,
        inBar: true,
      ),
    );
  }
}

/// The week shown, laid out like the Day view's own row of dates.
class _WeekNavigator extends StatelessWidget {
  const _WeekNavigator({
    required this.weekStart,
    required this.mode,
    this.inBar = false,
  });

  final DateTime weekStart;
  final OpsWeekStart mode;

  /// In the pinned bar everything keeps together at its end.
  final bool inBar;

  @override
  Widget build(BuildContext context) {
    final VendorOpsBloc bloc = context.read<VendorOpsBloc>();
    final DateTime date = bloc.state.date;
    final Widget range = Align(
      alignment: inBar
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: _WeekStartPicker(
        range: opsWeekRange(weekStart, withYear: true),
        mode: mode,
        onChanged: (OpsWeekStart m) => bloc.add(VendorOpsWeekStartChanged(m)),
      ),
    );

    return Row(
      children: <Widget>[
        Expanded(child: range),
        const SizedBox(width: 8),
        OpsIconButton(
          glyph: BookingsGlyph.chevronLeft,
          tooltip: StringConstants.previousWeek,
          boxed: false,
          onPressed: () => bloc.add(
            VendorOpsDateChanged(date.subtract(const Duration(days: 7))),
          ),
        ),
        // The last arrow lines up with the edge of the cards.
        Transform.translate(
          offset: Offset(inBar ? 0 : 10, 0),
          child: OpsIconButton(
            glyph: BookingsGlyph.chevronRight,
            tooltip: StringConstants.nextWeek,
            boxed: false,
            onPressed: () => bloc.add(
              VendorOpsDateChanged(date.add(const Duration(days: 7))),
            ),
          ),
        ),
      ],
    );
  }
}

/// The dates on show; a tap chooses the day the week starts from.
class _WeekStartPicker extends StatefulWidget {
  const _WeekStartPicker({
    required this.range,
    required this.mode,
    required this.onChanged,
  });

  final String range;

  final OpsWeekStart mode;
  final ValueChanged<OpsWeekStart> onChanged;

  @override
  State<_WeekStartPicker> createState() => _WeekStartPickerState();
}

class _WeekStartPickerState extends State<_WeekStartPicker> {
  bool _open = false;

  void _setOpen(bool open) {
    if (mounted && _open != open) setState(() => _open = open);
  }

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<OpsWeekStart>(
      key: const Key('ops-week-start'),
      tooltip: StringConstants.weekStartsFrom,
      position: PopupMenuPosition.under,
      offset: const Offset(0, 6),
      color: BookingsColors.surface,
      surfaceTintColor: Colors.transparent,
      elevation: 3,
      shadowColor: LightColor.shadowOf(0.10),
      constraints: const BoxConstraints(minWidth: 232, maxWidth: 280),
      menuPadding: const EdgeInsets.symmetric(vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: OpsHomeStyle.cardRadius,
        side: BorderSide(
          color: BookingsColors.cardBorder,
          width: OpsHomeStyle.cardLine,
        ),
      ),
      onOpened: () => _setOpen(true),
      onCanceled: () => _setOpen(false),
      onSelected: (OpsWeekStart m) {
        _setOpen(false);
        widget.onChanged(m);
      },
      itemBuilder: (BuildContext context) => <PopupMenuEntry<OpsWeekStart>>[
        PopupMenuItem<OpsWeekStart>(
          enabled: false,
          height: 32,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(
            StringConstants.weekStartsFrom,
            style: OpsHomeStyle.text(
              size: OpsHomeStyle.small,
              color: HomeHeaderColors.hint,
            ),
          ),
        ),
        // The usual choice first.
        for (final OpsWeekStart m in const <OpsWeekStart>[
          OpsWeekStart.today,
          OpsWeekStart.sunday,
        ])
          PopupMenuItem<OpsWeekStart>(
            value: m,
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            child: _WeekStartOption(mode: m, selected: m == widget.mode),
          ),
      ],
      child: SizedBox(
        height: OpsIconButton.bareHeight,
        // Larger system text shrinks to the row instead of overflowing it.
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                widget.range,
                style: OpsHomeStyle.text(
                  size: OpsHomeStyle.medium,
                  weight: FontWeight.w500,
                  height: 1.3,
                ),
              ),
              const SizedBox(width: 4),
              AnimatedRotation(
                turns: _open ? 0.5 : 0,
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                child: BookingsIcon(
                  BookingsGlyph.chevronDown,
                  size: 15,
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

class _WeekStartOption extends StatelessWidget {
  const _WeekStartOption({required this.mode, required this.selected});

  final OpsWeekStart mode;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final (String title, String days) = switch (mode) {
      OpsWeekStart.today => (
        StringConstants.startingToday,
        StringConstants.todayAndNextSixDays,
      ),
      OpsWeekStart.sunday => (
        StringConstants.calendarWeek,
        StringConstants.sundayToSaturday,
      ),
    };
    return Semantics(
      selected: selected,
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: OpsHomeStyle.text(
                    size: OpsHomeStyle.medium,
                    color: HomeHeaderColors.ink,
                    weight: selected ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
                Text(
                  days,
                  style: OpsHomeStyle.text(
                    size: OpsHomeStyle.small,
                    color: HomeHeaderColors.hint,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          // Its place is kept, so both rows wrap alike.
          SizedBox(
            width: 20,
            child: selected
                ? Icon(
                    Icons.check_rounded,
                    size: 20,
                    color: HomeHeaderColors.green,
                  )
                : null,
          ),
        ],
      ),
    );
  }
}

// ───────────────────────────── Table ─────────────────────────────

class _Table extends StatefulWidget {
  const _Table({
    super.key,
    required this.table,
    required this.onBookingTap,
    required this.focusDay,
    this.bleed = 0,
    this.stickyTop = 0,
    this.weekInCorner = true,
  });

  final OpsWeekTable table;

  final bool weekInCorner;

  final double stickyTop;
  final OpsBookingTap onBookingTap;

  final int focusDay;

  /// The page margin the table runs over on its right; 0 for a whole card.
  final double bleed;

  @override
  State<_Table> createState() => _TableState();
}

class _TableState extends State<_Table> {
  final ScrollController _h = ScrollController();
  final ScrollController _hHeader = ScrollController();
  bool _syncing = false;
  double _dayWidth = _minDayWidth;

  final ValueNotifier<double> _stick = ValueNotifier<double>(0);
  ScrollPosition? _page;

  @override
  void initState() {
    super.initState();
    _h.addListener(() => _follow(_h, _hHeader));
    _hHeader.addListener(() => _follow(_hHeader, _h));
  }

  void _follow(ScrollController from, ScrollController to) {
    if (_syncing || !to.hasClients || !from.hasClients) return;
    if ((to.offset - from.offset).abs() < 0.5) return;
    _syncing = true;
    to.jumpTo(from.offset.clamp(0, to.position.maxScrollExtent));
    _syncing = false;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The page's vertical scroll — not the days' own horizontal one, which
    // sits below this widget.
    final ScrollableState? page = Scrollable.maybeOf(context);
    final ScrollPosition? position =
        page != null && axisDirectionToAxis(page.axisDirection) == Axis.vertical
        ? page.position
        : null;
    if (position != _page) {
      _page?.removeListener(_onPageScroll);
      _page = position?..addListener(_onPageScroll);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  double? _contentTop;
  double _tableHeight = 0;

  void _onPageScroll() {
    _applyStick();
    // Something above the table may have changed height meanwhile.
    WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
  }

  void _measure() {
    if (!mounted) return;
    final RenderObject? box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize || _page == null) return;
    // The grid's own height and place: the summary row above it scrolls away.
    _tableHeight = box.size.height - _WeekSummary.height;
    // The table's place in the page's content: the scroll extent before the
    // sliver holding it, plus where it sits inside that sliver's box. Read
    // this way, not through the viewport's paint transform, which is off
    // while a pinned header above it overlaps the group it is in.
    final RenderSliverSingleBoxAdapter? sliver = context
        .findAncestorRenderObjectOfType<RenderSliverSingleBoxAdapter>();
    final RenderBox? sliverBox = sliver?.child;
    if (sliver == null || sliverBox == null || !sliver.attached) {
      // Not in a sliver (a plain scroll view): the viewport's transform is
      // reliable there.
      final RenderObject? viewport = Scrollable.maybeOf(
        context,
      )?.context.findRenderObject();
      if (viewport == null) return;
      _contentTop =
          box.localToGlobal(Offset.zero, ancestor: viewport).dy + _page!.pixels;
    } else {
      _contentTop =
          sliver.constraints.precedingScrollExtent +
          box.localToGlobal(Offset.zero, ancestor: sliverBox).dy;
    }
    _contentTop = _contentTop! + _WeekSummary.height;
    _applyStick();
  }

  void _applyStick() {
    final double? contentTop = _contentTop;
    final ScrollPosition? page = _page;
    if (contentTop == null || page == null) return;
    final double top = contentTop - page.pixels;
    final double max = (_tableHeight - _headerHeight - _rowHeight).clamp(
      0,
      double.infinity,
    );
    _stick.value = (widget.stickyTop - top).clamp(0, max);
  }

  (int, double)? _scrolledFor;

  OpsWeekTable get table => widget.table;
  OpsBookingTap get onBookingTap => widget.onBookingTap;

  @override
  void dispose() {
    _page?.removeListener(_onPageScroll);
    _h.dispose();
    _hHeader.dispose();
    _stick.dispose();
    super.dispose();
  }

  void _scrollToFocus() {
    final (int, double) key = (widget.focusDay, _dayWidth);
    if (_scrolledFor == key) return;
    _scrolledFor = key;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_h.hasClients) return;
      final double target = (widget.focusDay * _dayWidth).clamp(
        0,
        _h.position.maxScrollExtent,
      );
      _h.jumpTo(target);
    });
  }

  static const double _timeWidthWide = 160;
  static const double _timeWidthNarrow = 82;
  static const double _oneLineFrom = 900;
  static const double _minDayWidth = 108;

  /// Whether all seven days fit in [width] without scrolling.
  static bool fits(double width) =>
      width >= _timeWidthNarrow + 7 * _minDayWidth;

  static double _headerHeightFor(bool large) => large ? 64 : 56;
  static double _rowHeightFor(bool large) => large ? 68 : 58;
  static const double _largeTextScale = 1.18;

  double _headerHeight = _headerHeightFor(false);
  double _rowHeight = _rowHeightFor(false);

  @override
  Widget build(BuildContext context) {
    if (table.rows.isEmpty) {
      return Padding(
        padding: EdgeInsets.only(right: widget.bleed),
        child: _Message(
          icon: Icons.event_busy_rounded,
          text: table.closedDays.length == 7
              ? StringConstants.courtClosedAllWeek(table.court.name)
              : StringConstants.courtHasNoSlotsThisWeek(table.court.name),
        ),
      );
    }
    return Container(
      decoration: _tableCard(widget.bleed > 0),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _WeekSummary(available: table.freeCount, bleed: widget.bleed),
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints c) {
              final bool oneLine = c.maxWidth >= _oneLineFrom;
              _headerHeight = _headerHeightFor(oneLine);
              _rowHeight = _rowHeightFor(oneLine);
              final double timeWidth = oneLine
                  ? _timeWidthWide
                  : _timeWidthNarrow;
              final double dayWidth = ((c.maxWidth - timeWidth) / 7).clamp(
                _minDayWidth,
                double.infinity,
              );
              _dayWidth = dayWidth;
              _scrollToFocus();
              // Sizes may have changed without the page scrolling (a new week,
              // a resize): place the header for them.
              WidgetsBinding.instance.addPostFrameCallback((_) => _measure());
              // The rows, under room left for the header.
              final Widget body = Padding(
                padding: EdgeInsets.only(top: _headerHeight),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    // Times stay put while the days scroll sideways.
                    SizedBox(
                      width: timeWidth,
                      child: Column(
                        children: <Widget>[
                          for (final int t in table.rows) _timeCell(t, oneLine),
                        ],
                      ),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        controller: _h,
                        scrollDirection: Axis.horizontal,
                        // The days are painted once and slid sideways, not
                        // repainted on every frame of the scroll.
                        child: RepaintBoundary(
                          child: SizedBox(
                            width: dayWidth * 7,
                            child: Column(
                              children: <Widget>[
                                for (int r = 0; r < table.rows.length; r++)
                                  Row(
                                    children: <Widget>[
                                      for (int d = 0; d < 7; d++)
                                        SizedBox(
                                          width: dayWidth,
                                          height: _rowHeight,
                                          child: _cell(context, r, d),
                                        ),
                                    ],
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
              // The day header, sticking under the page's pinned bar while the
              // rows scroll beneath it, so every slot keeps its date and time.
              // The day names do not change while the page scrolls: built once
              // and handed to the builder, so only the header's position, shadow
              // and corner label follow the scroll.
              final Widget days = Expanded(
                child: SingleChildScrollView(
                  controller: _hHeader,
                  scrollDirection: Axis.horizontal,
                  child: SizedBox(
                    width: dayWidth * 7,
                    child: Row(
                      children: <Widget>[
                        for (int d = 0; d < 7; d++)
                          SizedBox(width: dayWidth, child: _dayHeader(d)),
                      ],
                    ),
                  ),
                ),
              );
              final Widget header = ValueListenableBuilder<double>(
                valueListenable: _stick,
                child: days,
                builder: (BuildContext context, double stick, Widget? days) {
                  return Positioned(
                    left: 0,
                    right: 0,
                    top: stick,
                    height: _headerHeight,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: BookingsColors.surface,
                        boxShadow: stick > 0
                            ? <BoxShadow>[
                                BoxShadow(
                                  color: LightColor.shadowColor,
                                  blurRadius: 6,
                                  offset: const Offset(0, 2),
                                ),
                              ]
                            : null,
                      ),
                      child: Row(
                        children: <Widget>[
                          SizedBox(
                            width: timeWidth,
                            child: _headerCell(
                              _cornerLabel(
                                stuck: stick > 0 && widget.weekInCorner,
                              ),
                              alignment: Alignment.centerLeft,
                            ),
                          ),
                          days!,
                        ],
                      ),
                    ),
                  );
                },
              );
              final Widget grid = Stack(children: <Widget>[body, header]);
              if (!oneLine) return grid;
              // Every label in the grid grows together, on top of the user's own
              // text size rather than replacing it.
              final MediaQueryData media = MediaQuery.of(context);
              return MediaQuery(
                data: media.copyWith(
                  textScaler: TextScaler.linear(
                    media.textScaler.scale(1) * _largeTextScale,
                  ),
                ),
                child: grid,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _cornerLabel({required bool stuck}) {
    final TextStyle style = OpsHomeStyle.text(
      size: OpsHomeStyle.small,
      color: stuck ? HomeHeaderColors.ink : HomeHeaderColors.hint,
      weight: stuck ? FontWeight.w500 : FontWeight.w400,
    );
    if (!stuck) {
      return Padding(
        padding: const EdgeInsets.only(left: 12),
        child: Text(StringConstants.timeSlot, style: style),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(
          opsWeekRange(table.days.first),
          textAlign: TextAlign.center,
          maxLines: 2,
          style: style,
        ),
      ),
    );
  }

  Widget _headerCell(Widget child, {Alignment alignment = Alignment.center}) =>
      Container(
        height: _headerHeight,
        alignment: alignment,
        decoration: BoxDecoration(
          color: BookingsColors.surface,
          border: Border(bottom: BorderSide(color: BookingsColors.cardBorder)),
        ),
        child: child,
      );

  Widget _timeCell(int t, bool oneLine) {
    final String start = formatMinuteOfDay(t);
    final String end = formatMinuteOfDay(table.endOf(t));
    final TextStyle strong = OpsHomeStyle.text(
      size: OpsHomeStyle.label,
      weight: FontWeight.w700,
    );
    final TextStyle soft = OpsHomeStyle.text(
      size: OpsHomeStyle.small,
      color: HomeHeaderColors.hint,
    );
    Widget line(String text, TextStyle style) => FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Text(text, maxLines: 1, style: style),
    );
    return Semantics(
      label: StringConstants.timeRangeSemantics(start, end),
      child: ExcludeSemantics(
        child: Container(
          height: _rowHeight,
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.only(left: 12, right: 6),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: BookingsColors.divider),
              right: BorderSide(color: BookingsColors.divider),
            ),
          ),
          child: oneLine
              ? line('$start – $end', strong)
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[line(start, strong), line('– $end', soft)],
                ),
        ),
      ),
    );
  }

  Widget _dayHeader(int d) {
    final DateTime day = table.days[d];
    final bool today = table.todayIndex == d;
    final String? closed = table.closedDays[d];
    final Color ink = today ? Colors.white : HomeHeaderColors.ink;
    return _headerCell(
      // Today is filled like the chosen day of the Day view.
      Container(
        margin: const EdgeInsets.all(5),
        width: double.infinity,
        alignment: Alignment.center,
        decoration: today
            ? BoxDecoration(
                color: BookingsColors.greenFill,
                borderRadius: OpsHomeStyle.cardRadius,
              )
            : null,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            children: <Widget>[
              Text(
                today ? StringConstants.today : AppDateFormat.weekdayShort(day),
                style: OpsHomeStyle.text(
                  size: OpsHomeStyle.small,
                  color: ink,
                  height: 1.3,
                ),
              ),
              Text(
                closed != null
                    ? StringConstants.closed
                    : AppDateFormat.day(day),
                style: OpsHomeStyle.text(
                  size: OpsHomeStyle.medium,
                  color: closed != null && !today ? HomeHeaderColors.hint : ink,
                  weight: closed != null ? FontWeight.w400 : FontWeight.w700,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cell(BuildContext context, int r, int d) {
    final OpsWeekCell wc = table.cells[r][d];
    final OpsCell? cell = wc.cell;

    final Widget content;
    if (wc.kind == null) {
      content = Center(
        child: Text(
          '—',
          style: OpsHomeStyle.text(
            size: OpsHomeStyle.small,
            color: BookingsColors.fieldBorder,
          ),
        ),
      );
    } else {
      // Watches only this cell, so toggling a slot redraws just this cell.
      content = Builder(
        builder: (BuildContext context) {
          final bool selected = context.select<VendorOpsBloc, bool>(
            (VendorOpsBloc b) =>
                cell != null &&
                cell.kind == OpsCellKind.available &&
                b.state.selection.containsKey(cell.slotKey),
          );
          return _CellBody(
            cell: wc,
            selected: selected,
            onTap: switch (wc.kind) {
              OpsCellKind.available => () => context.read<VendorOpsBloc>().add(
                VendorOpsSlotToggled(cell!),
              ),
              OpsCellKind.booked => () => onBookingTap(cell!.booking!),
              _ => null,
            },
            semantics: _semantics(r, d, wc, selected),
          );
        },
      );
    }
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: BookingsColors.divider),
          right: d < 6
              ? BorderSide(color: BookingsColors.divider)
              : BorderSide.none,
        ),
      ),
      child: content,
    );
  }

  String _semantics(int r, int d, OpsWeekCell wc, bool selected) {
    final DateTime day = table.days[d];
    final String when =
        '${AppDateFormat.weekdayShort(day)} ${AppDateFormat.day(day)}, '
        '${formatMinuteOfDay(table.rows[r])}';
    switch (wc.kind) {
      case OpsCellKind.available:
        return StringConstants.weekAvailableSlotSemantics(
          when,
          selected: selected,
          price: wc.cell!.price == null
              ? StringConstants.priceOnConfirmationLower
              : Money.npr(wc.cell!.price!),
        );
      case OpsCellKind.booked:
        final BookingModel b = wc.cell!.booking!;
        return StringConstants.weekBookedSlotSemantics(
          when,
          opsPhaseStyle(wc.cell!.phase!).label,
          b.playerName ?? StringConstants.customerLower,
          opsPaymentLabel(wc.cell!.payment!),
        );
      case OpsCellKind.closed:
        return StringConstants.slotNoteSemantics(
          when,
          wc.note ?? StringConstants.closedLower,
        );
      case OpsCellKind.past:
        return StringConstants.pastSlotSemantics(when);
      case null:
        return StringConstants.noSlotSemantics(when);
    }
  }
}

/// One slot of the week, worded like a row of the Day view.
class _CellBody extends StatelessWidget {
  const _CellBody({
    required this.cell,
    required this.selected,
    required this.onTap,
    required this.semantics,
  });

  final OpsWeekCell cell;
  final bool selected;
  final VoidCallback? onTap;
  final String semantics;

  /// The slot's fill and the text on it, by status.
  (Color, Color) get _colors => selected
      ? OpsHomeStyle.slotSelected
      : switch (cell.kind) {
          OpsCellKind.available => OpsHomeStyle.slotAvailable,
          OpsCellKind.booked => OpsHomeStyle.slotBooked,
          OpsCellKind.closed || OpsCellKind.past => OpsHomeStyle.slotDisabled,
          null => (Colors.transparent, HomeHeaderColors.hint),
        };

  @override
  Widget build(BuildContext context) {
    final BorderRadius radius = BorderRadius.circular(8);
    return Semantics(
      button: onTap != null,
      selected: selected,
      label: semantics,
      excludeSemantics: true,
      child: Material(
        color: _colors.$1,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: _lines(),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _lines() {
    final OpsCell? c = cell.cell;
    final Color ink = _colors.$2;
    switch (cell.kind) {
      case OpsCellKind.available:
        return <Widget>[
          _text(
            selected ? StringConstants.selected : StringConstants.available,
            size: OpsHomeStyle.label,
            color: ink,
            weight: FontWeight.w600,
          ),
          if (c?.price != null) _text(opsRupees(c!.price!), color: ink),
        ];
      case OpsCellKind.booked:
        // A booking's later hours only say that they belong to it.
        if (cell.continuation) {
          return <Widget>[_text(StringConstants.sameBooking, color: ink)];
        }
        final String name = c!.booking!.playerName?.trim() ?? '';
        return <Widget>[
          _text(
            name.isEmpty ? StringConstants.booked : name,
            size: OpsHomeStyle.label,
            color: ink,
            weight: FontWeight.w600,
          ),
          OpsBookingState(c, size: OpsHomeStyle.small, dot: 6, textColor: ink),
        ];
      case OpsCellKind.closed:
        return <Widget>[_text(c?.note ?? StringConstants.closed, color: ink)];
      case OpsCellKind.past:
        return <Widget>[
          // A quiet mark: whole columns of a word would drown the open hours.
          _text('–', color: ink),
        ];
      case null:
        return const <Widget>[];
    }
  }

  Widget _text(
    String text, {
    double size = OpsHomeStyle.small,
    required Color color,
    FontWeight weight = FontWeight.w400,
  }) => Text(
    text,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: OpsHomeStyle.text(size: size, color: color, weight: weight),
  );
}

/// The table's card, open on the right where it runs to the screen's edge.
BoxDecoration _tableCard(bool open) {
  if (!open) return OpsHomeStyle.card;
  return OpsHomeStyle.card.copyWith(
    borderRadius: BorderRadius.horizontal(
      left: OpsHomeStyle.cardRadius.topLeft,
    ),
  );
}

/// The table's first row: how much of the shown week can still be booked.
/// Without a count (still loading) only its label shows, at the same height.
class _WeekSummary extends StatelessWidget {
  const _WeekSummary({this.available, this.bleed = 0});

  final int? available;

  /// Keeps the count in line with the page while the table runs past it.
  final double bleed;

  static const double height = 40;

  @override
  Widget build(BuildContext context) {
    final int? count = available;
    final bool full = count == 0;
    return Container(
      height: height,
      padding: EdgeInsets.only(left: 12, right: bleed > 0 ? bleed : 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: BookingsColors.divider)),
      ),
      child: MergeSemantics(
        child: Row(
          children: <Widget>[
            Expanded(
              child: Text(
                full
                    ? StringConstants.fullThisWeek
                    : StringConstants.availableThisWeek,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: OpsHomeStyle.text(
                  size: OpsHomeStyle.small,
                  color: HomeHeaderColors.inkMuted,
                ),
              ),
            ),
            if (count != null && !full) ...<Widget>[
              const SizedBox(width: 12),
              Text(
                StringConstants.slotCountLabel(count),
                maxLines: 1,
                style: OpsHomeStyle.text(
                  size: OpsHomeStyle.medium,
                  color: HomeHeaderColors.green,
                  weight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TableSkeleton extends StatelessWidget {
  const _TableSkeleton({required this.rowCount, this.bleed = 0});

  final int rowCount;
  final double bleed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: StringConstants.loadingCourtWeek,
      child: ExcludeSemantics(
        child: Container(
          decoration: _tableCard(bleed > 0),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _WeekSummary(bleed: bleed),
              LayoutBuilder(
                builder: (BuildContext context, BoxConstraints c) {
                  final bool oneLine = c.maxWidth >= _TableState._oneLineFrom;
                  final double headerHeight = _TableState._headerHeightFor(
                    oneLine,
                  );
                  final double rowHeight = _TableState._rowHeightFor(oneLine);
                  final double timeWidth = oneLine
                      ? _TableState._timeWidthWide
                      : _TableState._timeWidthNarrow;
                  final double dayWidth = ((c.maxWidth - timeWidth) / 7).clamp(
                    _TableState._minDayWidth,
                    double.infinity,
                  );
                  // The grid and the placeholders are the same layout drawn
                  // twice: lines below, shimmering placeholders on top.
                  return Stack(
                    children: <Widget>[
                      _grid(
                        timeWidth,
                        dayWidth,
                        oneLine,
                        headerHeight: headerHeight,
                        rowHeight: rowHeight,
                        bones: false,
                      ),
                      Shimmer.fromColors(
                        baseColor: LightColor.skeletonBaseColor,
                        highlightColor: LightColor.skeletonHighlightColor,
                        child: _grid(
                          timeWidth,
                          dayWidth,
                          oneLine,
                          headerHeight: headerHeight,
                          rowHeight: rowHeight,
                          bones: true,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _grid(
    double timeWidth,
    double dayWidth,
    bool oneLine, {
    required double headerHeight,
    required double rowHeight,
    required bool bones,
  }) {
    final BorderSide line = BorderSide(color: BookingsColors.divider);
    final BorderSide softLine = BorderSide(color: BookingsColors.divider);
    Widget bone({double? width, double? height}) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: LightColor.skeletonBaseColor,
        borderRadius: BorderRadius.circular(4),
      ),
    );
    // In the placeholder layer cells paint nothing but their placeholder.
    BoxDecoration? frame(BoxDecoration decoration) => bones ? null : decoration;

    Widget header({required Widget child}) => Container(
      height: headerHeight,
      alignment: Alignment.center,
      decoration: frame(
        BoxDecoration(
          color: BookingsColors.surface,
          border: Border(bottom: line),
        ),
      ),
      child: bones ? child : null,
    );

    final Widget timeColumn = SizedBox(
      width: timeWidth,
      child: Column(
        children: <Widget>[
          header(child: bone(width: 44, height: 10)),
          for (int r = 0; r < rowCount; r++)
            Container(
              height: rowHeight,
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: frame(
                BoxDecoration(
                  border: Border(bottom: line, right: line),
                ),
              ),
              child: !bones
                  ? null
                  : oneLine
                  ? bone(width: timeWidth * 0.7, height: 11)
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        bone(width: timeWidth * 0.62, height: 10),
                        const SizedBox(height: 4),
                        bone(width: timeWidth * 0.5, height: 9),
                      ],
                    ),
            ),
        ],
      ),
    );

    final Widget days = SizedBox(
      width: dayWidth * 7,
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              for (int d = 0; d < 7; d++)
                SizedBox(
                  width: dayWidth,
                  child: header(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        bone(width: 24, height: 9),
                        const SizedBox(height: 4),
                        bone(width: 16, height: 11),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          for (int r = 0; r < rowCount; r++)
            Row(
              children: <Widget>[
                for (int d = 0; d < 7; d++)
                  Container(
                    width: dayWidth,
                    height: rowHeight,
                    padding: const EdgeInsets.all(3),
                    decoration: frame(
                      BoxDecoration(
                        border: Border(
                          bottom: line,
                          right: d < 6 ? softLine : BorderSide.none,
                        ),
                      ),
                    ),
                    child: bones ? bone() : null,
                  ),
              ],
            ),
        ],
      ),
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        timeColumn,
        // The days overflow sideways on narrow screens, as in the table;
        // the skeleton just clips them.
        Expanded(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            child: days,
          ),
        ),
      ],
    );
  }
}

class _Message extends StatelessWidget {
  const _Message({
    required this.icon,
    required this.text,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: BookingsColors.surface,
        borderRadius: OpsHomeStyle.cardRadius,
        border: Border.all(
          color: BookingsColors.cardBorder,
          width: OpsHomeStyle.cardLine,
        ),
      ),
      child: Column(
        children: <Widget>[
          Icon(icon, size: 30, color: LightColor.iconGrey),
          const SizedBox(height: 8),
          Text(
            text,
            textAlign: TextAlign.center,
            style: OpsHomeStyle.text(
              size: OpsHomeStyle.medium,
              color: HomeHeaderColors.hint,
            ),
          ),
          if (actionLabel != null && onAction != null)
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
        ],
      ),
    );
  }
}
