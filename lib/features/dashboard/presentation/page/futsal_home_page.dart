import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:hamro_futsal/core/helper/device_location_helper.dart';
import 'package:hamro_futsal/core/routers/app_router_params.dart';
import 'package:hamro_futsal/core/theme/app_colors.dart';
import 'package:hamro_futsal/core/theme/futsal_text.dart';
import 'package:hamro_futsal/core/theme/futsal_theme.dart';
import 'package:hamro_futsal/core/utils/app_utils.dart';
import 'package:hamro_futsal/core/utils/custom_image_view.dart';
import 'package:hamro_futsal/core/utils/dimens.dart';
import 'package:hamro_futsal/core/utils/responsive.dart';
import 'package:hamro_futsal/core/utils/image_constants.dart';
import 'package:hamro_futsal/core/widgets/loading_widget.dart';
import 'package:hamro_futsal/features/dashboard/presentation/page/dashboard_screen.dart';
import 'package:hamro_futsal/features/dashboard/presentation/widgets/dashboard_layout.dart';
import 'package:hamro_futsal/features/dashboard/presentation/widgets/home_header_style.dart';
import 'package:hamro_futsal/features/dashboard/presentation/widgets/loading/home_body_loading.dart';
import 'package:hamro_futsal/features/dashboard/presentation/widgets/venue_status_widget.dart';
import 'package:hamro_futsal/features/public/data/model/public_venue_model.dart';
import 'package:hamro_futsal/features/public/data/repositories/public_repository_impl.dart';
import 'package:hamro_futsal/features/public/domain/usecase/get_public_venues_use_case.dart';
import 'package:hamro_futsal/features/public/presentation/bloc/category_filter/category_filter_bloc.dart';
import 'package:hamro_futsal/features/public/presentation/bloc/public_venue/public_venue_bloc.dart';
import 'package:hamro_futsal/features/profile/presentation/profile_bloc/profile_bloc.dart';
import 'package:hamro_futsal/features/public/presentation/bloc/venue_types/venue_types_cubit.dart';
import 'package:hamro_futsal/features/public/presentation/models/venue_filter.dart';
import 'package:hamro_futsal/core/helper/wishlist_store.dart';
import 'package:hamro_futsal/features/wishlist/domain/usecase/toggle_wishlist_use_case.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';

class FutsalHomePage extends StatelessWidget {
  const FutsalHomePage({
    super.key,
    this.filter = VenueFilter.empty,
    this.topInset = 0,
  });

  final VenueFilter filter;

  final double topInset;

  @override
  Widget build(BuildContext context) {
    return CourtsListScreen(filter: filter, topInset: topInset);
  }
}

class CourtsListScreen extends StatefulWidget {
  const CourtsListScreen({
    super.key,
    this.filter = VenueFilter.empty,
    this.topInset = 0,
  });

  final VenueFilter filter;
  final double topInset;

  @override
  State<CourtsListScreen> createState() => _CourtsListScreenState();
}

