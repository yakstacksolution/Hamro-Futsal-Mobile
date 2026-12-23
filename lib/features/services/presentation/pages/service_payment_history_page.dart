import 'package:dartz/dartz.dart' hide State;
import 'package:flutter/material.dart';
import 'package:hamro_futsal/core/date_time/app_date_format.dart';
import 'package:hamro_futsal/core/helper/exception_helper.dart';
import 'package:hamro_futsal/core/theme/app_colors.dart';
import 'package:hamro_futsal/core/theme/futsal_text.dart';
import 'package:hamro_futsal/core/theme/futsal_theme.dart';
import 'package:hamro_futsal/core/utils/dimens.dart';
import 'package:hamro_futsal/core/utils/responsive.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';
import 'package:hamro_futsal/core/widgets/app_message_view.dart';
import 'package:hamro_futsal/core/widgets/custom_app_bar.dart';
import 'package:hamro_futsal/core/widgets/loading_widget.dart';
import 'package:hamro_futsal/features/services/presentation/widgets/service_shared_widgets.dart';
import 'package:hamro_futsal/features/services/data/model/subscription_models.dart';
import 'package:hamro_futsal/features/services/data/repositories/services_repository.dart';
import 'package:hamro_futsal/features/services/presentation/pages/service_payment_details_page.dart';
import 'package:hamro_futsal/features/services/presentation/widgets/services_widgets.dart';

/// Every service payment, newest first, 20 a page, filterable by status.
class ServicePaymentHistoryPage extends StatefulWidget {
  const ServicePaymentHistoryPage({super.key, this.repository});

  final ServicesRepository? repository;

  @override
  State<ServicePaymentHistoryPage> createState() =>
      _ServicePaymentHistoryPageState();
}

class _ServicePaymentHistoryPageState extends State<ServicePaymentHistoryPage> {
  static const int _perPage = 20;

  late final ServicesRepository _repository =
      widget.repository ?? const ServicesRepositoryImpl();
  final ScrollController _scroll = ScrollController();

  SubscriptionPaymentStatus? _status;
  List<SubscriptionPayment> _items = const <SubscriptionPayment>[];
  int _page = 0;
  bool _hasMore = true;
  bool _loading = true;
  bool _loadingMore = false;
  String? _error;

