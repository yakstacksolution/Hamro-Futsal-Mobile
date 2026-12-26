import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hamro_futsal/core/utils/dimens.dart';
import 'package:hamro_futsal/features/dashboard/presentation/widgets/home_header_style.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hamro_futsal/core/theme/app_colors.dart';
import 'package:hamro_futsal/core/utils/currency.dart';
import 'package:hamro_futsal/core/utils/responsive.dart';
import 'package:hamro_futsal/core/widgets/app_message_view.dart';
import 'package:hamro_futsal/features/bookings/data/model/booking_model.dart';
import 'package:hamro_futsal/features/dashboard/presentation/page/dashboard_screen.dart';
import 'package:hamro_futsal/features/dashboard/presentation/widgets/bottom_navigation_bar.dart';
import 'package:hamro_futsal/features/vendor_operations/data/demo/vendor_ops_demo.dart';
import 'package:hamro_futsal/features/vendor_operations/data/manual_group_booking_service.dart';
import 'package:hamro_futsal/features/vendor_operations/data/service/vendor_ops_socket_service.dart';
import 'package:hamro_futsal/features/vendor_operations/data/vendor_ops_repository.dart';
import 'package:hamro_futsal/core/helper/share_preferences.dart';
import 'package:hamro_futsal/features/vendor_operations/domain/ops_models.dart';
import 'package:hamro_futsal/features/vendor_operations/presentation/bloc/vendor_ops_bloc.dart';
import 'package:hamro_futsal/features/vendor_operations/presentation/widgets/ops_court_cards.dart';
import 'package:hamro_futsal/features/vendor_operations/presentation/widgets/ops_style.dart';
import 'package:hamro_futsal/features/vendor_operations/presentation/widgets/ops_booking_details.dart';
import 'package:hamro_futsal/features/vendor_operations/presentation/widgets/ops_booking_panel.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/bookings_phone_style.dart';
import 'package:hamro_futsal/features/vendor_operations/presentation/widgets/ops_day_overview.dart';
import 'package:hamro_futsal/features/vendor_operations/presentation/widgets/ops_day_strip.dart';
import 'package:hamro_futsal/features/vendor_operations/presentation/widgets/ops_home_style.dart';
import 'package:hamro_futsal/features/vendor_operations/presentation/widgets/ops_toolbar.dart';
import 'package:hamro_futsal/features/vendor_operations/presentation/widgets/ops_week_table.dart';
import 'package:shimmer/shimmer.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';

/// The page margin of the player's home.
double _opsGutter(BuildContext context) => context.responsive<double>(
  mobile: AppDimens.paddingX20,
  tablet: AppDimens.paddingX32,
);

/// Nothing on phones: the first card sits right under the header, where the
/// player's home has its search.
double _opsHeaderTopGap(BuildContext context) =>
    context.responsive<double>(mobile: 0, tablet: 8);

class VendorOperationsHome extends StatefulWidget {
  const VendorOperationsHome({
    super.key,
    this.topInset = 0,
    this.repository,
    this.demo,
    this.operationalHomeEnabled = true,
    this.onHomeModeChanged,
    this.hasUnreadNotifications = false,
    this.onNotifications,
    this.userName,
  });

  final double topInset;

  final VendorOpsRepository? repository;

  final bool? demo;

  final bool operationalHomeEnabled;
  final ValueChanged<bool>? onHomeModeChanged;
  final bool hasUnreadNotifications;
  final VoidCallback? onNotifications;

  final String? userName;

  @override
  State<VendorOperationsHome> createState() => _VendorOperationsHomeState();
}

class _VendorOperationsHomeState extends State<VendorOperationsHome> {
  late bool _demo = widget.demo ?? kVendorOpsDemoByDefault;

  final VendorOpsDemoStore _demoStore = VendorOpsDemoStore();