class _CourtsListScreenState extends State<CourtsListScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  late Animation<double> _fadeIn;
  late final PublicVenueBloc _publicVenueBloc;
  final ScrollController _scrollController = ScrollController();
  List<PublicListingVenueModel>? _lastFilterSource;
  VenueFilter? _lastFilter;
  List<PublicListingVenueModel>? _lastFilteredVenues;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fadeIn = CurvedAnimation(parent: _animController, curve: Curves.easeOut);
    _animController.forward();
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);

    _publicVenueBloc = PublicVenueBloc(
      GetPublicVenuesUseCase(PublicRepositoryImpl()),
    );
    _scrollController.addListener(_onScroll);

    DashboardScreen.selectedNavIndex.addListener(_retryFailedFetchOnTabVisible);

    DeviceLocationHelper.instance.position.addListener(_onPositionChanged);
    _fetchFirstPage();
  }

  static const Duration _originWait = Duration(milliseconds: 1200);

  Future<void> _fetchFirstPage() async {
    // `GET /venues` carries the position as latitude/longitude, and the server
    // computes `distance_km` from it.
    await DeviceLocationHelper.instance.ensurePosition().timeout(
      _originWait,
      onTimeout: () {},
    );
    if (!mounted) return;
    _firstPageRequested = true;
    _publicVenueBloc.add(FetchPublicVenuesEvent(filter: widget.filter));
  }

  bool _firstPageRequested = false;

  void _retryFailedFetchOnTabVisible() {
    if (!mounted || DashboardScreen.selectedNavIndex.value != 0) return;
    if (_publicVenueBloc.state.status == PublicVenueStatus.failure) {
      _reloadHomeData();
    } else if (context.read<CategoryFilterBloc>().state.status ==
        CategoryFilterStatus.failure) {
      // The list can succeed while the strip did not — retry it on its own.
      context.read<CategoryFilterBloc>().add(const FetchCategoryFilterEvent());
    }
  }

  @override
  void didUpdateWidget(covariant CourtsListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.filter != widget.filter) {
      // New results start from the top, not from where the old ones were left.
      if (_scrollController.hasClients &&
          !widget.filter.isSameSearchAs(oldWidget.filter)) {
        _scrollController.jumpTo(0);
      }
      _publicVenueBloc.add(FetchPublicVenuesEvent(filter: widget.filter));
    }
  }

  @override
  void dispose() {
    DashboardScreen.selectedNavIndex.removeListener(
      _retryFailedFetchOnTabVisible,
    );
    DeviceLocationHelper.instance.position.removeListener(_onPositionChanged);
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _publicVenueBloc.close();
    _animController.dispose();
    super.dispose();
  }

  static const double _loadMoreThreshold = 300;

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    if (!_publicVenueBloc.state.canLoadMore) return;
    final double maxScroll = _scrollController.position.maxScrollExtent;
    final double currentScroll = _scrollController.position.pixels;
    if (currentScroll >= maxScroll - _loadMoreThreshold) {
      _publicVenueBloc.add(const LoadMorePublicVenuesEvent());
    }
  }

  void _loadMoreIfViewportNotFilled() {
    if (!mounted || !_scrollController.hasClients) return;
    if (!_publicVenueBloc.state.canLoadMore) return;
    if (_scrollController.position.maxScrollExtent <= 0) {
      _publicVenueBloc.add(const LoadMorePublicVenuesEvent());
    }
  }

  void _onPositionChanged() {
    if (!mounted || !_firstPageRequested) return;
    if (DeviceLocationHelper.instance.position.value == null) return;
    if (_publicVenueBloc.state.hasOrigin) return;
    _publicVenueBloc.add(FetchPublicVenuesEvent(filter: widget.filter));
  }

  void _reloadHomeData({Completer<void>? completer}) {
    _publicVenueBloc.add(
      FetchPublicVenuesEvent(filter: widget.filter, completer: completer),
    );
    if (!mounted) return;
    context.read<CategoryFilterBloc>().add(const FetchCategoryFilterEvent());
    context.read<VenueTypesCubit>().load();
  }

  static const Duration _refreshTimeout = Duration(seconds: 20);

  Future<void> _refresh() async {
    context.read<ProfileBloc>().add(const FetchProfileEvent());
    // Awaits the fetch itself, not a state change: when the refreshed list
    // matches what is already shown, Bloc drops the identical state and a
    // stream wait would keep the indicator spinning indefinitely.
    final Completer<void> done = Completer<void>();
    _reloadHomeData(completer: done);
    await done.future.timeout(_refreshTimeout, onTimeout: () {});
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<PublicVenueBloc>.value(
      value: _publicVenueBloc,
      child: FadeTransition(
        opacity: _fadeIn,
        child: BlocBuilder<PublicVenueBloc, PublicVenueState>(
          builder: (BuildContext context, PublicVenueState state) {
            // Only the very first load shows the skeleton. A refetch (pull to
            // refresh, or the re-query once the GPS fix lands) keeps the cards
            // on screen instead of swapping the whole list for the shimmer.
            final bool showSkeleton =
                state.venues.isEmpty &&
                (state.status == PublicVenueStatus.loading ||
                    state.status == PublicVenueStatus.idle);

            final double horizontal = context.responsive<double>(
              mobile: AppDimens.paddingX20,
              tablet: AppDimens.paddingX32,
            );
            // Derived from the window, not from SliverConstraints: the sliver
            // ones change on every scroll frame, which would rebuild the whole
            // list each frame (see _buildContentSlivers).
            final double availableWidth =
                MediaQuery.sizeOf(context).width - (horizontal * 2);

            return showSkeleton
                ? HomeBodyLoading(topPadding: widget.topInset, phoneGrid: true)
                : Padding(
                    padding: EdgeInsets.symmetric(horizontal: horizontal),
                    child: RefreshIndicator(
                      onRefresh: _refresh,
                      color: LightColor.secondaryColor,
                      // Below the floating header, not hidden behind it.
                      edgeOffset: widget.topInset,
                      child: CustomScrollView(
                        controller: _scrollController,
                        // Keep the next cards laid out and their resized images
                        // decoded before they enter the viewport. This trades a
                        // small, bounded amount of memory for steadier flings.
                        scrollCacheExtent: const ScrollCacheExtent.pixels(700),
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        slivers: <Widget>[
                          SliverToBoxAdapter(
                            child: SizedBox(height: widget.topInset),
                          ),
                          ..._buildContentSlivers(state, availableWidth),
                        ],
                      ),
                    ),
                  );
          },
        ),
      ),
    );
  }

  List<Widget> _buildContentSlivers(
    PublicVenueState state,
    double availableWidth,
  ) {
    final List<PublicListingVenueModel> venues = state.venues;

    if (state.status == PublicVenueStatus.failure && venues.isEmpty) {
      return <Widget>[
        SliverFillRemaining(
          hasScrollBody: false,
          child: Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.only(top: AppDimens.sizeX80),
              child: _VenueMessageView(
                icon: Icons.wifi_off_rounded,
                title: StringConstants.unableToLoadVenues,
                message:
                    state.errorMessage ??
                    StringConstants.checkConnectionAndTryAgain,
                actionLabel: StringConstants.retry,
                onAction: _reloadHomeData,
              ),
            ),
          ),
        ),
      ];
    }

    if (venues.isEmpty) {
      final bool isFiltered =
          widget.filter.activeCount > 0 ||
          (widget.filter.search ?? '').isNotEmpty;
      return <Widget>[
        SliverFillRemaining(
          hasScrollBody: false,
          child: Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.only(top: AppDimens.sizeX80),
              child: _VenueMessageView(
                icon: isFiltered
                    ? Icons.filter_alt_off_rounded
                    : Icons.stadium_outlined,
                title: isFiltered
                    ? StringConstants.noMatchingVenues
                    : StringConstants.noVenuesFound,
                message: isFiltered
                    ? StringConstants.tryAdjustingOrClearingYourFilters
                    : StringConstants.thereAreNoFutsalVenuesToShowRightNow,
              ),
            ),
          ),
        ),
      ];
    }

    final List<PublicListingVenueModel> filtered = _filteredVenues(venues);

    // A page that does not fill the screen leaves nothing to scroll, so top up
    // once the layout is known. `canLoadMore` makes this a no-op afterwards.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _loadMoreIfViewportNotFilled(),
    );

    if (filtered.isEmpty) {
      return <Widget>[
        SliverFillRemaining(
          hasScrollBody: false,
          child: Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.only(top: AppDimens.sizeX80),
              child: _VenueMessageView(
                icon: Icons.filter_alt_off_rounded,
                title: StringConstants.noMatchingVenues,
                message: StringConstants.tryAdjustingOrClearingYourFilters,
              ),
            ),
          ),
        ),
      ];
    }

    // Two compact cards per row on phones, full cards in a grid from tablet up.
    //
    // Rows deliberately have no per-item entry animation: a staggered
    // Transform+Opacity per row repainted every frame (with a saveLayer per
    // card) is what made scrolling stutter. The page-level fade stays.

    // The column count comes from [availableWidth] rather than a
    // SliverLayoutBuilder. SliverConstraints carry the scroll offset, so a
    // sliver-level builder re-runs every frame of a scroll and hands the sliver
    // a fresh child delegate each time — which rebuilds every visible card on
    // every frame. Deriving it from the window keeps the delegate stable, so
    // scrolling only paints.
    final int columns = venueGridColumns(context, availableWidth);

    return <Widget>[
      SliverPadding(
        padding: const EdgeInsets.only(bottom: AppDimens.sizeX20),
        sliver: columns == 1
            ? SliverGrid.builder(
                itemCount: filtered.length,
                gridDelegate: phoneVenueGridDelegate(context, availableWidth),
                itemBuilder: (BuildContext context, int index) {
                  final PublicListingVenueModel venue = filtered[index];
                  return VenueGridCard(
                    key: ValueKey<Object>(venue.id ?? index),
                    venue: venue,
                  );
                },
              )
            : SliverGrid.builder(
                itemCount: filtered.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  crossAxisSpacing: AppDimens.sizeX20,
                  mainAxisSpacing: AppDimens.sizeX20,
                  mainAxisExtent: AppDimens.courtCardGridExtent,
                ),
                itemBuilder: (BuildContext context, int index) {
                  final PublicListingVenueModel venue = filtered[index];
                  return CourtCard(
                    key: ValueKey<Object>(venue.id ?? index),
                    publicListingVenueModel: venue,
                    flexibleCover: true,
                  );
                },
              ),
      ),
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.only(
            top: AppDimens.sizeX4,
            bottom: AppDimens.sizeX120,
          ),
          child: _VenueListFooter(
            state: state,
            onRetry: () =>
                _publicVenueBloc.add(const RetryLoadMorePublicVenuesEvent()),
          ),
        ),
      ),
    ];
  }

  List<PublicListingVenueModel> _filteredVenues(
    List<PublicListingVenueModel> venues,
  ) {
    if (identical(_lastFilterSource, venues) &&
        _lastFilter == widget.filter &&
        _lastFilteredVenues != null) {
      return _lastFilteredVenues!;
    }

    final List<PublicListingVenueModel> filtered = widget.filter.apply(venues);
    _lastFilterSource = venues;
    _lastFilter = widget.filter;
    _lastFilteredVenues = filtered;
    return filtered;
  }
}