  /// Drops answers for a filter the vendor has already left.
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    _reload();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    if (_scroll.position.extentAfter < 320) _loadMore();
  }

  Future<void> _reload({bool quiet = false}) async {
    final int generation = ++_generation;
    if (!quiet) {
      setState(() {
        _loading = true;
        _error = null;
        _items = const <SubscriptionPayment>[];
      });
    }
    final Either<AppException, SubscriptionPaymentPage> result =
        await _repository.getPayments(perPage: _perPage, status: _status);
    if (!mounted || generation != _generation) return;
    result.fold(
      (AppException e) => setState(() {
        _loading = false;
        if (_items.isEmpty) _error = e.errorMessage;
      }),
      (SubscriptionPaymentPage page) => setState(() {
        _loading = false;
        _error = null;
        _items = page.items;
        _page = page.currentPage;
        _hasMore = page.hasMore;
      }),
    );
  }

  Future<void> _loadMore() async {
    if (_loading || _loadingMore || !_hasMore || _error != null) return;
    final int generation = _generation;
    setState(() => _loadingMore = true);
    final Either<AppException, SubscriptionPaymentPage> result =
        await _repository.getPayments(
          page: _page + 1,
          perPage: _perPage,
          status: _status,
        );
    if (!mounted || generation != _generation) return;
    result.fold(
      // Stop paging; pulling down starts over.
      (_) => setState(() {
        _loadingMore = false;
        _hasMore = false;
      }),
      (SubscriptionPaymentPage page) => setState(() {
        _loadingMore = false;
        final Set<int> seen = <int>{for (final p in _items) p.id};
        _items = <SubscriptionPayment>[
          ..._items,
          ...page.items.where((SubscriptionPayment p) => seen.add(p.id)),
        ];
        _page = page.currentPage;
        _hasMore = page.hasMore;
      }),
    );
  }

  /// The payments as they came (newest first), with a month heading —
  /// in the user's calendar — before each new month.
  List<Object> _rowsByMonth() {
    final List<Object> rows = <Object>[];
    String? current;
    for (final SubscriptionPayment p in _items) {
      final String month = p.paidAt == null
          ? ''
          : AppDateFormat.monthYear(p.paidAt!);
      if (month.isNotEmpty && month != current) rows.add(month);
      current = month;
      rows.add(p);
    }
    return rows;
  }

  void _setStatus(SubscriptionPaymentStatus? status) {
    if (status == _status) return;
    setState(() => _status = status);
    _reload();
  }

  Future<void> _open(SubscriptionPayment payment) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ServicePaymentDetailsPage(
          paymentId: payment.id,
          initial: payment,
          repository: _repository,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Same capped, centred column as the finance statement lists.
    final double inset = !context.isTabletOrWider
        ? AppDimens.paddingX20
        : ((context.screenWidth - AppDimens.serviceListMaxWidth) / 2).clamp(
            AppDimens.paddingX32,
            double.infinity,
          );
    return Scaffold(
      backgroundColor: LightColor.background,
      appBar: CustomAppBar(title: StringConstants.paymentHistory),
      body: SafeArea(
        top: false,
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(
                top: AppDimens.paddingX16,
                bottom: AppDimens.paddingX4,
              ),
              child: _StatusFilter(
                value: _status,
                onChanged: _setStatus,
                inset: inset,
              ),
            ),
            Expanded(child: _list(inset)),
          ],
        ),
      ),
    );
  }

  Widget _list(double inset) {
    if (_loading && _items.isEmpty) {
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
    if (_error != null) {
      return AppMessageView(
        icon: Icons.cloud_off_rounded,
        title: StringConstants.couldNotLoadServicePayments,
        message: _error!,
        actionLabel: StringConstants.retry,
        onAction: _reload,
      );
    }
    return RefreshIndicator(
      color: LightColor.secondaryColor,
      onRefresh: () => _reload(quiet: true),
      child: _items.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: <Widget>[
                const SizedBox(height: AppDimens.paddingX50),
                ServiceEmptyState(
                  icon: Icons.receipt_long_outlined,
                  title: StringConstants.noServicePaymentsYet,
                  body: StringConstants.servicePaymentsAppearHere,
                ),
              ],
            )
          : Builder(
              builder: (BuildContext context) {
                final List<Object> rows = _rowsByMonth();
                return ListView.builder(
                  controller: _scroll,
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  padding: EdgeInsets.fromLTRB(
                    inset,
                    AppDimens.paddingX4,
                    inset,
                    AppDimens.paddingX24,
                  ),
                  itemCount: rows.length + (_hasMore ? 1 : 0),
                  itemBuilder: (BuildContext context, int i) {
                    if (i >= rows.length) {
                      return const Padding(
                        padding: EdgeInsets.all(AppDimens.paddingX16),
                        child: Center(
                          child: SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2.4),
                          ),
                        ),
                      );
                    }
                    final Object row = rows[i];
                    if (row is String) return _MonthHeader(row);
                    final SubscriptionPayment payment =
                        row as SubscriptionPayment;
                    return Padding(
                      padding: const EdgeInsets.only(
                        bottom: AppDimens.paddingX10,
                      ),
                      child: ServicePaymentTile(
                        key: ValueKey<int>(payment.id),
                        payment: payment,
                        onTap: () => _open(payment),
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}

class _MonthHeader extends StatelessWidget {
  const _MonthHeader(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimens.paddingX4,
        AppDimens.paddingX12,
        AppDimens.paddingX4,
        AppDimens.paddingX8,
      ),
      child: Text(
        label.toUpperCase(),
        style: FutsalTheme.getTextTheme(context).bodyTextSmall?.copyWith(
          color: LightColor.hintTextColor,
          fontSize: AppDimens.fontBodySubTitle,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
        ),
      ),
    );
  }
}

class _StatusFilter extends StatelessWidget {
  const _StatusFilter({
    required this.value,
    required this.onChanged,
    required this.inset,
  });

  final SubscriptionPaymentStatus? value;
  final ValueChanged<SubscriptionPaymentStatus?> onChanged;

  /// The list's side margin, so the first chip lines up with the cards.
  final double inset;

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);
    final List<(SubscriptionPaymentStatus?, String)> options =
        <(SubscriptionPaymentStatus?, String)>[
          (null, StringConstants.all),
          (SubscriptionPaymentStatus.pending, StringConstants.underReview),
          (SubscriptionPaymentStatus.verified, StringConstants.verified),
          (SubscriptionPaymentStatus.rejected, StringConstants.rejected),
        ];
    // One scrolling row; the padding lives inside the scroll view so chips
    // slide out to the screen edges instead of being clipped at the inset.
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: inset),
      child: Row(
        children: <Widget>[
          for (int i = 0; i < options.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(width: AppDimens.paddingX8),
            _chip(textTheme, options[i].$1, options[i].$2),
          ],
        ],
      ),
    );
  }

  Widget _chip(
    FutsalTextTheme textTheme,
    SubscriptionPaymentStatus? status,
    String label,
  ) {
    return ChoiceChip(
      key: Key('service-history-filter-${status?.name ?? 'all'}'),
      label: Text(label),
      selected: status == value,
      showCheckmark: false,
      onSelected: (_) => onChanged(status),
      selectedColor: LightColor.categoryContainer(LightColor.secondaryColor),
      backgroundColor: LightColor.cardColor,
      side: BorderSide(
        color: status == value
            ? LightColor.brandTextColor
            : LightColor.dividerColor,
      ),
      labelStyle: textTheme.bodyTextSmall?.copyWith(
        color: status == value
            ? LightColor.brandTextColor
            : LightColor.secondaryTextColor,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