  @override
  Widget build(BuildContext context) {
    return BlocProvider<VendorOpsBloc>(
      key: ValueKey<bool>(_demo),
      create: (_) => VendorOpsBloc(
        repository: _demo
            ? DemoVendorOpsRepository(_demoStore)
            : widget.repository,
        // Demo data never goes live.
        socket: _demo ? const NoopVendorOpsSocketService() : null,
        weekStartMode: OpsWeekStart.fromKey(AppSettings().vendorOpsWeekStart),
      )..add(const VendorOpsStarted()),
      child: BlocListener<VendorOpsBloc, VendorOpsState>(
        listenWhen: (VendorOpsState a, VendorOpsState b) =>
            a.weekStartMode != b.weekStartMode,
        listener: (BuildContext context, VendorOpsState state) {
          if (AppSettings().isInitialized) {
            AppSettings().vendorOpsWeekStart = state.weekStartMode.key;
          }
        },
        child: _OperationsView(
          topInset: widget.topInset,
          demo: _demo,
          service: _demo ? demoBookingService(_demoStore) : null,
          operationalHomeEnabled: widget.operationalHomeEnabled,
          onHomeModeChanged: widget.onHomeModeChanged,
          hasUnreadNotifications: widget.hasUnreadNotifications,
          onNotifications: widget.onNotifications,
          userName: widget.userName,
          onDemoChanged: (bool value) => setState(() => _demo = value),
        ),
      ),
    );
  }
}

class _OperationsView extends StatefulWidget {
  const _OperationsView({
    required this.topInset,
    required this.demo,
    required this.onDemoChanged,
    required this.operationalHomeEnabled,
    required this.hasUnreadNotifications,
    this.service,
    this.onHomeModeChanged,
    this.onNotifications,
    this.userName,
  });

  final double topInset;
  final bool demo;
  final ValueChanged<bool> onDemoChanged;
  final bool operationalHomeEnabled;
  final bool hasUnreadNotifications;
  final ValueChanged<bool>? onHomeModeChanged;
  final VoidCallback? onNotifications;
  final String? userName;

  final ManualGroupBookingService? service;

  @override
  State<_OperationsView> createState() => _OperationsViewState();
}

