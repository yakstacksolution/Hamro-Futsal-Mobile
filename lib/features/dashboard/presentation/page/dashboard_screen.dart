import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hamro_futsal/core/helper/share_preferences.dart';
import 'package:hamro_futsal/core/socket/reverb_connection.dart';
import 'package:hamro_futsal/features/bookings/presentation/pages/bookings_page.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/bookings_phone_style.dart';
import 'package:hamro_futsal/features/dashboard/presentation/page/futsal_home_page.dart';
import 'package:hamro_futsal/features/message/presentation/pages/messages_page.dart';
import 'package:hamro_futsal/features/mobile_banner/presentation/widgets/mobile_banner_dialog.dart';
import 'package:hamro_futsal/features/notifications/data/repositories/notification_repository_impl.dart';
import 'package:hamro_futsal/features/notifications/domain/repository/notification_repository.dart';
import 'package:hamro_futsal/features/wishlist/presentation/pages/wishlist_page.dart';
import 'package:hamro_futsal/core/routers/app_router_params.dart';
import 'package:hamro_futsal/core/theme/app_colors.dart';
import 'package:hamro_futsal/core/theme/futsal_theme.dart';
import 'package:hamro_futsal/core/utils/app_utils.dart';
import 'package:hamro_futsal/core/utils/dimens.dart';
import 'package:hamro_futsal/core/utils/responsive.dart';
import 'package:hamro_futsal/features/dashboard/presentation/widgets/bottom_navigation_bar.dart';
import 'package:hamro_futsal/features/dashboard/presentation/widgets/dashboard_side_nav.dart';
import 'package:hamro_futsal/features/dashboard/presentation/widgets/category_filter_widget.dart';
import 'package:hamro_futsal/features/public/data/repositories/public_repository_impl.dart';
import 'package:hamro_futsal/features/public/domain/usecase/get_category_filter_use_case.dart';
import 'package:hamro_futsal/features/public/presentation/bloc/category_filter/category_filter_bloc.dart';
import 'package:hamro_futsal/features/dashboard/presentation/widgets/home_action_icon.dart';
import 'package:hamro_futsal/features/dashboard/presentation/widgets/home_header_style.dart';
import 'package:hamro_futsal/features/dashboard/presentation/widgets/search_bar_widget.dart';
import 'package:hamro_futsal/features/dashboard/presentation/widgets/sports_row.dart';
import 'package:hamro_futsal/features/public/domain/usecase/get_court_options_use_case.dart';
import 'package:hamro_futsal/features/public/presentation/bloc/venue_types/venue_types_cubit.dart';
import 'package:hamro_futsal/features/public/presentation/models/venue_filter.dart';
import 'package:hamro_futsal/features/profile/presentation/profile_bloc/profile_bloc.dart';
import 'package:hamro_futsal/features/profile/presentation/pages/profile_page.dart';
import 'package:hamro_futsal/core/helper/device_location_helper.dart';
import 'package:hamro_futsal/features/vendor_operations/presentation/pages/vendor_operations_home.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  static final ValueNotifier<int> selectedNavIndex = ValueNotifier<int>(0);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  final ValueNotifier<int> _selectedNavIndexNotifier =
      DashboardScreen.selectedNavIndex;
  final ValueNotifier<VenueFilter> _venueFilterNotifier =
      ValueNotifier<VenueFilter>(VenueFilter.empty);
  late final ValueNotifier<bool> _vendorOperationalHomeNotifier;
  late final CategoryFilterBloc _categoryFilterBloc;
  late final VenueTypesCubit _venueTypesCubit;
  bool _hasHandledVendorOnboarding = false;
  bool _hasUnreadNotifications = false;
  int _notificationRefreshGeneration = 0;
  late final Set<int> _visitedTabIndexes;

  late final AnimationController _headerController;
  late final Animation<Offset> _headerOffset;

  final ValueNotifier<double> _homeHeaderHeight = ValueNotifier<double>(0);

  @override
  void initState() {
    super.initState();
    _vendorOperationalHomeNotifier = ValueNotifier<bool>(
      AppSettings().vendorOperationalHome,
    );
    _visitedTabIndexes = <int>{_selectedNavIndexNotifier.value};
    _headerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
      value: 1,
    );
    // Linear on purpose: the header must move exactly as far as the finger.
    _headerOffset = Tween<Offset>(
      begin: const Offset(0, -1),
      end: Offset.zero,
    ).animate(_headerController);
    _categoryFilterBloc = CategoryFilterBloc(
      GetCategoryFilterUseCase(PublicRepositoryImpl()),
    );
    _venueTypesCubit = VenueTypesCubit(
      GetCourtOptionsUseCase(PublicRepositoryImpl()),
    );
    if (_selectedNavIndexNotifier.value == 0) _fetchHomeFiltersIfNeeded();
    // The router keeps signed-out users off this screen, but a session can also
    // end while it is alive; neither the socket nor the badge has anything to
    // fetch without one.
    if (AppSettings().hasSession) {
      ReverbConnection.instance.connect();
      _refreshNotificationBadge();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) MobileBannerPresenter.showIfAny(context);
      });
    }
    DeviceLocationHelper.instance.ensurePosition();
    _selectedNavIndexNotifier.addListener(_onNavIndexChanged);
  }

  void _onNavIndexChanged() {
    final int selectedIndex = _selectedNavIndexNotifier.value;
    _visitedTabIndexes.add(selectedIndex);
    // Coming back to home always shows the header, whatever it was left at.
    _headerController.value = 1;

    if (selectedIndex == 0) {
      _fetchHomeFiltersIfNeeded();
      return;
    }

    final VenueFilter filter = _venueFilterNotifier.value;
    if (filter.search == null) return;
    _venueFilterNotifier.value = filter.copyWith(clearSearch: true);
  }

  bool _onHomeScroll(ScrollNotification notification) {
    // Only the feed itself: horizontal carousels and nested scrollables must
    // not move the header.
    if (notification.depth != 0 || notification.metrics.axis != Axis.vertical) {
      return false;
    }
    final double headerHeight = _homeHeaderHeight.value;
    if (headerHeight <= 0) return false;

    final ScrollMetrics metrics = notification.metrics;
    // The header may never be hidden by more than the feed has scrolled:
    // otherwise the space the feed reserves for it would show as a blank band.
    final double maxHidden = (metrics.pixels - metrics.minScrollExtent).clamp(
      0.0,
      headerHeight,
    );
    final double hidden = (1 - _headerController.value) * headerHeight;

    if (notification is ScrollUpdateNotification) {
      // The bounce back after overscrolling past the end reads as an upward
      // scroll; ignore it so reaching the bottom does not pull the header in.
      if (metrics.pixels > metrics.maxScrollExtent) return false;
      final double delta = notification.scrollDelta ?? 0;
      if (delta == 0) return false;
      final double next = (hidden + delta).clamp(0.0, maxHidden);
      if (next != hidden) {
        // Assigning the value also stops any snap still running.
        _headerController.value = 1 - next / headerHeight;
      }
    } else if (notification is ScrollEndNotification) {
      // Never leave it half-shown: settle to whichever end is nearer, and
      // shown whenever there is not enough scroll to hide it fully.
      if (hidden == 0 || hidden == headerHeight) return false;
      final bool hide = hidden > headerHeight / 2 && maxHidden >= headerHeight;
      _headerController.animateTo(hide ? 0 : 1, curve: Curves.easeOutCubic);
    }
    return false;
  }

  void _fetchHomeFiltersIfNeeded() {
    if (_venueTypesCubit.state.status != VenueTypesStatus.success) {
      _venueTypesCubit.load();
    }
    if (_categoryFilterBloc.state.status == CategoryFilterStatus.loading ||
        _categoryFilterBloc.state.status == CategoryFilterStatus.success) {
      return;
    }
    _categoryFilterBloc.add(const FetchCategoryFilterEvent());
  }

  Future<void> _refreshNotificationBadge() async {
    if (!AppSettings().hasSession) return;
    final int generation = ++_notificationRefreshGeneration;
    final result = await NotificationRepositoryImpl().getNotifications(
      filter: NotificationFilter.all,
      perPage: 1,
    );
    if (!mounted || generation != _notificationRefreshGeneration) return;

    result.fold(
      (_) {},
      (page) => setState(() => _hasUnreadNotifications = page.unreadCount > 0),
    );
  }

  Future<void> _openNotifications() async {
    await context.pushNamed(AppRouterParams.notifications.name);
    if (!mounted) return;
    await _refreshNotificationBadge();
  }

  bool? get _isVendorHome {
    final ProfileState profile = context.watch<ProfileBloc>().state;
    final String? role = profile.profile?.data.role;
    if (role == null || role.trim().isEmpty) {
      return profile.status == ProfileStatus.initial ||
              profile.status == ProfileStatus.loading
          ? null
          : false;
    }
    return role.trim().toLowerCase() == 'vendor' &&
        _vendorOperationalHomeNotifier.value;
  }

  bool get _isVendorAccount {
    final ProfileState profile = context.watch<ProfileBloc>().state;
    return profile.profile?.data.role.trim().toLowerCase() == 'vendor';
  }

  void _setVendorOperationalHome(bool enabled) {
    AppSettings().vendorOperationalHome = enabled;
    _vendorOperationalHomeNotifier.value = enabled;
    if (!enabled) _fetchHomeFiltersIfNeeded();
  }

  void _onBottomIconPressed(int index) {
    _selectedNavIndexNotifier.value = index;
  }

  Future<void> _openVenueFilter() async {
    final VenueFilter? result = await context.pushNamed<VenueFilter>(
      AppRouterParams.venueFilter.name,
      extra: _venueFilterNotifier.value,
    );
    if (result != null) {
      _venueFilterNotifier.value = _withCurrentLocation(
        // Search and categories live on the home page, not on the Filters page,
        // so its result does not carry them.
        result.copyWith(
          search: _venueFilterNotifier.value.search,
          categoryFilterIds: _venueFilterNotifier.value.categoryFilterIds,
        ),
      );
    }
  }

  void _onSearchSubmitted(String term) {
    final String trimmed = term.trim();
    _venueFilterNotifier.value = _withCurrentLocation(
      _venueFilterNotifier.value.copyWith(
        search: trimmed.isEmpty ? null : trimmed,
        clearSearch: trimmed.isEmpty,
      ),
    );
  }

  void _onSportChanged(int? venueTypeId) {
    _venueFilterNotifier.value = _withCurrentLocation(
      _venueFilterNotifier.value.copyWith(
        venueTypeId: venueTypeId,
        clearVenueTypeId: venueTypeId == null,
      ),
    );
  }

  void _onCategoryFilterChanged(Set<int> ids) {
    _venueFilterNotifier.value = _withCurrentLocation(
      _venueFilterNotifier.value.copyWith(categoryFilterIds: ids),
    );
  }

  VenueFilter _withCurrentLocation(VenueFilter filter) {
    final position = DeviceLocationHelper.instance.position.value;
    if (position == null) {
      return filter.copyWith(clearLocation: true, clearRadius: true);
    }
    return filter.copyWith(
      latitude: position.latitude,
      longitude: position.longitude,
      radius: filter.radius ?? 10,
    );
  }

  String _greetingName() {
    final ProfileState profileState = context.watch<ProfileBloc>().state;
    return profileState.profile?.data.fullName.trim().isNotEmpty == true
        ? profileState.profile!.data.fullName.trim().split(' ').first
        : StringConstants.greetingFallbackName;
  }

  Widget _appBar() {
    final AppUtils appUtils = AppUtils();
    final bool isVendorAccount = _isVendorAccount;
    final String firstName = _greetingName();

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: context.responsive<double>(
          mobile: AppDimens.paddingX20,
          tablet: AppDimens.paddingX32,
        ),
        vertical: AppDimens.paddingX10,
      ),
      child: HomeGreeting(
        text: StringConstants.greetingWithName(appUtils.greeting(), firstName),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (isVendorAccount) ...<Widget>[
              // Where a tap goes, not where you are.
              HomeActionIcon(
                glyph: BookingsGlyph.dashboard,
                tooltip: StringConstants.showOperationsHome,
                onTap: () => _setVendorOperationalHome(true),
              ),
              const SizedBox(width: AppDimens.paddingX8),
            ],
            HomeActionIcon(
              glyph: BookingsGlyph.bell,
              tooltip: StringConstants.notifications,
              onTap: _openNotifications,
              showDot: _hasUnreadNotifications,
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    // The nav-index notifier is static and shared, so only the listener goes.
    _selectedNavIndexNotifier.removeListener(_onNavIndexChanged);
    _headerController.dispose();
    _homeHeaderHeight.dispose();
    _vendorOperationalHomeNotifier.dispose();
    _categoryFilterBloc.close();
    _venueTypesCubit.close();
    _venueFilterNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Provided here, above both the header's filters and the home tab's venue
    // list, so the list's "Retry" can refetch the filters too.
    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<CategoryFilterBloc>.value(value: _categoryFilterBloc),
        BlocProvider<VenueTypesCubit>.value(value: _venueTypesCubit),
      ],
      child: _buildScaffold(context),
    );
  }

  Widget _buildScaffold(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: LightColor.background,
      body: BlocListener<ProfileBloc, ProfileState>(
        listener: (BuildContext context, ProfileState state) {
          final bool requiresVendorOnboarding =
              state.profile?.data.requiresVendorOnboarding == true &&
              state.status == ProfileStatus.success;

          if (requiresVendorOnboarding && !_hasHandledVendorOnboarding) {
            _hasHandledVendorOnboarding = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted) return;
              final bool isDashboardOnTop =
                  ModalRoute.of(context)?.isCurrent ?? false;
              if (!isDashboardOnTop) return;
              final String? futsalSlug = state.profile!.data.futsalSlug;
              context.pushNamed(
                AppRouterParams.vendorStepper.name,
                queryParameters: {
                  'futsalId': state.profile!.data.futsalId.toString(),
                  if (futsalSlug != null && futsalSlug.isNotEmpty)
                    'futsalSlug': futsalSlug,
                  'mainStep': state.profile!.data.mainStep.toString(),
                  'subStep': state.profile!.data.subStep.toString(),
                },
              );
            });
          }

          if (!requiresVendorOnboarding) {
            _hasHandledVendorOnboarding = false;
          }
        },
        child: ListenableBuilder(
          listenable: Listenable.merge(<Listenable>[
            _selectedNavIndexNotifier,
            _vendorOperationalHomeNotifier,
          ]),
          // Behind the status bar, in line with the page below it.
          builder: (BuildContext context, Widget? child) =>
              ColoredBox(color: _pageColor, child: child),
          child: SafeArea(
            bottom: context.isTabletOrWider,
            child: AnimatedBuilder(
              animation: Listenable.merge(<Listenable>[
                _selectedNavIndexNotifier,
                _venueFilterNotifier,
                _vendorOperationalHomeNotifier,
              ]),
              builder: (BuildContext context, Widget? child) {
                final int selectedNavIndex = _selectedNavIndexNotifier.value;

                if (context.isTabletOrWider) {
                  return Row(
                    // The rail runs the full height of the window; without this
                    // it shrink-wraps its items and floats mid-screen.
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      DashboardSideNav(
                        currentIndex: selectedNavIndex,
                        extended: context.isDesktop,
                        onTap: _onBottomIconPressed,
                      ),
                      Expanded(
                        child: DecoratedBox(
                          decoration: _shellGradient,

                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                maxWidth: AppDimens.dashboardContentMaxWidth,
                              ),
                              child: _buildContent(selectedNavIndex),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                }

                // Phone: unchanged.
                return Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    DecoratedBox(
                      decoration: _shellGradient,
                      child: Padding(
                        padding: const EdgeInsets.only(
                          bottom: AppDimens.paddingX10,
                        ),
                        child: _buildContent(selectedNavIndex),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: CustomBottomNavigationBar(
                        currentIndex: selectedNavIndex,
                        onTap: _onBottomIconPressed,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// Both home pages have their own background; everything else the app's.
  Color get _pageColor => _selectedNavIndexNotifier.value == 0
      ? HomeHeaderColors.page
      : _isPhoneBookings
      ? BookingsColors.surface
      : LightColor.background;

  /// White at the top on phones, like the header it runs into.
  bool get _isPhoneBookings =>
      _selectedNavIndexNotifier.value == 1 && !context.isTabletOrWider;

  /// The home page is one flat colour, so its header, which floats over the
  /// list, leaves no edge against it.
  BoxDecoration get _shellGradient => BoxDecoration(
    gradient: LinearGradient(
      colors: <Color>[
        _pageColor,
        if (_pageColor == HomeHeaderColors.page)
          _pageColor
        else if (_isPhoneBookings)
          BookingsColors.page
        else
          LightColor.cardColor,
      ],
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
    ),
  );

  Widget _buildContent(int selectedNavIndex) {
    final bool? isVendorHome = _isVendorHome;
    // The header floats over the feed and only slides — a paint-time
    // transform. Collapsing it inside a Column instead would resize the feed's
    // viewport every frame, relaying out the list mid-scroll.
    return Stack(
      children: <Widget>[
        Positioned.fill(
          child: IndexedStack(
            index: selectedNavIndex,
            sizing: StackFit.expand,
            children: <Widget>[
              _stackChild(
                index: 0,
                selectedIndex: selectedNavIndex,
                childBuilder: () => _HomeSwitchTransition(
                  homeKey: switch (isVendorHome) {
                    null => 'loading',
                    true => 'operations',
                    false => 'futsal',
                  },
                  child: switch (isVendorHome) {
                    null => const Center(child: CircularProgressIndicator()),
                    true => VendorOperationsHome(
                      operationalHomeEnabled:
                          _vendorOperationalHomeNotifier.value,
                      onHomeModeChanged: _setVendorOperationalHome,
                      hasUnreadNotifications: _hasUnreadNotifications,
                      onNotifications: _openNotifications,
                      userName: _greetingName(),
                    ),
                    false => NotificationListener<ScrollNotification>(
                      onNotification: _onHomeScroll,
                      child: ValueListenableBuilder<double>(
                        valueListenable: _homeHeaderHeight,
                        builder: (BuildContext context, double height, _) =>
                            HomeHeaderTheme(
                              child: FutsalHomePage(
                                filter: _venueFilterNotifier.value,
                                topInset: height,
                              ),
                            ),
                      ),
                    ),
                  },
                ),
              ),
              _stackChild(
                index: 1,
                selectedIndex: selectedNavIndex,
                childBuilder: () => const BookingsPage(),
              ),
              _stackChild(
                index: 2,
                selectedIndex: selectedNavIndex,
                childBuilder: () => MessagesPage(),
              ),
              _stackChild(
                index: 3,
                selectedIndex: selectedNavIndex,
                childBuilder: () => const WishlistPage(),
              ),
              _stackChild(
                index: 4,
                selectedIndex: selectedNavIndex,
                childBuilder: () => ProfilePage(),
              ),
            ],
          ),
        ),
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: selectedNavIndex == 0 && isVendorHome == false
                ? SlideTransition(
                    key: const ValueKey<String>('home-header'),
                    position: _headerOffset,
                    child: RepaintBoundary(
                      child: _SizeReporter(
                        onHeightChanged: (double height) =>
                            _homeHeaderHeight.value = height,
                        // Opaque, since the cards now scroll underneath it.
                        child: ColoredBox(
                          color: HomeHeaderColors.page,
                          child: _homeHeader(),
                        ),
                      ),
                    ),
                  )
                : const SizedBox.shrink(
                    key: ValueKey<String>('no-home-header'),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _stackChild({
    required int index,
    required int selectedIndex,
    required Widget Function() childBuilder,
  }) {
    final bool active = index == selectedIndex;
    final bool visited = _visitedTabIndexes.contains(index);

    return TickerMode(
      enabled: active,
      child: visited ? childBuilder() : const SizedBox.shrink(),
    );
  }

  Widget _homeHeader() {
    final double horizontal = context.responsive<double>(
      mobile: AppDimens.paddingX20,
      tablet: AppDimens.paddingX32,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _appBar(),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: horizontal),
          child: ExpandableFocusSearchBar(
            onSubmitted: _onSearchSubmitted,
            onFilterTap: _openVenueFilter,
            filterCount: _venueFilterNotifier.value.activeCount,
          ),
        ),
        const SizedBox(height: AppDimens.sizeX16),
        HomeHeaderTheme(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Both rows run the full width and carry the page margin themselves.
              SportsRow(
                selectedId: _venueFilterNotifier.value.venueTypeId,
                onChanged: _onSportChanged,
                horizontalPadding: horizontal,
              ),
              CategoryFilterWidget(
                selectedFilterIds: _venueFilterNotifier.value.categoryFilterIds,
                onSelectionChanged: _onCategoryFilterChanged,
                horizontalPadding: horizontal,
              ),
              // Part of the opaque header, so the spacing holds while cards scroll
              // underneath.
              const SizedBox(height: AppDimens.sizeX16),
            ],
          ),
        ),
      ],
    );
  }
}

class HomeGreeting extends StatelessWidget {
  const HomeGreeting({super.key, required this.text, required this.trailing});

  final String text;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: FutsalTheme.getTextTheme(context).bodyTextLarge?.copyWith(
              fontSize: AppDimens.fontBodyTextLarge,
              fontWeight: FontWeight.w600,
              color: LightColor.primaryTextColor,
            ),
          ),
        ),
        const SizedBox(width: AppDimens.paddingX8),
        trailing,
      ],
    );
  }
}

class _HomeSwitchTransition extends StatelessWidget {
  const _HomeSwitchTransition({required this.homeKey, required this.child});

  final String homeKey;
  final Widget child;

  static const Duration duration = Duration(milliseconds: 280);

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: duration,
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      layoutBuilder: (Widget? current, List<Widget> previous) => Stack(
        fit: StackFit.expand,
        children: <Widget>[...previous, ?current],
      ),
      transitionBuilder: (Widget child, Animation<double> animation) =>
          FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.015),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          ),
      child: KeyedSubtree(key: ValueKey<String>(homeKey), child: child),
    );
  }
}

class _SizeReporter extends SingleChildRenderObjectWidget {
  const _SizeReporter({required this.onHeightChanged, super.child});

  final ValueChanged<double> onHeightChanged;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSizeReporter(onHeightChanged);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderSizeReporter renderObject,
  ) {
    renderObject.onHeightChanged = onHeightChanged;
  }
}

class _RenderSizeReporter extends RenderProxyBox {
  _RenderSizeReporter(this.onHeightChanged);

  ValueChanged<double> onHeightChanged;
  double? _lastHeight;

  @override
  void performLayout() {
    super.performLayout();
    final double height = size.height;
    if (height == _lastHeight) return;
    _lastHeight = height;
    // Listeners rebuild widgets, which is not allowed during layout.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (attached) onHeightChanged(height);
    });
  }
}
