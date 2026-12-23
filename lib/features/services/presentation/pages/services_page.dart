import 'dart:math' as math;

import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/material.dart';
import 'package:hamro_futsal/core/helper/exception_helper.dart';
import 'package:hamro_futsal/core/theme/app_colors.dart';
import 'package:hamro_futsal/core/theme/futsal_theme.dart';
import 'package:hamro_futsal/core/utils/app_utils.dart';
import 'package:hamro_futsal/core/utils/dimens.dart';
import 'package:hamro_futsal/core/utils/responsive.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';
import 'package:hamro_futsal/core/widgets/app_message_view.dart';
import 'package:hamro_futsal/core/widgets/custom_app_bar.dart';
import 'package:hamro_futsal/core/widgets/custom_button.dart';
import 'package:hamro_futsal/core/widgets/loading_widget.dart';
import 'package:hamro_futsal/core/utils/currency.dart';
import 'package:hamro_futsal/features/services/presentation/widgets/service_shared_widgets.dart';
import 'package:hamro_futsal/features/services/data/model/subscription_models.dart';
import 'package:hamro_futsal/features/services/data/repositories/services_repository.dart';
import 'package:hamro_futsal/features/services/presentation/pages/service_payment_history_page.dart';
import 'package:hamro_futsal/features/services/presentation/pages/service_payment_page.dart';
import 'package:hamro_futsal/features/services/presentation/widgets/services_widgets.dart';

/// Services: each venue's plan and days left (`GET /vendor/subscription`),
/// then upgrading — pick a plan (`GET /packages`), the venues it is for, and
/// checkout prices it before the pay page. Payment history has its own page.
class ServicesPage extends StatefulWidget {
  const ServicesPage({super.key, this.repository});

  /// Supplied by tests; the live API otherwise.
  final ServicesRepository? repository;

  @override
  State<ServicesPage> createState() => _ServicesPageState();
}

class _ServicesPageState extends State<ServicesPage> {
  late final ServicesRepository _repository =
      widget.repository ?? const ServicesRepositoryImpl();
  final GlobalKey _plansKey = GlobalKey();

  SubscriptionOverview? _overview;
  List<ServicePackage> _plans = const <ServicePackage>[];
  bool _loading = true;
  String? _error;

  /// Nothing is chosen until the vendor picks a plan; the venue step and the
  /// checkout button only appear after that.
  int? _planId;
  bool _payAll = false;
  Set<int> _picked = <int>{};
  bool _checkingOut = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  /// Overview and plans together; the page needs both to be useful.
  Future<void> _load({bool quiet = false}) async {
    if (!quiet) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    final List<Either<AppException, Object>> results =
        await Future.wait<Either<AppException, Object>>(
          <Future<Either<AppException, Object>>>[
            _repository.getOverview(),
            _repository.getPackages(),
          ],
        );
    if (!mounted) return;
    final Either<AppException, Object> overview = results[0];
    final Either<AppException, Object> plans = results[1];
    final AppException? failure =
        overview.fold((AppException e) => e, (_) => null) ??
        plans.fold((AppException e) => e, (_) => null);
    if (failure != null) {
      setState(() {
        _loading = false;
        // Keep showing what loaded before; a pull-to-refresh failure only
        // needs a message.
        if (_overview == null) _error = failure.errorMessage;
      });
      if (_overview != null) {
        AppUtils().showSnackBar(context, MsgType.error, failure.errorMessage);
      }
      return;
    }
    final SubscriptionOverview data =
        overview.getOrElse(() => throw StateError('')) as SubscriptionOverview;
    final List<ServicePackage> packages =
        plans.getOrElse(() => throw StateError('')) as List<ServicePackage>;
    setState(() {
      _overview = data;
      _plans = packages;
      _loading = false;
      _error = null;
      if (_planId != null && !packages.any((p) => p.id == _planId)) {
        _planId = null;
      }
      _picked = _defaultPicked(data.venues);
    });
  }

  /// Venues not on a paid plan — trial, run out, never covered — are the ones
  /// to pay, unless a payment for them is already under review.
  Set<int> _defaultPicked(List<VenueCoverage> venues) => <int>{
    for (final VenueCoverage v in venues)
      if (!v.hasPendingPayment && v.status != CoverageStatus.active) v.id,
  };

  List<VenueCoverage> get _venues =>
      _overview?.venues ?? const <VenueCoverage>[];

  List<VenueCoverage> get _payable =>
      _venues.where((VenueCoverage v) => !v.hasPendingPayment).toList();

  ServicePackage? get _plan {
    for (final ServicePackage p in _plans) {
      if (p.id == _planId) return p;
    }
    return null;
  }

  List<VenueCoverage> get _payingFor => _payAll
      ? _payable
      : _payable.where((VenueCoverage v) => _picked.contains(v.id)).toList();