class _OperationsViewState extends State<_OperationsView> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Kept alive behind the other tabs, and while the app is away.
    DashboardScreen.selectedNavIndex.addListener(_onShown);
    _lifecycle = AppLifecycleListener(onResume: _onShown);
  }

  void _onShown() {
    if (!mounted || DashboardScreen.selectedNavIndex.value != 0) return;
    context.read<VendorOpsBloc>().add(const VendorOpsShown());
  }

  @override
  void dispose() {
    DashboardScreen.selectedNavIndex.removeListener(_onShown);
    _lifecycle.dispose();
    super.dispose();
  }

  static const double _panelWidth = 380;
  static const double _wideBreakpoint = 900;

  bool _panelOpen = false;

  bool _isWide(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= _wideBreakpoint;

  void _openBooking(BuildContext context) {
    if (_isWide(context)) {
      setState(() => _panelOpen = !_panelOpen);
    } else {
      _openBookingSheet(context);
    }
  }

  Future<void> _openBookingSheet(BuildContext context) {
    final VendorOpsBloc bloc = context.read<VendorOpsBloc>();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      // Only the panel closes the sheet — its close and Back buttons, or
      // system back through its PopScope — so a booking in progress is never
      // dropped by a stray swipe or a tap outside, and held slots are asked
      // about first.
      enableDrag: false,
      isDismissible: false,
      backgroundColor: LightColor.cardColor,
      clipBehavior: Clip.antiAlias,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext sheetContext) => BlocProvider<VendorOpsBloc>.value(
        value: bloc,
        // Lifts the form above the keyboard. Only this inset widget follows
        // the keyboard's animation; the sheet below it is not rebuilt.
        child: _KeyboardInsetPadding(
          child: DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.92,
            minChildSize: 0.92,
            maxChildSize: 0.92,
            builder: (BuildContext context, ScrollController controller) =>
                OpsBookingPanel(
                  service: widget.service,
                  scrollController: controller,
                  inSheet: true,
                  onClose: () => _closeSheet(sheetContext),
                ),
          ),
        ),
      ),
    );
  }

  void _closeSheet(BuildContext sheetContext) {
    final ModalRoute<Object?>? route = ModalRoute.of(sheetContext);
    if (route == null || !route.isActive) return;
    final NavigatorState navigator = Navigator.of(sheetContext);
    if (route.isCurrent) {
      navigator.pop();
    } else {
      // Something (a dialog) is above it: take the sheet out from under it
      // rather than popping what is on top.
      navigator.removeRoute(route);
    }
  }

  void _openDetails(BuildContext context, BookingModel booking) {
    showOpsBookingDetails(
      context,
      booking,
      demo: widget.demo,
      nowMinute: context.read<VendorOpsBloc>().state.board?.nowMinute,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool wide = _isWide(context);
    final double navInset = context.isTabletOrWider
        ? 0
        : CustomBottomNavigationBar.heightOf(context);

    return BlocListener<VendorOpsBloc, VendorOpsState>(
      // Open on every slot added, not only on the first: closing the panel
      // keeps the selection, so the next tap only grows a selection that is
      // already non-empty — and the panel used to stay closed for good.
      listenWhen: (VendorOpsState a, VendorOpsState b) =>
          b.selection.keys.any((String key) => !a.selection.containsKey(key)),
      listener: (BuildContext context, _) {
        if (wide && !_panelOpen) setState(() => _panelOpen = true);
      },
      child: ColoredBox(
        color: BookingsColors.page,
        child: Column(
          children: <Widget>[
            SizedBox(height: widget.topInset),
            OpsToolbar(
              operationalHomeEnabled: widget.operationalHomeEnabled,
              onHomeModeChanged: widget.onHomeModeChanged,
              hasUnreadNotifications: widget.hasUnreadNotifications,
              onNotifications: widget.onNotifications,
              userName: widget.userName,
              onManualBooking: () => _openBooking(context),
            ),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Expanded(
                    child: _PlayerHomeText(
                      child: Stack(
                        children: <Widget>[
                          _Content(
                            demo: widget.demo,
                            onDemoChanged: widget.onDemoChanged,
                            bottomInset: navInset + (wide ? 16 : 96),
                            onBookingTap: (BookingModel b) =>
                                _openDetails(context, b),
                          ),
                          if (!wide)
                            Positioned(
                              left: 12,
                              right: 12,
                              bottom: navInset + 10,
                              child: _SelectionBar(
                                onReview: () => _openBookingSheet(context),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    child: wide && _panelOpen
                        ? Container(
                            width: _panelWidth,
                            decoration: BoxDecoration(
                              color: LightColor.cardColor,
                              border: Border(
                                left: BorderSide(
                                  color: LightColor.dividerColor,
                                ),
                              ),
                            ),
                            child: OpsBookingPanel(
                              service: widget.service,
                              onClose: () => setState(() => _panelOpen = false),
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The player home's typeface, also for text that names no style of its own.
class _PlayerHomeText extends StatelessWidget {
  const _PlayerHomeText({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => HomeHeaderTheme(
    child: Builder(
      builder: (BuildContext context) => DefaultTextStyle(
        style: Theme.of(context).textTheme.bodyMedium ?? const TextStyle(),
        child: child,
      ),
    ),
  );
}

/// Pads [child] by the keyboard's height.
///
/// The inset is read here rather than in the sheet's builder: read there, it
/// made the whole sheet — every field of the booking form — rebuild on each
/// frame of the keyboard opening or closing (e.g. when a scroll dismisses it).
/// Here only this padding rebuilds, and [child] is reused as is.
class _KeyboardInsetPadding extends StatelessWidget {
  const _KeyboardInsetPadding({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: child,
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({
    required this.bottomInset,
    required this.onBookingTap,
    required this.demo,
    required this.onDemoChanged,
  });

  final bool demo;
  final ValueChanged<bool> onDemoChanged;

  final double bottomInset;
  final OpsBookingTap onBookingTap;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<VendorOpsBloc, VendorOpsState>(
      buildWhen: (VendorOpsState a, VendorOpsState b) =>
          a.status != b.status ||
          a.courts.isEmpty != b.courts.isEmpty ||
          a.bookingsError != b.bookingsError ||
          a.errorMessage != b.errorMessage,
      builder: (BuildContext context, VendorOpsState state) {
        final VendorOpsBloc bloc = context.read<VendorOpsBloc>();
        switch (state.status) {
          case VendorOpsStatus.initial:
          case VendorOpsStatus.loading:
            return const _LoadingSkeleton();
          case VendorOpsStatus.failure:
            return AppMessageView(
              icon: Icons.cloud_off_rounded,
              title: StringConstants.couldNotLoadYourVenues,
              message:
                  state.errorMessage ?? StringConstants.checkConnectionAndRetry,
              actionLabel: StringConstants.retry,
              onAction: () => bloc.add(const VendorOpsStarted()),
            );
          case VendorOpsStatus.success:
            break;
        }
        if (state.courts.isEmpty) {
          return AppMessageView(
            icon: Icons.stadium_outlined,
            title: StringConstants.noVenuesToManageYet,
            message: StringConstants.noVenuesToManageMessage,
            actionLabel: StringConstants.refresh,
            onAction: () => bloc.add(const VendorOpsStarted()),
          );
        }
        final double gutter = _opsGutter(context);
        return RefreshIndicator(
          color: LightColor.secondaryColor,
          onRefresh: () {
            final Completer<void> done = Completer<void>();
            bloc.add(VendorOpsRefreshed(completer: done));
            return done.future;
          },
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            scrollCacheExtent: const ScrollCacheExtent.pixels(700),
            slivers: <Widget>[
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  gutter,
                  _opsHeaderTopGap(context),
                  gutter,
                  0,
                ),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      // if (demo || kVendorOpsDemoByDefault) ...<Widget>[
                      // _DemoBanner(demo: demo, onChanged: onDemoChanged),
                      // const SizedBox(height: 12),
                      // ],
                      if (state.bookingsError)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _InlineError(
                            message:
                                state.errorMessage ??
                                StringConstants.bookingsForDateCouldNotLoad,
                            onRetry: () => bloc.add(const VendorOpsRefreshed()),
                          ),
                        ),
                      const OpsDayOverview(),
                      SizedBox(
                        height: context.responsive<double>(
                          mobile: 18,
                          tablet: 20,
                          desktop: 22,
                          large: 24,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              _AvailabilitySection(onBookingTap: onBookingTap),
              SliverToBoxAdapter(child: SizedBox(height: bottomInset)),
            ],
          ),
        );
      },
    );
  }
}

class _SelectionBar extends StatelessWidget {
  const _SelectionBar({required this.onReview});

  final VoidCallback onReview;

  static const Duration _motion = Duration(milliseconds: 220);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<VendorOpsBloc, VendorOpsState>(
      buildWhen: (VendorOpsState a, VendorOpsState b) =>
          a.selection != b.selection,
      builder: (BuildContext context, VendorOpsState state) {
        return AnimatedSwitcher(
          duration: _motion,
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeInCubic,
          transitionBuilder: (Widget child, Animation<double> a) =>
              FadeTransition(
                opacity: a,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.4),
                    end: Offset.zero,
                  ).animate(a),
                  child: child,
                ),
              ),
          child: state.selection.isEmpty
              ? const SizedBox.shrink(key: ValueKey<bool>(false))
              : KeyedSubtree(
                  key: const ValueKey<bool>(true),
                  child: _bar(context, state),
                ),
        );
      },
    );
  }

  Widget _bar(BuildContext context, VendorOpsState state) {
    final int slots = state.selection.length;
    final int courts = state.selection.values
        .map((OpsSelectionItem i) => i.courtId)
        .toSet()
        .length;
    final Iterable<double?> prices = state.selection.values.map(
      (OpsSelectionItem i) => i.price,
    );
    final bool anyPriced = prices.any((double? p) => p != null);
    final bool allPriced = prices.every((double? p) => p != null);
    final double estimate = prices.fold<double>(
      0,
      (double sum, double? p) => sum + (p ?? 0),
    );

    final String headline = StringConstants.selectionHeadline(
      slots,
      formatHours(state.selectedMinutes),
    );
    // Unpriced slots are priced by the server on confirmation, so a partial
    // total is a floor, not the estimate.
    final String price = !anyPriced
        ? StringConstants.priceOnConfirmation
        : StringConstants.estimatedPrice(
            Money.npr(estimate),
            allPriced: allPriced,
          );
    final String detail = StringConstants.courtsPriceDetail(courts, price);

    const Color fg = LightColor.onBrandSurface;
    const List<FontFeature> figures = <FontFeature>[
      FontFeature.tabularFigures(),
    ];
    return Semantics(
      container: true,
      label: StringConstants.selectedSummarySemantics(headline, detail),
      child: Material(
        color: LightColor.secondaryColor,
        elevation: 6,
        shadowColor: LightColor.secondaryColor.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onReview,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 60),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 10, 8),
              child: Row(
                children: <Widget>[
                  IconButton(
                    tooltip: StringConstants.clearSelection,
                    visualDensity: VisualDensity.compact,
                    color: fg,
                    icon: const Icon(Icons.close_rounded, size: 20),
                    onPressed: () => context.read<VendorOpsBloc>().add(
                      const VendorOpsSelectionCleared(),
                    ),
                  ),
                  const SizedBox(width: 2),
                  Expanded(
                    child: ExcludeSemantics(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Text(
                            headline,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: fg,
                              fontSize: 14.5,
                              fontWeight: FontWeight.w800,
                              fontFeatures: figures,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            detail,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: fg.withValues(alpha: 0.85),
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              fontFeatures: figures,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  FilledButton(
                    onPressed: onReview,
                    style: FilledButton.styleFrom(
                      backgroundColor: fg,
                      foregroundColor: LightColor.secondaryColor,
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      minimumSize: const Size(0, 40),
                    ),
                    child: Text(
                      StringConstants.review,
                      style: const TextStyle(fontWeight: FontWeight.w800),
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

class _InlineError extends StatelessWidget {
  const _InlineError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 6, 8),
      decoration: BoxDecoration(
        color: LightColor.redLightColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: <Widget>[
          Icon(
            Icons.error_outline_rounded,
            color: LightColor.redColor,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: LightColor.onRedLightColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(onPressed: onRetry, child: Text(StringConstants.retry)),
        ],
      ),
    );
  }
}

class _LoadingSkeleton extends StatelessWidget {
  const _LoadingSkeleton();

  @override
  Widget build(BuildContext context) {
    Widget bone(double h, {double? w, double r = 12}) => Container(
      height: h,
      width: w,
      decoration: BoxDecoration(
        color: LightColor.skeletonBaseColor,
        borderRadius: BorderRadius.circular(r),
      ),
    );
    return Semantics(
      label: StringConstants.loadingTodaysOperations,
      child: ExcludeSemantics(
        child: Shimmer.fromColors(
          baseColor: LightColor.skeletonBaseColor,
          highlightColor: LightColor.skeletonHighlightColor,
          child: ListView(
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.symmetric(
              horizontal: _opsGutter(context),
              vertical: _opsHeaderTopGap(context),
            ),
            // The summary card, the title, the days and the first court.
            children: <Widget>[
              bone(166, r: 8),
              const SizedBox(height: 28),
              bone(24, w: 130, r: 6),
              const SizedBox(height: 28),
              bone(16, w: 160, r: 6),
              const SizedBox(height: 18),
              bone(50, r: 10),
              const SizedBox(height: 12),
              bone(300, r: 14),
            ],
          ),
        ),
      ),
    );
  }
}

class _AvailabilitySection extends StatefulWidget {
  const _AvailabilitySection({required this.onBookingTap});

  final OpsBookingTap onBookingTap;

  @override
  State<_AvailabilitySection> createState() => _AvailabilitySectionState();
}

class _AvailabilitySectionState extends State<_AvailabilitySection> {
  OpsBookingTap get onBookingTap => widget.onBookingTap;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<VendorOpsBloc, VendorOpsState>(
      buildWhen: (VendorOpsState a, VendorOpsState b) =>
          a.view != b.view || a.date != b.date,
      builder: (BuildContext context, VendorOpsState state) {
        // Read here, not in the width builder: a change then rebuilds this
        // builder, which hands the width builder a fresh widget.
        final double gutter = _opsGutter(context);
        final bool tabletOrWider = context.isTabletOrWider;
        // The content's width decides where the view's controls go. Only the
        // breakpoint matters, so scrolling (which changes the sliver
        // constraints every frame) no longer rebuilds the whole board.
        return OpsSliverWidthBuilder<bool>(
          select: (double width) => width >= _barControlsMinWidth,
          builder: (BuildContext context, bool roomForBar) =>
              _sections(state, gutter, tabletOrWider && roomForBar),
        );
      },
    );
  }

  static const double _barControlsMinWidth = 720;

  void _onViewChanged(OpsAvailabilityView v) =>
      context.read<VendorOpsBloc>().add(VendorOpsViewChanged(v));

  Widget _sections(VendorOpsState state, double gutter, bool wide) {
    final bool week = state.view == OpsAvailabilityView.week;
    // Tablet and desktop, given the room: the week's dates ride in the pinned
    // bar, between the title and the Day / Week tabs, always in reach.
    final bool weekInBar = week && wide;
    return SliverMainAxisGroup(
      slivers: <Widget>[
        SliverPersistentHeader(
          pinned: true,
          delegate: _AvailabilityHeaderDelegate(
            view: state.view,
            gutter: gutter,
            weekControls: weekInBar,
            background: BookingsColors.page,
            onChanged: _onViewChanged,
          ),
        ),
        if (week)
          SliverPadding(
            padding: EdgeInsets.only(left: gutter),
            sliver: SliverToBoxAdapter(
              child: OpsWeekTableView(
                onBookingTap: onBookingTap,
                rightInset: gutter,
                // The day header sticks under the pinned Availability bar.
                stickyTop: _AvailabilityHeaderDelegate._height,
                showWeekControls: !weekInBar,
              ),
            ),
          )
        else
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: gutter),
            sliver: _DayAvailability(
              date: state.date,
              onBookingTap: onBookingTap,
            ),
          ),
      ],
    );
  }
}

class _AvailabilityHeaderDelegate extends SliverPersistentHeaderDelegate {
  const _AvailabilityHeaderDelegate({
    required this.view,
    required this.gutter,
    required this.background,
    required this.onChanged,
    this.weekControls = false,
  });

  final OpsAvailabilityView view;
  final double gutter;

  /// Handed in, so that the bar is drawn again when light and dark change.
  final Color background;

  final bool weekControls;
  final ValueChanged<OpsAvailabilityView> onChanged;

  static const double _height = 52;

  @override
  double get minExtent => _height;

  @override
  double get maxExtent => _height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Material(
      color: background,
      elevation: overlapsContent ? 2 : 0,
      shadowColor: LightColor.shadowColor,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: gutter, vertical: 8),
        child: Row(
          children: <Widget>[
            Expanded(
              flex: weekControls ? 0 : 1,
              child: Text(
                StringConstants.availability,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: OpsHomeStyle.text(
                  size: OpsHomeStyle.large,
                  weight: FontWeight.w700,
                ),
              ),
            ),
            if (weekControls) ...<Widget>[
              const SizedBox(width: 16),
              const Expanded(
                child: Align(
                  alignment: Alignment.centerRight,
                  child: OpsWeekControls(),
                ),
              ),
              Container(
                width: 1,
                height: 24,
                margin: const EdgeInsets.only(left: 4, right: 16),
                color: BookingsColors.cardBorder,
              ),
            ],
            SizedBox(
              width: 124,
              child: _ViewTabs(value: view, onChanged: onChanged),
            ),
          ],
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(_AvailabilityHeaderDelegate oldDelegate) =>
      oldDelegate.view != view ||
      oldDelegate.gutter != gutter ||
      oldDelegate.background != background ||
      oldDelegate.weekControls != weekControls ||
      oldDelegate.onChanged != onChanged;
}

class _DayAvailability extends StatelessWidget {
  const _DayAvailability({required this.date, required this.onBookingTap});

  final DateTime date;
  final OpsBookingTap onBookingTap;

  /// Wider than this the seven days would drift apart.
  static const double _stripMaxWidth = 560;

  @override
  Widget build(BuildContext context) {
    return SliverMainAxisGroup(
      slivers: <Widget>[
        SliverToBoxAdapter(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _stripMaxWidth),
              child: OpsDayStrip(date: date),
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 12)),
        OpsCourtCardsSliver(onBookingTap: onBookingTap),
      ],
    );
  }
}

class _ViewTabs extends StatelessWidget {
  const _ViewTabs({required this.value, required this.onChanged});

  final OpsAvailabilityView value;
  final ValueChanged<OpsAvailabilityView> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget tab(OpsAvailabilityView v, String label, String hint) {
      final bool selected = v == value;
      return Expanded(
        child: Semantics(
          button: true,
          selected: selected,
          label: '$label. $hint',
          child: ExcludeSemantics(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onChanged(v),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected ? BookingsColors.surface : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  label,
                  style: OpsHomeStyle.text(
                    size: OpsHomeStyle.label,
                    color: selected
                        ? HomeHeaderColors.ink
                        : HomeHeaderColors.inkMuted,
                    weight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: OpsHomeStyle.track,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          tab(
            OpsAvailabilityView.day,
            StringConstants.day,
            StringConstants.everyCourtToday,
          ),
          tab(
            OpsAvailabilityView.week,
            StringConstants.week,
            StringConstants.oneCourtWholeWeek,
          ),
        ],
      ),
    );
  }
}