class _VenueListFooter extends StatelessWidget {
  const _VenueListFooter({required this.state, required this.onRetry});

  final PublicVenueState state;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);

    if (state.isLoadingMore) {
      return const Center(
        child: CustomLoading(
          color: LightColor.secondaryColor,
          size: 24,
          strokeWidth: 3,
          secondCircleColor: LightColor.secondaryLight,
          thirdCircleColor: LightColor.secondaryLight,
        ),
      );
    }

    if (state.hasLoadMoreError) {
      return Column(
        children: <Widget>[
          Text(
            state.loadMoreErrorMessage ?? StringConstants.unableToLoadVenues,
            textAlign: TextAlign.center,
            style: textTheme.bodyTextSmall?.copyWith(
              color: LightColor.secondaryTextColor,
            ),
          ),
          const SizedBox(height: AppDimens.paddingX4),
          TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(
              Icons.refresh_rounded,
              size: AppDimens.sizeX16,
              color: LightColor.secondaryColor,
            ),
            label: Text(
              StringConstants.retry,
              style: textTheme.bodyTextSmall?.copyWith(
                color: LightColor.secondaryColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      );
    }

    return const SizedBox.shrink();
  }
}

class _VenueMessageView extends StatelessWidget {
  const _VenueMessageView({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppDimens.paddingX24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(
            icon,
            size: AppDimens.sizeX48,
            color: LightColor.secondaryTextColor,
          ),
          const SizedBox(height: AppDimens.sizeX12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: FutsalTheme.getTextTheme(context).bodyTextLarge?.copyWith(
              color: LightColor.primaryTextColor,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppDimens.sizeX6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: FutsalTheme.getTextTheme(context).bodyTextSmall?.copyWith(
              color: LightColor.secondaryTextColor,
              height: 1.5,
            ),
          ),
          if (actionLabel != null && onAction != null) ...<Widget>[
            const SizedBox(height: AppDimens.sizeX16),
            OutlinedButton.icon(
              onPressed: onAction,
              icon: const Icon(Icons.refresh_rounded, size: AppDimens.sizeX18),
              label: Text(actionLabel!),
              style: OutlinedButton.styleFrom(
                foregroundColor: LightColor.secondaryColor,
                side: const BorderSide(color: LightColor.secondaryColor),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.paddingX20,
                  vertical: AppDimens.paddingX10,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

Future<void> _toggleVenueWishlist(
  BuildContext context,
  PublicListingVenueModel venue,
) async {
  final int? venueId = venue.id;
  if (venueId == null) return;
  HapticFeedback.selectionClick();
  final String? error = await ToggleWishlistUseCase(PublicRepositoryImpl())(
    venueId,
  );
  if (error != null && context.mounted) {
    AppUtils().showSnackBar(context, MsgType.error, error);
  }
}

/// Compact venue card for the phone's two-column home feed.
///
/// Only the open status and the wishlist heart sit on the photo; everything
/// else reads top to bottom below it: name, where, price. Fills its grid cell.
class VenueGridCard extends StatefulWidget {
  const VenueGridCard({super.key, required this.venue});

  final PublicListingVenueModel venue;

  @override
  State<VenueGridCard> createState() => _VenueGridCardState();
}

class _VenueGridCardState extends State<VenueGridCard> {
  static const double _radius = AppDimens.radiusX14;

  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final PublicListingVenueModel venue = widget.venue;

    return Semantics(
      button: true,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapCancel: () => setState(() => _isPressed = false),
        onTapUp: (_) {
          setState(() => _isPressed = false);
          HapticFeedback.selectionClick();
          context.pushNamed(AppRouterParams.courtDetails.name, extra: venue);
        },
        child: AnimatedScale(
          scale: _isPressed ? 0.97 : 1,
          duration: const Duration(milliseconds: 160),
          curve: Curves.easeOutCubic,
          child: Container(
            decoration: BoxDecoration(
              color: HomeHeaderColors.surface,
              borderRadius: BorderRadius.circular(_radius),
            ),
            // Drawn over the content: as part of [decoration] the outline would
            // inset the photo and leave a sliver of card around it.
            foregroundDecoration: BoxDecoration(
              borderRadius: BorderRadius.circular(_radius),
              border: Border.all(color: HomeHeaderColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Expanded(child: _cover(venue)),
                Padding(
                  padding: const EdgeInsets.all(AppDimens.sizeX10),
                  child: _details(context, venue),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _cover(PublicListingVenueModel venue) {
    const double inset = AppDimens.sizeX8;
    const double heartSize = AppDimens.sizeX30;

    return ClipRRect(
      // Edge to edge, following the card's own top corners.
      borderRadius: const BorderRadius.vertical(top: Radius.circular(_radius)),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          if ((venue.featureImage ?? '').trim().isEmpty)
            const _NoVenuePhoto()
          else
            LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) =>
                  CustomImageView(
                    url: venue.featureImage,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                    cacheWidth: constraints.maxWidth,
                  ),
            ),
          PositionedDirectional(
            top: inset,
            start: inset,
            // Stops short of the heart.
            end: inset * 2 + heartSize,
            // As tall as the heart, so the two are centred on one line.
            height: heartSize,
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: _OpenStatusPill(isOpen: venue.isOpen ?? false),
            ),
          ),
          PositionedDirectional(
            top: 0,
            end: 0,
            child: _WishlistButton(
              venueId: venue.id,
              size: heartSize,
              radius: heartSize / 2,
              hitPadding: inset,
              onTap: () => _toggleVenueWishlist(context, venue),
            ),
          ),
        ],
      ),
    );
  }

  Widget _details(BuildContext context, PublicListingVenueModel venue) {
    final FutsalTextTheme textTheme = FutsalTheme.getTextTheme(context);
    final String? distance = _DistanceLabel._formatHomeDistanceKm(
      venue.distanceKm,
    );
    final String address = venue.address?.trim() ?? '';
    final TextStyle? muted = textTheme.bodyTextSmall?.copyWith(
      color: HomeHeaderColors.hint,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Flexible(
              child: Text(
                venue.name ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodyTextMedium?.copyWith(
                  color: HomeHeaderColors.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            if (venue.isVerified) ...<Widget>[
              const SizedBox(width: AppDimens.sizeX4),
              const _VerifiedBadge(wide: false),
            ],
          ],
        ),
        const SizedBox(height: AppDimens.sizeX4),
        Row(
          children: <Widget>[
            Icon(
              Icons.location_on_outlined,
              size: AppDimens.sizeX14,
              color: HomeHeaderColors.hint,
            ),
            const SizedBox(width: AppDimens.sizeX2),
            Expanded(
              // Distance first: when the line is cut, it is the address that
              // gives way.
              child: Text(
                <String>[
                  ?distance,
                  if (address.isNotEmpty) address,
                ].join(' · '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: muted,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimens.sizeX8),
        // Shrinks rather than ellipsizes: the price must always be readable.
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text.rich(
            venue.price == null
                ? TextSpan(
                    text: StringConstants.rsPriceUnavailable,
                    style: textTheme.bodyTextLarge?.copyWith(
                      color: HomeHeaderColors.hint,
                    ),
                  )
                : TextSpan(
                    children: <InlineSpan>[
                      TextSpan(
                        text: StringConstants.rsDotAmount(
                          venue.price!.toStringAsFixed(0),
                        ),
                        style: textTheme.bodyTextLarge?.copyWith(
                          color: LightColor.brandTextColor,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      TextSpan(
                        text: ' ${StringConstants.perHourSuffix}',
                        style: muted,
                      ),
                    ],
                  ),
            maxLines: 1,
          ),
        ),
      ],
    );
  }
}

/// Stands in for the cover of a venue that has not uploaded a photo.
class _NoVenuePhoto extends StatelessWidget {
  const _NoVenuePhoto();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: LightColor.skeletonBaseColor,
      child: Icon(
        Icons.stadium_outlined,
        size: AppDimens.sizeX36,
        color: LightColor.secondaryTextColor.withValues(alpha: 0.45),
      ),
    );
  }
}

/// Open/closed label on a venue photo. The dot carries the colour and the text
/// stays neutral, so it reads over any photo without shouting.
class _OpenStatusPill extends StatelessWidget {
  const _OpenStatusPill({required this.isOpen});

  final bool isOpen;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimens.paddingX6,
        vertical: AppDimens.paddingX4,
      ),
      decoration: BoxDecoration(
        color: LightColor.elevatedCardColor.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(AppDimens.sizeX30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(
              color: isOpen ? LightColor.successColor : LightColor.redColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: AppDimens.sizeX4),
          Flexible(
            child: Text(
              isOpen ? StringConstants.openNow : StringConstants.closedNow,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: FutsalTheme.getTextTheme(context).bodySubTitle?.copyWith(
                fontSize: 9,
                color: LightColor.primaryTextColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CourtCard extends StatefulWidget {
  final PublicListingVenueModel publicListingVenueModel;

  final bool flexibleCover;

  const CourtCard({
    super.key,
    required this.publicListingVenueModel,
    this.flexibleCover = false,
  });

  @override
  State<CourtCard> createState() => _CourtCardState();
}

class _CourtCardState extends State<CourtCard> {
  bool _isPressed = false;
  bool _isHovered = false;

  bool get _wide => context.isTabletOrWider;

  Future<void> _toggleWishlist() =>
      _toggleVenueWishlist(context, widget.publicListingVenueModel);

  Widget _cover() {
    // Only the decode *width* is hinted: passing both width and height makes the
    // codec resize to exactly those dimensions, which squashes photos whose
    // aspect ratio differs from the cover box. Height follows from the aspect
    // ratio, and BoxFit.cover crops the overflow.
    final Widget image = LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        return Stack(
          fit: StackFit.expand,
          children: <Widget>[
            CustomImageView(
              url: widget.publicListingVenueModel.featureImage,
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              cacheWidth: constraints.maxWidth.isFinite
                  ? constraints.maxWidth
                  : null,
            ),
            Positioned(
              top: 12,
              right: 12,
              child: _WishlistButton(
                venueId: widget.publicListingVenueModel.id,
                onTap: _toggleWishlist,
              ),
            ),
          ],
        );
      },
    );

    // Grid cells have a fixed height, so the cover flexes; list items keep the
    // original pinned height. One clip either way.
    final Widget clipped = ClipRRect(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(_wide ? AppDimens.radiusX24 : AppDimens.radiusX18),
      ),
      child: widget.flexibleCover
          ? image
          : SizedBox(height: AppDimens.sizeX200, child: image),
    );

    return widget.flexibleCover ? Expanded(child: clipped) : clipped;
  }

  @override
  Widget build(BuildContext context) {
    final bool wide = _wide;
    // Resolved once: getTextTheme() rebuilds ten TextStyles per call, and the
    // card reads five of them.
    final FutsalTextTheme textTheme = FutsalTheme.getTextTheme(context);
    // Hover only means something with a pointer, i.e. desktop; it also drives
    // the click cursor, which the phone card has no use for.
    final bool lifted = wide && _isHovered;

    final Widget card = AnimatedScale(
      scale: _isPressed
          ? 0.985
          : lifted
          ? 1.01
          : 1,
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOutCubic,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          color: LightColor.whiteColor,
          borderRadius: BorderRadius.circular(
            wide ? AppDimens.radiusX24 : AppDimens.radiusX18,
          ),
          boxShadow: [
            BoxShadow(
              color: LightColor.shadowOf(lifted ? 0.12 : 0.03),
              blurRadius: lifted ? AppDimens.sizeX24 : AppDimens.sizeX8,
              spreadRadius: 0.5,
              offset: Offset(0, lifted ? 6 : 1),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _cover(),

            Padding(
              padding: EdgeInsets.all(
                wide ? AppDimens.sizeX18 : AppDimens.sizeX14,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // The badge sits beside the name, not in the title Text:
                  // Flexible + ellipsis on the name means a long one truncates
                  // and the badge stays visible, instead of the row overflowing.
                  Row(
                    children: <Widget>[
                      Flexible(
                        child: Text(
                          widget.publicListingVenueModel.name ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodyTextLarge?.copyWith(
                            color: LightColor.primaryTextColor,
                            fontWeight: FontWeight.w700,
                            fontSize: wide
                                ? AppDimens.fontHeadingSubTitle
                                : null,
                          ),
                        ),
                      ),
                      if (widget
                          .publicListingVenueModel
                          .isVerified) ...<Widget>[
                        const SizedBox(width: AppDimens.sizeX4),
                        _VerifiedBadge(wide: wide),
                      ],
                    ],
                  ),
                  SizedBox(height: wide ? AppDimens.sizeX8 : AppDimens.sizeX6),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            CustomImageView(
                              imagePath: ImageConstants.locationIcon,
                              height: AppDimens.sizeX14,
                              width: AppDimens.sizeX14,
                              fit: BoxFit.contain,
                              color: LightColor.secondaryTextColor,
                            ),
                            const SizedBox(width: AppDimens.sizeX6),
                            Flexible(
                              child: Text(
                                widget.publicListingVenueModel.address ?? '',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.bodyTextSmall?.copyWith(
                                  color: LightColor.secondaryTextColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppDimens.sizeX12),
                      _DistanceLabel(venue: widget.publicListingVenueModel),
                    ],
                  ),
                  const SizedBox(height: AppDimens.sizeX12),
                  // Price left, status right. The column count is derived from
                  // a minimum card width (see venueGridColumns), so the cell is
                  // always wide enough for both on one line.
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // One rich text rather than a Row of two: the "/ hour"
                      // suffix sits at the end, so it is what ellipsizes first
                      // if the cell is ever tighter than expected -- the price
                      // digits stay visible.
                      Flexible(
                        child: Text.rich(
                          TextSpan(
                            children: <InlineSpan>[
                              TextSpan(
                                text:
                                    widget.publicListingVenueModel.price == null
                                    ? StringConstants.rsPriceUnavailable
                                    : StringConstants.rsDotAmount(
                                        widget.publicListingVenueModel.price!
                                            .toStringAsFixed(0),
                                      ),
                                style: textTheme.headingSubTitle?.copyWith(
                                  color: LightColor.secondaryColor,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              TextSpan(
                                text: ' ${StringConstants.perHourSuffix}',
                                style: textTheme.bodyTextMedium?.copyWith(
                                  color: LightColor.secondaryTextColor,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: AppDimens.sizeX8),
                      VenueStatusWidget(
                        isOpen: widget.publicListingVenueModel.isOpen ?? false,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    final Widget tappable = GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapCancel: () => setState(() => _isPressed = false),
      onTapUp: (_) {
        setState(() => _isPressed = false);
        HapticFeedback.selectionClick();
        context.pushNamed(
          AppRouterParams.courtDetails.name,
          extra: widget.publicListingVenueModel,
        );
      },
      child: card,
    );

    if (!wide) return tappable;

    // Pointer affordances for tablet/desktop: a click cursor and a hover lift.
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: tappable,
    );
  }
}

class _VerifiedBadge extends StatelessWidget {
  const _VerifiedBadge({required this.wide});

  final bool wide;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: StringConstants.verifiedVenue,
      child: Icon(
        Icons.verified_rounded,
        size: wide ? AppDimens.sizeX18 : AppDimens.sizeX16,
        color: LightColor.brandTextColor,
        semanticLabel: StringConstants.verifiedVenue,
      ),
    );
  }
}

class _WishlistButton extends StatelessWidget {
  const _WishlistButton({
    required this.venueId,
    required this.onTap,
    this.size = AppDimens.sizeX36,
    this.radius = AppDimens.radiusX12,
    this.hitPadding = 0,
  });

  final int? venueId;
  final VoidCallback onTap;
  final double size;
  final double radius;

  /// Invisible tappable margin, for when the chip itself is small.
  final double hitPadding;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Set<int>>(
      valueListenable: WishlistStore.instance.ids,
      builder: (BuildContext context, Set<int> ids, _) {
        final bool saved = venueId != null && ids.contains(venueId);
        return GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          // A solid translucent chip rather than a BackdropFilter: the blur
          // forced a saveLayer for every card on screen, which is expensive on
          // every scroll frame for no visible gain here.
          child: Container(
            height: size,
            width: size,
            margin: EdgeInsets.all(hitPadding),
            decoration: BoxDecoration(
              // The chip follows the card surface rather than being pinned to
              // white: a white chip forced the heart to stay dark, and the
              // unsaved grey then vanished against it in dark mode.
              color: LightColor.elevatedCardColor.withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(radius),
              border: Border.all(
                color: LightColor.elevatedCardColor.withValues(alpha: 0.6),
              ),
            ),
            child: Icon(
              saved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: saved
                  ? LightColor.successColor
                  : LightColor.secondaryTextColor,
              size: size * 0.61,
            ),
          ),
        );
      },
    );
  }
}

class _DistanceLabel extends StatelessWidget {
  const _DistanceLabel({required this.venue});

  final PublicListingVenueModel venue;

  @override
  Widget build(BuildContext context) {
    final String? text = _formatHomeDistanceKm(venue.distanceKm);
    if (text == null) return const SizedBox.shrink();

    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: FutsalTheme.getTextTheme(context).bodyTextSmall?.copyWith(
        color: LightColor.secondaryTextColor.withValues(alpha: 0.8),
      ),
    );
  }

  static String? _formatHomeDistanceKm(double? distanceKm) {
    if (distanceKm == null || !distanceKm.isFinite || distanceKm < 0) {
      return null;
    }

    final String value = distanceKm
        .toStringAsFixed(2)
        .replaceFirst(RegExp(r'\.?0+$'), '');
    return StringConstants.distanceKm(value);
  }
}