  /// "All at once" with a venue under review would be refused by the server.
  bool get _allBlockedByPending =>
      _payAll && _venues.any((VenueCoverage v) => v.hasPendingPayment);

  void _toggleVenue(int id) {
    setState(() {
      if (!_picked.remove(id)) _picked.add(id);
    });
  }

  Future<void> _continueToPay() async {
    final ServicePackage? plan = _plan;
    final List<VenueCoverage> venues = _payingFor;
    if (plan == null || venues.isEmpty || _checkingOut) return;
    final SubscriptionOrder order = SubscriptionOrder(
      packageId: plan.id,
      scope: _payAll ? CheckoutScope.all : CheckoutScope.selected,
      venueIds: <int>[for (final VenueCoverage v in venues) v.id],
    );
    setState(() => _checkingOut = true);
    final Either<AppException, SubscriptionCheckout> result = await _repository
        .checkout(order);
    if (!mounted) return;
    setState(() => _checkingOut = false);
    final SubscriptionCheckout? checkout = result.fold((AppException e) {
      AppUtils().showSnackBar(context, MsgType.error, e.errorMessage);
      return null;
    }, (SubscriptionCheckout c) => c);
    if (checkout == null) return;

    final SubscriptionPayment? paid = await Navigator.of(context).push(
      MaterialPageRoute<SubscriptionPayment>(
        builder: (_) => ServicePaymentPage(
          checkout: checkout,
          order: order,
          repository: _repository,
        ),
      ),
    );
    if (!mounted || paid == null) return;
    setState(() {
      _planId = null;
      _payAll = false;
    });
    AppUtils().showSnackBar(
      context,
      MsgType.success,
      StringConstants.servicePaymentSubmitted,
    );
    // The venues now show their payment under review.
    await _load(quiet: true);
  }

  Future<void> _openHistory() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ServicePaymentHistoryPage(repository: _repository),
      ),
    );
    if (mounted) await _load(quiet: true);
  }

  /// Brings "Upgrade your service plan" into view from the hero's button.
  void _scrollToPlans() {
    final BuildContext? target = _plansKey.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
      alignment: 0.02,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: LightColor.background,
      appBar: CustomAppBar(title: StringConstants.services),
      body: SafeArea(top: false, child: _body(context)),
    );
  }

  Widget _body(BuildContext context) {
    if (_loading && _overview == null) {
      return Center(
        child: CustomLoading(
          color: LightColor.secondaryColor,
          size: 30,
          strokeWidth: 3.5,
          secondCircleColor: LightColor.secondaryLight,
          thirdCircleColor: LightColor.secondaryLight,
        ),
      );
    }
    final SubscriptionOverview? overview = _overview;
    if (overview == null) {
      return AppMessageView(
        icon: Icons.cloud_off_rounded,
        title: StringConstants.couldNotLoadServices,
        message: _error ?? StringConstants.somethingWentWrong,
        actionLabel: StringConstants.retry,
        onAction: _load,
      );
    }

    final bool desktop = context.isDesktop;
    final bool wide = context.isTabletOrWider;
    final ServicePackage? plan = _plan;

    final Widget manage = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        ServiceSectionHeading(StringConstants.manage),
        const SizedBox(height: AppDimens.paddingX10),
        ServiceCard(
          child: ServiceNavTile(
            key: const Key('service-history-tile'),
            icon: Icons.history_rounded,
            iconColor: LightColor.blueColor,
            title: StringConstants.paymentHistory,
            subtitle: overview.pendingPaymentsCount > 0
                ? StringConstants.awaitingVerificationCount(
                    overview.pendingPaymentsCount,
                  )
                : StringConstants.paymentsCount(overview.paymentsCount),
            onTap: _openHistory,
          ),
        ),
        const SizedBox(height: AppDimens.paddingX24),
        ServiceSectionHeading(StringConstants.venueCoverage),
        const SizedBox(height: AppDimens.paddingX10),
        ServiceCoverageList(venues: overview.venues),
      ],
    );

    final Widget upgrade = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        KeyedSubtree(
          key: _plansKey,
          child: ServiceSectionHeading(
            StringConstants.upgradeYourServicePlan,
            subtitle: StringConstants.upgradeYourServicePlanSubtitle,
          ),
        ),
        const SizedBox(height: AppDimens.paddingX10),
        ServicePlanPicker(
          plans: _plans,
          selectedId: _planId,
          horizontal: wide,
          onChanged: (ServicePackage p) => setState(() => _planId = p.id),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          alignment: Alignment.topCenter,
          child: plan == null || overview.venues.isEmpty
              ? const SizedBox(width: double.infinity)
              : _venueStep(plan),
        ),
      ],
    );

    final List<Widget> children = <Widget>[
      ServiceStatusCard(summary: overview.summary, onUpgrade: _scrollToPlans),
      if (overview.isExempt) ...<Widget>[
        const SizedBox(height: AppDimens.paddingX8),
        ServiceHint(StringConstants.testAccountNeverBlocked),
      ],
      // Clears the hero's drop shadow.
      SizedBox(height: wide ? AppDimens.paddingX16 : AppDimens.paddingX12),
      ServiceStatsRow(counts: overview.counts),
      SizedBox(height: wide ? AppDimens.paddingX24 : AppDimens.paddingX20),
      if (desktop)
        // Plans beside the Manage rail, both starting on the same top edge.
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(child: upgrade),
            const SizedBox(width: AppDimens.paddingX24),
            SizedBox(width: AppDimens.serviceSideColumnWidth, child: manage),
          ],
        )
      else ...<Widget>[
        manage,
        const SizedBox(height: AppDimens.paddingX24),
        upgrade,
      ],
    ];

    final double maxWidth = desktop
        ? AppDimens.serviceDashboardMaxWidth
        : AppDimens.serviceListMaxWidth;
    final double horizontal = !wide
        ? AppDimens.paddingX20
        : math.max(AppDimens.paddingX24, (context.screenWidth - maxWidth) / 2);

    return RefreshIndicator(
      color: LightColor.secondaryColor,
      onRefresh: () => _load(quiet: true),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: EdgeInsets.fromLTRB(
          horizontal,
          wide ? AppDimens.paddingX24 : AppDimens.paddingX16,
          horizontal,
          AppDimens.paddingX50,
        ),
        children: children,
      ),
    );
  }

  Widget _venueStep(ServicePackage plan) {
    final List<VenueCoverage> paying = _payingFor;
    final bool hasPending = _venues.any(
      (VenueCoverage v) => v.hasPendingPayment,
    );
    final bool canContinue =
        paying.isNotEmpty && !_allBlockedByPending && !_checkingOut;
    final Widget button = CustomButton(
      key: const Key('service-continue-button'),
      text: StringConstants.continueToPay,
      icon: Icons.arrow_forward_rounded,
      isLoading: _checkingOut,
      onPressed: canContinue ? _continueToPay : null,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const SizedBox(height: AppDimens.paddingX24),
        ServiceSectionHeading(
          StringConstants.whoIsThisPaymentFor,
          subtitle: StringConstants.chooseVenuesToPaySubtitle,
        ),
        const SizedBox(height: AppDimens.paddingX10),
        ServiceScopeToggle(
          payAll: _payAll,
          onChanged: (bool v) => setState(() => _payAll = v),
        ),
        const SizedBox(height: AppDimens.paddingX12),
        ServiceVenueList(
          venues: _venues,
          price: plan.finalPrice,
          payAll: _payAll,
          picked: _picked,
          onToggle: _toggleVenue,
        ),
        if (_allBlockedByPending) ...<Widget>[
          const SizedBox(height: AppDimens.paddingX8),
          ServiceHint(StringConstants.paymentPendingForVenues, error: true),
        ] else if (_payAll) ...<Widget>[
          const SizedBox(height: AppDimens.paddingX8),
          ServiceHint(StringConstants.allVenuesIncluded(_venues.length)),
        ] else if (paying.isEmpty) ...<Widget>[
          const SizedBox(height: AppDimens.paddingX8),
          ServiceHint(StringConstants.selectAtLeastOneVenueToPay, error: true),
        ] else if (hasPending) ...<Widget>[
          const SizedBox(height: AppDimens.paddingX8),
          ServiceHint(StringConstants.venuesUnderReviewSkipped),
        ],
        const SizedBox(height: AppDimens.paddingX16),
        _TotalRow(
          label: StringConstants.planForVenues(plan.name, paying.length),
          total: plan.finalPrice * paying.length,
        ),
        const SizedBox(height: AppDimens.paddingX16),
        // Full width on a
        // phone, right-aligned at a fixed width from tablet up.
        if (!context.isTabletOrWider)
          button
        else
          Align(
            alignment: Alignment.centerRight,
            child: SizedBox(width: AppDimens.formActionMaxWidth, child: button),
          ),
      ],
    );
  }
}

/// What the button below pays, in the venue-card figure style. Checkout
/// confirms the figure before anything is paid.
class _TotalRow extends StatelessWidget {
  const _TotalRow({required this.label, required this.total});

  final String label;
  final double total;

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);
    return ServiceCard(
      padding: const EdgeInsets.all(AppDimens.paddingX14),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  StringConstants.amountToPay,
                  style: textTheme.bodyMiniSubTitle?.copyWith(
                    color: LightColor.hintTextColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyTextSmall?.copyWith(
                    color: LightColor.primaryTextColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppDimens.paddingX8),
          Text(
            Money.npr(total),
            style: textTheme.bodyTextMedium?.copyWith(
              color: LightColor.brandTextColor,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
