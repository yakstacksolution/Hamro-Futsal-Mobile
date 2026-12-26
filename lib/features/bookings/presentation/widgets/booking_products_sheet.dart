import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:hamro_futsal/core/api/client.dart';
import 'package:hamro_futsal/core/routers/app_router_params.dart';
import 'package:hamro_futsal/core/api/api_client/result.dart';
import 'package:hamro_futsal/core/theme/app_colors.dart';
import 'package:hamro_futsal/core/theme/futsal_text.dart';
import 'package:hamro_futsal/core/theme/futsal_theme.dart';
import 'package:hamro_futsal/core/utils/app_utils.dart';
import 'package:hamro_futsal/core/utils/currency.dart';
import 'package:hamro_futsal/core/utils/dimens.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';
import 'package:hamro_futsal/features/vendor_operations/presentation/widgets/ops_payment_section.dart';
import 'package:hamro_futsal/core/widgets/custom_bottom_sheet.dart';
import 'package:hamro_futsal/core/widgets/data_card.dart';
import 'package:hamro_futsal/core/widgets/custom_button.dart';
import 'package:hamro_futsal/core/widgets/custom_text_field.dart';
import 'package:hamro_futsal/features/bookings/data/model/booking_model.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/booking_details_widgets.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/bookings_phone_style.dart';
import 'package:hamro_futsal/features/dashboard/presentation/widgets/home_header_style.dart';
import 'package:hamro_futsal/features/products/data/model/product_models.dart';

bool bookingSupportsProducts(BookingModel booking) {
  return booking.status == BookingStatus.confirmed;
}

bool bookingCanComplete(BookingModel booking) {
  return booking.status == BookingStatus.confirmed;
}

enum BookingPaymentType {
  cash,
  online;

  String get apiValue => name;

  String get label => this == BookingPaymentType.cash
      ? StringConstants.cash
      : StringConstants.online;

  IconData get icon => this == BookingPaymentType.cash
      ? Icons.payments_rounded
      : Icons.account_balance_wallet_rounded;
}

class BookingPaymentLine {
  const BookingPaymentLine({required this.type, required this.amount});

  final BookingPaymentType type;
  final double amount;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'payment_type': type.apiValue,
    'value': amount == amount.roundToDouble() ? amount.round() : amount,
  };
}

class BookingCompleteResult {
  const BookingCompleteResult({
    required this.payments,
    required this.discount,
    required this.amountPaid,
    required this.isPartial,
  });

  final List<BookingPaymentLine> payments;
  final double discount;
  final double amountPaid;
  final bool isPartial;

  BookingPaymentType get paymentType =>
      payments
          .where((BookingPaymentLine l) => l.amount > 0)
          .firstOrNull
          ?.type ??
      payments.firstOrNull?.type ??
      BookingPaymentType.cash;
}

class BookingCompletionResponse {
  const BookingCompletionResponse({required this.success, this.booking});

  final bool success;
  final BookingModel? booking;

  BookingModel completedFrom(BookingModel original) {
    final BookingModel? returned = booking;
    return (returned != null && returned.id == original.id
            ? returned
            : original)
        .copyWith(status: BookingStatus.completed);
  }
}

final Set<int> _bookingsBeingCompleted = <int>{};

final Map<int, Future<BookingCompletionResponse>> _pendingCompletions =
    <int, Future<BookingCompletionResponse>>{};

Future<void> runBookingCompletionOnce(
  int bookingId,
  Future<void> Function() flow,
) async {
  if (!_bookingsBeingCompleted.add(bookingId)) return;
  try {
    await flow();
  } finally {
    _bookingsBeingCompleted.remove(bookingId);
  }
}

@visibleForTesting
Future<BookingCompletionResponse> Function(
  int bookingId, {
  BookingCompleteResult? result,
  List<Map<String, dynamic>>? extraItems,
})?
debugSendCompleteBooking;

Future<BookingCompletionResponse> completeBooking(
  int bookingId, {
  BookingCompleteResult? result,
  List<Map<String, dynamic>>? extraItems,
}) {
  final Future<BookingCompletionResponse>? pending =
      _pendingCompletions[bookingId];
  if (pending != null) return pending;

  final Future<BookingCompletionResponse> request =
      (debugSendCompleteBooking ?? _sendCompleteBooking)(
        bookingId,
        result: result,
        extraItems: extraItems,
      ).whenComplete(() {
        // A block, not `=> remove(...)`: `remove` returns this very future,
        // and `whenComplete` waits on a future its callback returns — the
        // request would wait on itself and never complete.
        _pendingCompletions.remove(bookingId);
      });
  _pendingCompletions[bookingId] = request;
  return request;
}

Future<BookingCompletionResponse> _sendCompleteBooking(
  int bookingId, {
  BookingCompleteResult? result,
  List<Map<String, dynamic>>? extraItems,
}) async {
  final response = await Client.instance().getAuthManager().completeBooking(
    bookingId: bookingId,
    // `confirm` is required by the API; completing always confirms.
    confirm: true,
    // Each type with what it paid — cash, online, or both.
    payments: result == null
        ? null
        : <Map<String, dynamic>>[
            for (final BookingPaymentLine line in result.payments)
              if (line.amount > 0) line.toJson(),
          ],
    discount: result?.discount ?? 0,
    // Only sent for a partial settlement — a full payment omits it.
    partialAmount: (result != null && result.isPartial)
        ? result.amountPaid
        : null,
    extraItems: extraItems,
  );
  if (!response.isSuccess()) {
    return const BookingCompletionResponse(success: false);
  }
  try {
    return BookingCompletionResponse(
      success: true,
      booking: BookingModel.fromResponse(response.getValue()),
    );
  } catch (_) {
    return const BookingCompletionResponse(success: true);
  }
}

class BookingCollectDueResult {
  const BookingCollectDueResult({
    required this.amount,
    required this.paymentMethod,
    required this.paymentNote,
  });

  final double amount;
  final BookingPaymentType paymentMethod;
  final String paymentNote;
}

Future<bool> collectBookingDue(
  int bookingId,
  BookingCollectDueResult result,
) async {
  final response = await Client.instance().getAuthManager().collectBookingDue(
    bookingId: bookingId,
    data: <String, dynamic>{
      'amount': result.amount,
      'payment_method': result.paymentMethod.apiValue,
      'payment_note': result.paymentNote.trim(),
    },
  );
  return response.isSuccess();
}

Future<BookingCollectDueResult?> showCollectBookingDueSheet(
  BuildContext context,
  BookingModel booking,
) {
  return showAppBottomSheet<BookingCollectDueResult>(
    context: context,
    wrapWithCustomSheet: false,
    builder: (_) =>
        HomeHeaderTheme(child: _CollectBookingDueSheet(booking: booking)),
  );
}

Future<BookingCompleteResult?> showBookingCompleteSheet(
  BuildContext context,
  BookingModel booking,
) {
  return showAppBottomSheet<BookingCompleteResult>(
    context: context,
    wrapWithCustomSheet: false,
    builder: (_) =>
        HomeHeaderTheme(child: _CompleteBookingSheet(booking: booking)),
  );
}

/// Products were saved on a booking.
class BookingProductsResult {
  const BookingProductsResult({this.booking});

  /// The booking as the server now has it, when its answer said so.
  final BookingModel? booking;
}

/// Null when it was closed without saving.
Future<BookingProductsResult?> openBookingProductsSheet(
  BuildContext context,
  BookingModel booking,
) {
  return showAppBottomSheet<BookingProductsResult>(
    context: context,
    wrapWithCustomSheet: false,
    builder: (_) =>
        HomeHeaderTheme(child: _ProductsCartSheet(booking: booking)),
  );
}

// ─── Data access (thin wrapper over the shared API client) ────────────────────

/// Stands in for the server in tests.
@visibleForTesting
Future<Result> Function(int venueId, int page)? debugFetchVenueProducts;

/// Stands in for the server in tests.
@visibleForTesting
Future<Result> Function(int bookingId, Map<String, dynamic> data)?
debugSaveBookingProducts;

class _BookingProductsService {
  const _BookingProductsService();

  static const int _maxPages = 10;

  /// The venue's products, switched-off ones included. The same request as the
  /// products section, read page by page so a long list comes complete.
  Future<List<ProductModel>> fetchVenueProducts(int venueId) async {
    final Map<int, ProductModel> products = <int, ProductModel>{};
    for (int page = 1; page <= _maxPages; page++) {
      final Result response =
          await (debugFetchVenueProducts?.call(venueId, page) ??
              Client.instance().getAuthManager().getProducts(
                venueId: venueId,
                perPage: 50,
                page: page,
              ));
      if (response.isError()) {
        throw Exception('Could not load products for this venue.');
      }
      final dynamic payload = response.getValue();
      for (final ProductModel product in _parseProducts(payload)) {
        // Only this venue's: another venue's product cannot be sold here.
        final bool isOurs = product.venueId == 0 || product.venueId == venueId;
        if (product.id > 0 && product.name.isNotEmpty && isOurs) {
          products[product.id] = product;
        }
      }
      if (!_hasMorePages(payload)) break;
    }
    return products.values.toList(growable: false);
  }

  bool _hasMorePages(dynamic payload) {
    final dynamic data = payload is Map ? payload['data'] : null;
    final dynamic pagination = data is Map ? data['pagination'] : null;
    return pagination is Map && pagination['has_more_pages'] == true;
  }

  /// Saves the cart and gives back the booking the server answers with, or
  /// null when the answer holds none.
  Future<BookingModel?> submit(
    int bookingId,
    Map<ProductModel, int> cart,
  ) async {
    final List<Map<String, dynamic>> items = cart.entries
        .where((MapEntry<ProductModel, int> e) => e.value > 0)
        .map(
          (MapEntry<ProductModel, int> e) => <String, dynamic>{
            'product_id': e.key.id,
            'quantity': e.value,
          },
        )
        .toList(growable: false);
    final Map<String, dynamic> data = <String, dynamic>{'extra_items': items};
    final Result response =
        await (debugSaveBookingProducts?.call(bookingId, data) ??
            Client.instance().getAuthManager().addBookingProducts(
              bookingId: bookingId,
              data: data,
            ));
    if (response.isError()) {
      throw Exception('Could not add products to this booking.');
    }
    // Saved. An answer that cannot be read is no reason to say otherwise.
    try {
      final BookingModel saved = BookingModel.fromResponse(response.getValue());
      return saved.id == bookingId ? saved : null;
    } catch (_) {
      return null;
    }
  }

  List<ProductModel> _parseProducts(dynamic payload) {
    return _findList(payload, 0)
        .whereType<Map>()
        .map((item) => ProductModel.fromJson(Map<String, dynamic>.from(item)))
        .toList(growable: false);
  }

  List<dynamic> _findList(dynamic node, int depth) {
    if (node is List) return node;
    if (node is Map && depth < 4) {
      for (final String key in const <String>[
        'data',
        'products',
        'items',
        'results',
      ]) {
        final dynamic child = node[key];
        if (child == null) continue;
        final List<dynamic> found = _findList(child, depth + 1);
        if (found.isNotEmpty) return found;
      }
    }
    return const <dynamic>[];
  }
}

// ─── Products section shown on the booking details page ──────────────────────

class BookingProductsSection extends StatelessWidget {
  const BookingProductsSection({
    super.key,
    required this.booking,
    this.onChanged,
    this.canAdd = true,
  });

  final BookingModel booking;

  final VoidCallback? onChanged;

  final bool canAdd;

  @override
  Widget build(BuildContext context) {
    final List<BookingExtraItemModel> items = booking.extraItems;
    if (items.isEmpty) {
      return canAdd
          ? _AddProductsTile(booking: booking, onChanged: onChanged)
          : const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _ExtraItemsCard(items: items, total: booking.extraItemsTotal),
        if (canAdd) ...<Widget>[
          const SizedBox(height: AppDimens.paddingX10),
          _AddProductsTile(booking: booking, onChanged: onChanged),
        ],
      ],
    );
  }
}

class _ExtraItemsCard extends StatelessWidget {
  const _ExtraItemsCard({required this.items, required this.total});

  final List<BookingExtraItemModel> items;
  final double total;

  @override
  Widget build(BuildContext context) {
    return BookingDetailCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          for (int i = 0; i < items.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(height: AppDimens.paddingX12),
            _ExtraItemRow(item: items[i]),
          ],
          Padding(
            padding: EdgeInsets.symmetric(vertical: AppDimens.paddingX12),
            child: Divider(height: 1, color: BookingsColors.divider),
          ),
          BookingAmountRow(
            label: StringConstants.productsSubtotal,
            value: _formatMoney(total),
            labelWeight: FontWeight.w600,
            valueWeight: FontWeight.w700,
          ),
        ],
      ),
    );
  }
}

class _ExtraItemRow extends StatelessWidget {
  const _ExtraItemRow({required this.item});

  final BookingExtraItemModel item;

  @override
  Widget build(BuildContext context) {
    final FutsalTextTheme textTheme = FutsalTheme.getTextTheme(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                item.name.trim().isEmpty ? StringConstants.product : item.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodyTextMedium?.copyWith(
                  color: BookingsColors.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppDimens.paddingX2),
              Text(
                item.unitPrice > 0
                    ? '${item.quantity} × ${_formatMoney(item.unitPrice)}'
                    : StringConstants.qtyCount(item.quantity),
                style: textTheme.bodyTextSmall?.copyWith(
                  color: BookingsColors.muted,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppDimens.paddingX12),
        Text(
          _formatMoney(item.totalAmount),
          style: textTheme.bodyTextMedium?.copyWith(
            color: BookingsColors.ink,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _AddProductsTile extends StatelessWidget {
  const _AddProductsTile({required this.booking, this.onChanged});

  final BookingModel booking;
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context) {
    final FutsalTextTheme textTheme = FutsalTheme.getTextTheme(context);
    final bool hasItems = booking.extraItems.isNotEmpty;
    return Material(
      color: BookingsColors.surface,
      borderRadius: BorderRadius.circular(AppDimens.radiusX14),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppDimens.radiusX14),
        onTap: () async {
          final BookingProductsResult? result = await openBookingProductsSheet(
            context,
            booking,
          );
          if (result != null) onChanged?.call();
        },
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimens.paddingX16,
            vertical: AppDimens.paddingX14,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppDimens.radiusX14),
            border: Border.all(color: BookingsColors.cardBorder),
          ),
          child: Row(
            children: <Widget>[
              Icon(
                Icons.add_rounded,
                color: BookingsColors.green,
                size: AppDimens.sizeX18,
              ),
              const SizedBox(width: AppDimens.paddingX10),
              Expanded(
                child: Text(
                  hasItems
                      ? StringConstants.addMoreProducts
                      : StringConstants.addProducts,
                  style: textTheme.bodyTextMedium?.copyWith(
                    color: BookingsColors.green,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: BookingsColors.muted,
                size: AppDimens.sizeX18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class BookingActionChip extends StatelessWidget {
  const BookingActionChip({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = LightColor.secondaryColor,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final FutsalTextTheme textTheme = FutsalTheme.getTextTheme(context);
    return Material(
      color: color.withValues(alpha: 0.10),
      borderRadius: BorderRadius.circular(AppDimens.radiusX20),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppDimens.radiusX20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimens.paddingX10,
            vertical: AppDimens.paddingX6,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(icon, size: AppDimens.sizeX14, color: color),
              const SizedBox(width: AppDimens.paddingX4),
              Text(
                label,
                style: textTheme.bodyTextSmall?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                  fontSize: AppDimens.fontBodySubTitle,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── The cart sheet ───────────────────────────────────────────────────────────

class _ProductsCartSheet extends StatefulWidget {
  const _ProductsCartSheet({required this.booking});

  final BookingModel booking;

  @override
  State<_ProductsCartSheet> createState() => _ProductsCartSheetState();
}

class _ProductsCartSheetState extends State<_ProductsCartSheet> {
  static const _BookingProductsService _service = _BookingProductsService();

  late Future<List<ProductModel>> _future;
  final Map<int, int> _quantities = <int, int>{};
  List<ProductModel> _products = <ProductModel>[];
  bool _submitting = false;

  /// The venue has products, but every one is switched off.
  bool _onlyInactive = false;

  int get _venueId => widget.booking.venueId ?? 0;

  @override
  void initState() {
    super.initState();
    // Pre-fill the cart with products already attached to this booking so the
    // sheet reflects the current extra_items and their counts.
    for (final BookingExtraItemModel item in widget.booking.extraItems) {
      if (item.productId > 0 && item.quantity > 0) {
        _quantities[item.productId] = item.quantity;
      }
    }
    _future = _load();
  }

  Future<List<ProductModel>> _load() async {
    if (_venueId <= 0) {
      throw Exception('This booking is missing venue information.');
    }
    final List<ProductModel> all = await _service.fetchVenueProducts(_venueId);
    final Iterable<ProductModel> venueProducts = all.where(
      (ProductModel p) => p.isActive,
    );
    _onlyInactive = all.isNotEmpty && venueProducts.isEmpty;
    // Merge in products already attached to this booking (extra_items) so they
    // always show with their counts even if deactivated or missing from the
    // active venue list. Existing entries keep the venue product details.
    final List<ProductModel> merged = <ProductModel>[...venueProducts];
    final Set<int> ids = merged.map((ProductModel p) => p.id).toSet();
    for (final BookingExtraItemModel item in widget.booking.extraItems) {
      if (item.productId <= 0 || ids.contains(item.productId)) continue;
      merged.add(
        ProductModel(
          id: item.productId,
          venueId: _venueId,
          name: item.name.isEmpty
              ? StringConstants.productNumber(item.productId)
              : item.name,
          price: item.unitPrice,
          isActive: true,
        ),
      );
      ids.add(item.productId);
    }
    // Already-added products (pre-filled quantity) float to the top.
    merged.sort((ProductModel a, ProductModel b) {
      final bool sa = (_quantities[a.id] ?? 0) > 0;
      final bool sb = (_quantities[b.id] ?? 0) > 0;
      if (sa == sb) return 0;
      return sa ? -1 : 1;
    });
    _products = merged;
    return merged;
  }

  double _priceFor(int productId) {
    for (final ProductModel product in _products) {
      if (product.id == productId) return product.price;
    }
    for (final BookingExtraItemModel item in widget.booking.extraItems) {
      if (item.productId == productId) return item.unitPrice;
    }
    return 0;
  }

  double get _total {
    double sum = 0;
    _quantities.forEach((int productId, int quantity) {
      sum += _priceFor(productId) * quantity;
    });
    return sum;
  }

  int get _itemCount =>
      _quantities.values.fold<int>(0, (int sum, int qty) => sum + qty);

  void _setQuantity(ProductModel product, int quantity) {
    setState(() {
      if (quantity <= 0) {
        _quantities.remove(product.id);
      } else {
        _quantities[product.id] = quantity;
      }
    });
  }

  /// Opens the products section over this sheet, and reads the products again
  /// on the way back, so a new one is ready to pick.
  Future<void> _manageProducts() async {
    await context.pushNamed(AppRouterParams.products.name);
    if (mounted) _reload();
  }

  void _reload() {
    // A block: setState refuses a callback that returns a Future.
    setState(() {
      _future = _load();
    });
  }

  Future<void> _submit() async {
    if (_itemCount == 0 || _submitting) return;
    setState(() => _submitting = true);
    try {
      final Map<ProductModel, int> cart = <ProductModel, int>{
        for (final ProductModel p in _products)
          if ((_quantities[p.id] ?? 0) > 0) p: _quantities[p.id]!,
      };
      final BookingModel? saved = await _service.submit(
        widget.booking.id,
        cart,
      );
      if (!mounted) return;
      Navigator.of(context).pop(BookingProductsResult(booking: saved));
      AppUtils().showSnackBar(
        context,
        MsgType.success,
        StringConstants.productsAddedToBooking,
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _submitting = false);
      AppUtils().showSnackBar(
        context,
        MsgType.error,
        StringConstants.couldNotAddProductsTryAgain,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final double maxHeight = MediaQuery.sizeOf(context).height * 0.82;
    return CustomBottomSheet(
      backgroundColor: BookingsColors.surface,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: FutureBuilder<List<ProductModel>>(
          future: _future,
          builder: (context, snapshot) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _header(context),
              const SizedBox(height: AppDimens.paddingX12),
              Flexible(
                child: Builder(
                  builder: (context) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const _CartLoading();
                    }
                    if (snapshot.hasError) {
                      return _CartMessage(
                        icon: Icons.wifi_off_rounded,
                        color: LightColor.redColor,
                        title: StringConstants.couldNotLoadProducts,
                        subtitle:
                            StringConstants.checkYourConnectionAndTryAgain,
                        actionLabel: StringConstants.retry,
                        actionIcon: Icons.refresh_rounded,
                        onAction: _reload,
                      );
                    }
                    final List<ProductModel> products =
                        snapshot.data ?? const <ProductModel>[];
                    if (products.isEmpty) {
                      return _CartMessage(
                        icon: Icons.inventory_2_outlined,
                        color: LightColor.secondaryColor,
                        title: _onlyInactive
                            ? StringConstants.noProductsAvailable
                            : StringConstants.noProductsForBooking,
                        subtitle: _onlyInactive
                            ? StringConstants.venueHasNoActiveProducts
                            : StringConstants.addProductFirst,
                        actionLabel: StringConstants.goToProducts,
                        actionIcon: Icons.inventory_2_outlined,
                        onAction: _manageProducts,
                      );
                    }
                    return ListView.separated(
                      physics: const BouncingScrollPhysics(),
                      shrinkWrap: true,
                      padding: const EdgeInsets.only(
                        top: AppDimens.paddingX4,
                        bottom: AppDimens.paddingX8,
                      ),
                      itemCount: products.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: AppDimens.paddingX10),
                      itemBuilder: (_, int i) {
                        final ProductModel product = products[i];
                        return _CartProductTile(
                          product: product,
                          quantity: _quantities[product.id] ?? 0,
                          calculatedAmount:
                              product.price * (_quantities[product.id] ?? 0),
                          onChanged: (int qty) => _setQuantity(product, qty),
                        );
                      },
                    );
                  },
                ),
              ),
              // Nothing to total or add without products.
              if (snapshot.connectionState == ConnectionState.waiting ||
                  (snapshot.data?.isNotEmpty ?? false))
                _footer(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) {
    final FutsalTextTheme textTheme = FutsalTheme.getTextTheme(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                StringConstants.addProducts,
                style: textTheme.bodyTextLarge?.copyWith(
                  fontSize: 18,
                  color: BookingsColors.ink,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppDimens.paddingX2),
              Text(
                StringConstants.sellAddOnsForBooking,
                style: textTheme.bodyTextSmall?.copyWith(
                  fontSize: 13,
                  color: BookingsColors.muted,
                ),
              ),
            ],
          ),
        ),
        if (_itemCount > 0) ...<Widget>[
          const SizedBox(width: AppDimens.paddingX8),
          // The same chip the cards use, so the count reads as a state of the
          // sheet rather than as a second button.
          DataCardChip(
            label: StringConstants.itemCount(_itemCount),
            color: LightColor.secondaryColor,
          ),
        ],
      ],
    );
  }

  Widget _footer(BuildContext context) {
    final FutsalTextTheme textTheme = FutsalTheme.getTextTheme(context);
    return Padding(
      padding: const EdgeInsets.only(top: AppDimens.paddingX12),
      child: Column(
        children: <Widget>[
          Divider(height: 1, color: BookingsColors.divider),
          const SizedBox(height: AppDimens.paddingX12),
          Row(
            children: <Widget>[
              Text(
                StringConstants.total,
                style: textTheme.bodyTextMedium?.copyWith(
                  color: BookingsColors.muted,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Text(
                _formatMoney(_total),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.bodyTextLarge?.copyWith(
                  color: LightColor.secondaryColor,
                  fontWeight: FontWeight.w700,
                  // Same tabular digits as the cards, so the total does not
                  // jitter as quantities change.
                  fontFeatures: const <FontFeature>[
                    FontFeature.tabularFigures(),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimens.paddingX12),
          CustomButton(
            key: const Key('save-booking-products'),
            text: _itemCount == 0
                ? StringConstants.addProducts
                : StringConstants.addToBookingCount(_itemCount),
            isLoading: _submitting,
            onPressed: _itemCount == 0 ? null : _submit,
            backgroundColor: BookingsColors.greenFill,
            minHeight: AppDimens.sizeX48,
            borderRadius: 10,
            fontSize: 14,
          ),
        ],
      ),
    );
  }
}

// ─── Complete-booking sheet ───────────────────────────────────────────────────

String _formatMoney(double amount) => Money.npr(amount);

/// The payment section names methods as the API does.
BookingPaymentType _typeOf(PaymentLineField line) => BookingPaymentType.values
    .firstWhere((BookingPaymentType type) => type.apiValue == line.method);

class _CollectBookingDueSheet extends StatefulWidget {
  const _CollectBookingDueSheet({required this.booking});

  final BookingModel booking;

  @override
  State<_CollectBookingDueSheet> createState() =>
      _CollectBookingDueSheetState();
}

class _CollectBookingDueSheetState extends State<_CollectBookingDueSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final ManualPaymentLines _payment = ManualPaymentLines(amount: _due);
  final TextEditingController _noteController = TextEditingController(
    text: StringConstants.collectedRemainingDueInPerson,
  );
  final FocusNode _noteFocusNode = FocusNode();

  double get _due => widget.booking.amountDueForCollection;
  bool get _canSubmit => _payment.received > 0 && _payment.received <= _due;

  @override
  void dispose() {
    _payment.dispose();
    _noteController.dispose();
    _noteFocusNode.dispose();
    super.dispose();
  }

  String? _validateAmount(String? value) {
    final double? amount = double.tryParse(
      value?.trim().replaceAll(',', '') ?? '',
    );
    if (amount == null || amount <= 0) return StringConstants.enterValidAmount;
    if (amount > _due) {
      return StringConstants.amountCannotExceed(_formatMoney(_due));
    }
    return null;
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!(_formKey.currentState?.validate() ?? false)) return;
    Navigator.of(context).pop(
      BookingCollectDueResult(
        amount: _payment.received,
        paymentMethod: _typeOf(_payment.lines.first),
        paymentNote: _noteController.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final MediaQueryData media = MediaQuery.of(context);
    final FutsalTextTheme textTheme = FutsalTheme.getTextTheme(context);
    final double sheetHeight =
        (media.size.height * 0.65 - media.viewInsets.bottom).clamp(
          media.size.height * 0.32,
          media.size.height * 0.65,
        );
    return CustomBottomSheet(
      backgroundColor: BookingsColors.surface,
      padding: EdgeInsets.only(
        top: AppDimens.paddingX12,
        bottom: media.viewInsets.bottom,
      ),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        height: sheetHeight,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                BookingDetailsSpacing.page,
                AppDimens.paddingX8,
                BookingDetailsSpacing.page,
                AppDimens.paddingX16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    StringConstants.collectDueAmount,
                    style: textTheme.bodyTextLarge?.copyWith(
                      fontSize: 18,
                      color: BookingsColors.ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppDimens.paddingX4),
                  Text(
                    StringConstants.remainsDueForCompletedBooking(
                      _formatMoney(_due),
                    ),
                    style: textTheme.bodyTextSmall?.copyWith(
                      color: BookingsColors.muted,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.symmetric(
                  horizontal: BookingDetailsSpacing.page,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      ManualPaymentSection(
                        payments: _payment,
                        total: _due,
                        // One request, one method.
                        allowSplit: false,
                        amountLabel: StringConstants.amountReceivedNpr,
                        amountKey: const Key('collect-due-amount-field'),
                        amountValidator: _validateAmount,
                        onChanged: () => setState(() {}),
                      ),
                      const SizedBox(height: AppDimens.paddingX16),
                      CustomTextField(
                        controller: _noteController,
                        focusNode: _noteFocusNode,
                        labelText: StringConstants.paymentNote,
                        hintText: StringConstants.howWasDueAmountCollected,
                        isRequired: false,
                        minLines: 2,
                        maxLines: 3,
                        textCapitalization: TextCapitalization.sentences,
                        textInputAction: TextInputAction.newline,
                        ensureVisibleOnFocus: true,
                        inputFormatters: <TextInputFormatter>[
                          LengthLimitingTextInputFormatter(1000),
                        ],
                      ),
                      const SizedBox(height: AppDimens.paddingX16),
                    ],
                  ),
                ),
              ),
            ),
            Container(
              padding: EdgeInsets.fromLTRB(
                BookingDetailsSpacing.page,
                AppDimens.paddingX12,
                BookingDetailsSpacing.page,
                AppDimens.paddingX12 + media.padding.bottom,
              ),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: BookingsColors.divider)),
              ),
              child: CustomButton(
                key: const Key('submit-collect-due-button'),
                text: StringConstants.collectAmount(
                  _formatMoney(_payment.received),
                ),
                onPressed: _canSubmit ? _submit : null,
                backgroundColor: BookingsColors.greenFill,
                minHeight: 48,
                borderRadius: 10,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CompleteBookingSheet extends StatefulWidget {
  const _CompleteBookingSheet({required this.booking});

  final BookingModel booking;

  @override
  State<_CompleteBookingSheet> createState() => _CompleteBookingSheetState();
}

class _CompleteBookingSheetState extends State<_CompleteBookingSheet> {
  final TextEditingController _discountController = TextEditingController();

  late final ManualPaymentLines _payments = ManualPaymentLines(
    amount: _netPayable,
  );

  /// The amount follows the discount until the vendor changes it.
  bool _amountTouched = false;
  late String _suggested = _payments.lines.first.amount.text;

  BookingModel get _booking => widget.booking;

  double get _totalToCollect => _booking.amountDueForCompletion;

  double _parse(TextEditingController c) =>
      double.tryParse(c.text.trim().replaceAll(',', '')) ?? 0;

  double _bound(double value, double max) {
    if (value.isNaN || value < 0) return 0;
    return value > max ? max : value;
  }

  double get _discount => _bound(_parse(_discountController), _totalToCollect);

  double get _netPayable =>
      _bound(_totalToCollect - _discount, double.infinity);

  double get _received => _payments.received;

  double get _amountPaid => _bound(_received, _netPayable);

  double get _remaining => _bound(_netPayable - _amountPaid, double.infinity);

  bool get _overpaid => _received > _netPayable + 0.5;

  bool get _emptySplitLine =>
      _payments.lines.length > 1 &&
      _payments.lines.any((PaymentLineField p) => p.value <= 0);

  bool get _canComplete =>
      !_overpaid && !_emptySplitLine && (_netPayable <= 0 || _received > 0);

  @override
  void dispose() {
    _discountController.dispose();
    _payments.dispose();
    super.dispose();
  }

  void _onDiscountChanged() {
    setState(() {
      if (_amountTouched) return;
      _suggested = _netPayable <= 0
          ? ''
          : ManualPaymentLines.amountText(_netPayable);
      _payments.lines.first.amount.text = _suggested;
    });
  }

  void _onPaymentChanged() {
    setState(() {
      // Switching between cash and online alone leaves the amount as it was.
      _amountTouched =
          _amountTouched ||
          _payments.lines.length > 1 ||
          _payments.lines.first.amount.text != _suggested;
    });
  }

  void _onComplete() {
    Navigator.of(context).pop(
      BookingCompleteResult(
        payments: <BookingPaymentLine>[
          for (final PaymentLineField p in _payments.lines)
            BookingPaymentLine(type: _typeOf(p), amount: p.value),
        ],
        discount: _discount,
        amountPaid: _amountPaid,
        isPartial: _remaining > 0,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final FutsalTextTheme textTheme = FutsalTheme.getTextTheme(context);
    final MediaQueryData media = MediaQuery.of(context);
    // Fixed 80% of the screen so the sheet opens at the same size every time,
    // shrinking only for the keyboard.
    final double height = (media.size.height * 0.8 - media.viewInsets.bottom)
        .clamp(media.size.height * 0.4, media.size.height * 0.8);
    return CustomBottomSheet(
      // White cards on the page colour, as on the details page.
      backgroundColor: BookingsColors.page,
      // Padding is handled per-slot so the footer can span the full width; the
      // keyboard inset lifts the whole sheet instead of covering the actions.
      padding: EdgeInsets.only(
        top: AppDimens.paddingX12,
        bottom: media.viewInsets.bottom,
      ),
      child: SizedBox(
        height: height,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                BookingDetailsSpacing.page,
                AppDimens.paddingX10,
                BookingDetailsSpacing.page,
                AppDimens.paddingX16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    StringConstants.completeBooking,
                    style: textTheme.bodyTextLarge?.copyWith(
                      fontSize: 18,
                      color: BookingsColors.ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppDimens.paddingX4),
                  Text(
                    StringConstants.completeBookingDescription,
                    style: textTheme.bodyTextSmall?.copyWith(
                      fontSize: 13,
                      color: BookingsColors.muted,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(
                  BookingDetailsSpacing.page,
                  0,
                  BookingDetailsSpacing.page,
                  BookingDetailsSpacing.page,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _ReceiptCard(
                      booking: _booking,
                      totalToCollect: _totalToCollect,
                    ),
                    const SizedBox(height: 22),

                    _SectionLabel(StringConstants.discount),
                    const SizedBox(height: AppDimens.paddingX14),
                    CustomTextField(
                      controller: _discountController,
                      labelText: StringConstants.discountAmount,
                      hintText: StringConstants.discountAmountHint,
                      icon: Icons.local_offer_rounded,
                      isRequired: false,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      inputFormatters: <TextInputFormatter>[
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                      ],
                      onChanged: (_) => _onDiscountChanged(),
                    ),
                    const SizedBox(height: 22),

                    _SectionLabel(StringConstants.payment),
                    const SizedBox(height: AppDimens.paddingX14),
                    ManualPaymentSection(
                      payments: _payments,
                      total: _netPayable,
                      amountLabel: StringConstants.amountReceivedNowNpr,
                      // A discount can make an amount too much without the
                      // field being touched.
                      autovalidateMode: AutovalidateMode.always,
                      onChanged: _onPaymentChanged,
                    ),
                    // With nothing to pay there is no total for the section
                    // to check against.
                    if (_overpaid && _netPayable <= 0)
                      Text(
                        StringConstants.moreThanAmountDue(
                          _formatMoney(_netPayable),
                        ),
                        style: textTheme.bodyTextSmall?.copyWith(
                          color: LightColor.redColor,
                        ),
                      ),
                    const SizedBox(height: AppDimens.paddingX14),
                    _SettlementSummary(
                      discount: _discount,
                      netPayable: _netPayable,
                      collectingNow: _amountPaid,
                      remaining: _remaining,
                    ),
                  ],
                ),
              ),
            ),
            // Pinned footer — same treatment as the booking details action bar.
            _CompleteSheetFooter(
              onCancel: () => Navigator.of(context).pop(),
              onComplete: _canComplete ? _onComplete : null,
              amount: _amountPaid,
            ),
          ],
        ),
      ),
    );
  }
}

class _CompleteSheetFooter extends StatelessWidget {
  const _CompleteSheetFooter({
    required this.onCancel,
    required this.onComplete,
    required this.amount,
  });

  final VoidCallback onCancel;
  final VoidCallback? onComplete;
  final double amount;

  @override
  Widget build(BuildContext context) {
    final FutsalTextTheme textTheme = FutsalTheme.getTextTheme(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        BookingDetailsSpacing.page,
        AppDimens.paddingX12,
        BookingDetailsSpacing.page,
        AppDimens.paddingX12 + MediaQuery.viewPaddingOf(context).bottom,
      ),
      decoration: BoxDecoration(
        color: BookingsColors.surface,
        border: Border(top: BorderSide(color: BookingsColors.cardBorder)),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  StringConstants.collectingNow,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyTextSmall?.copyWith(
                    fontSize: 12,
                    color: BookingsColors.muted,
                  ),
                ),
                // Never broken over two lines on a narrow phone.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    _formatMoney(amount),
                    style: textTheme.bodyTextMedium?.copyWith(
                      fontSize: 16,
                      color: BookingsColors.ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppDimens.paddingX12),
          SizedBox(
            width: 88,
            child: CustomButton(
              text: StringConstants.cancel,
              isOutlined: true,
              foregroundColor: BookingsColors.ink,
              borderColor: BookingsColors.fieldBorder,
              minHeight: 44,
              borderRadius: 10,
              fontSize: 14,
              onPressed: onCancel,
            ),
          ),
          const SizedBox(width: AppDimens.paddingX10),
          SizedBox(
            width: 116,
            child: CustomButton(
              text: StringConstants.completeSetup,
              backgroundColor: BookingsColors.greenFill,
              minHeight: 44,
              borderRadius: 10,
              fontSize: 14,
              onPressed: onComplete,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: bookingsText(
        context,
        size: 15,
        color: BookingsColors.ink,
        weight: FontWeight.w700,
      ),
    );
  }
}

class _SettlementSummary extends StatelessWidget {
  const _SettlementSummary({
    required this.discount,
    required this.netPayable,
    required this.collectingNow,
    required this.remaining,
  });

  final double discount;
  final double netPayable;
  final double collectingNow;
  final double remaining;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 13),
      decoration: BoxDecoration(
        color: BookingsColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusX14),
        border: Border.all(color: BookingsColors.cardBorder),
      ),
      child: Column(
        children: <Widget>[
          if (discount > 0)
            _SettlementRow(label: StringConstants.discount, amount: -discount),
          _SettlementRow(
            label: StringConstants.payableAfterDiscount,
            amount: netPayable,
          ),
          _SettlementRow(
            label: StringConstants.collectingNow,
            amount: collectingNow,
            emphasize: true,
          ),
          _SettlementRow(
            label: StringConstants.remainingDue,
            amount: remaining,
            highlightRemaining: remaining > 0,
          ),
        ],
      ),
    );
  }
}

class _SettlementRow extends StatelessWidget {
  const _SettlementRow({
    required this.label,
    required this.amount,
    this.emphasize = false,
    this.highlightRemaining = false,
  });

  final String label;
  final double amount;
  final bool emphasize;
  final bool highlightRemaining;

  @override
  Widget build(BuildContext context) {
    final FutsalTextTheme textTheme = FutsalTheme.getTextTheme(context);
    final Color valueColor = highlightRemaining
        ? BookingsColors.status(BookingStatus.pending).$2
        : BookingsColors.ink;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppDimens.paddingX4),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              label,
              style: textTheme.bodyTextSmall?.copyWith(
                fontSize: 14,
                color: BookingsColors.muted,
                fontWeight: emphasize ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ),
          Text(
            _formatMoney(amount),
            style: textTheme.bodyTextSmall?.copyWith(
              fontSize: 14,
              color: valueColor,
              fontWeight: emphasize ? FontWeight.w700 : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ReceiptCard extends StatelessWidget {
  const _ReceiptCard({required this.booking, required this.totalToCollect});

  final BookingModel booking;
  final double totalToCollect;

  @override
  Widget build(BuildContext context) {
    final List<BookingExtraItemModel> items = booking.extraItems;
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: BookingsColors.surface,
        borderRadius: BorderRadius.circular(AppDimens.radiusX14),
        border: Border.all(color: BookingsColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _ReceiptSectionLabel(StringConstants.bookingPayment),
          const SizedBox(height: AppDimens.paddingX10),
          _ReceiptRow(
            label: StringConstants.subtotal,
            amount: booking.subtotal > 0
                ? booking.subtotal
                : booking.bookingTotal,
          ),
          if (booking.discountAmount > 0)
            _ReceiptRow(
              label: StringConstants.discount,
              amount: -booking.discountAmount,
            ),
          if (booking.taxAmount > 0)
            _ReceiptRow(label: StringConstants.tax, amount: booking.taxAmount),
          _ReceiptRow(
            label: StringConstants.bookingTotal,
            amount: booking.bookingTotal,
            emphasize: true,
          ),
          if (booking.effectivePaidAmount > 0)
            _ReceiptRow(
              label: StringConstants.alreadyPaid,
              amount: booking.effectivePaidAmount,
            ),
          _ReceiptRow(
            label: StringConstants.balanceDue,
            amount: booking.remainingBookingBalance,
            emphasize: true,
          ),

          if (items.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppDimens.paddingX4),
            const _ReceiptDivider(),
            const SizedBox(height: AppDimens.paddingX14),

            Row(
              children: <Widget>[
                Expanded(
                  child: _ReceiptSectionLabel(StringConstants.extraItems),
                ),
                Text(
                  StringConstants.itemCount(booking.extraItemsCount),
                  style: FutsalTheme.getTextTheme(
                    context,
                  ).bodyTextSmall?.copyWith(color: BookingsColors.muted),
                ),
              ],
            ),
            const SizedBox(height: AppDimens.paddingX10),
            for (final BookingExtraItemModel item in items)
              _ReceiptRow(
                label: item.name.isEmpty
                    ? StringConstants.productNumber(item.productId)
                    : item.name,
                subLabel: '${item.quantity} × ${_formatMoney(item.unitPrice)}',
                amount: item.totalAmount,
              ),
            _ReceiptRow(
              label: StringConstants.extraItemsTotal,
              amount: booking.extraItemsTotal,
              emphasize: true,
            ),
          ],

          const SizedBox(height: AppDimens.paddingX4),
          const _ReceiptDivider(),
          const SizedBox(height: AppDimens.paddingX14),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  StringConstants.totalToCollect,
                  style: FutsalTheme.getTextTheme(context).bodyTextMedium
                      ?.copyWith(
                        color: BookingsColors.ink,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
              Text(
                _formatMoney(totalToCollect),
                style: FutsalTheme.getTextTheme(context).bodyTextLarge
                    ?.copyWith(
                      color: BookingsColors.ink,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ReceiptSectionLabel extends StatelessWidget {
  const _ReceiptSectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: bookingsText(
        context,
        size: 14,
        color: BookingsColors.ink,
        weight: FontWeight.w700,
      ),
    );
  }
}

class _ReceiptDivider extends StatelessWidget {
  const _ReceiptDivider();

  @override
  Widget build(BuildContext context) {
    return Container(height: 1, color: BookingsColors.divider);
  }
}

class _ReceiptRow extends StatelessWidget {
  const _ReceiptRow({
    required this.label,
    required this.amount,
    this.subLabel,
    this.emphasize = false,
  });

  final String label;
  final double amount;
  final String? subLabel;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final FutsalTextTheme textTheme = FutsalTheme.getTextTheme(context);
    final Color labelColor = emphasize
        ? BookingsColors.ink
        : BookingsColors.muted;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimens.paddingX10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  label,
                  style: textTheme.bodyTextSmall?.copyWith(
                    fontSize: 14,
                    color: emphasize ? BookingsColors.ink : labelColor,
                    fontWeight: emphasize ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
                if (subLabel != null) ...<Widget>[
                  const SizedBox(height: AppDimens.paddingX2),
                  Text(
                    subLabel!,
                    style: textTheme.bodyMiniSubTitle?.copyWith(
                      fontSize: 12,
                      color: BookingsColors.muted,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppDimens.paddingX8),
          Text(
            _formatMoney(amount),
            style: textTheme.bodyTextSmall?.copyWith(
              fontSize: 14,
              color: BookingsColors.ink,
              fontWeight: emphasize ? FontWeight.w700 : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _CartProductTile extends StatelessWidget {
  const _CartProductTile({
    required this.product,
    required this.quantity,
    required this.calculatedAmount,
    required this.onChanged,
  });

  final ProductModel product;
  final int quantity;
  final double calculatedAmount;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final FutsalTextTheme textTheme = FutsalTheme.getTextTheme(context);
    final bool selected = quantity > 0;
    return DataCard(
      selected: selected,
      animate: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyTextSmall?.copyWith(
                    color: BookingsColors.ink,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${product.formattedPrice} ${StringConstants.each}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyTextSmall?.copyWith(
                    color: BookingsColors.muted,
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    height: 1.3,
                  ),
                ),
                // The line total appears only once there is one, so an
                // untouched card stays two quiet lines.
                if (selected) ...<Widget>[
                  const SizedBox(height: 3),
                  Text(
                    _formatMoney(calculatedAmount),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyTextSmall?.copyWith(
                      color: BookingsColors.green,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                      fontFeatures: const <FontFeature>[
                        FontFeature.tabularFigures(),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppDimens.paddingX12),
          _QuantityStepper(quantity: quantity, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _QuantityStepper extends StatelessWidget {
  const _QuantityStepper({required this.quantity, required this.onChanged});

  final int quantity;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final FutsalTextTheme textTheme = FutsalTheme.getTextTheme(context);
    if (quantity == 0) {
      return Material(
        color: LightColor.secondaryColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        child: InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: () => onChanged(1),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimens.paddingX12,
              vertical: AppDimens.paddingX8,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const Icon(
                  Icons.add_rounded,
                  size: AppDimens.sizeX16,
                  color: LightColor.secondaryColor,
                ),
                const SizedBox(width: AppDimens.paddingX4),
                Text(
                  StringConstants.add,
                  style: textTheme.bodyTextSmall?.copyWith(
                    color: LightColor.secondaryColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return Container(
      decoration: BoxDecoration(
        color: LightColor.secondaryColor.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: LightColor.secondaryColor.withValues(alpha: 0.35),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          _StepButton(
            icon: Icons.remove_rounded,
            onTap: () => onChanged(quantity - 1),
          ),
          Container(
            constraints: const BoxConstraints(minWidth: AppDimens.sizeX30),
            alignment: Alignment.center,
            child: Text(
              '$quantity',
              style: textTheme.bodyTextMedium?.copyWith(
                color: BookingsColors.ink,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          _StepButton(
            icon: Icons.add_rounded,
            onTap: () => onChanged(quantity + 1),
          ),
        ],
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: LightColor.secondaryColor,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          width: AppDimens.sizeX32,
          height: AppDimens.sizeX32,
          child: Icon(
            icon,
            size: AppDimens.sizeX18,
            color: LightColor.inverseTextColor,
          ),
        ),
      ),
    );
  }
}

class _CartLoading extends StatelessWidget {
  const _CartLoading();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: AppDimens.paddingX40),
      child: Center(
        child: SizedBox(
          width: AppDimens.sizeX30,
          height: AppDimens.sizeX30,
          child: CircularProgressIndicator(
            strokeWidth: 2.6,
            color: LightColor.secondaryColor,
          ),
        ),
      ),
    );
  }
}

class _CartMessage extends StatelessWidget {
  const _CartMessage({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.actionIcon,
    required this.onAction,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final String actionLabel;
  final IconData actionIcon;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final FutsalTextTheme textTheme = FutsalTheme.getTextTheme(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppDimens.paddingX30),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: AppDimens.sizeX56,
            height: AppDimens.sizeX56,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: AppDimens.sizeX28),
          ),
          const SizedBox(height: AppDimens.paddingX12),
          Text(
            title,
            style: textTheme.bodyTextMedium?.copyWith(
              color: BookingsColors.ink,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppDimens.paddingX4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: textTheme.bodyTextSmall?.copyWith(
              color: BookingsColors.muted,
            ),
          ),
          const SizedBox(height: AppDimens.paddingX20),
          CustomButton(
            text: actionLabel,
            icon: actionIcon,
            onPressed: onAction,
            backgroundColor: BookingsColors.greenFill,
            minHeight: AppDimens.sizeX48,
            borderRadius: 10,
            fontSize: 14,
          ),
        ],
      ),
    );
  }
}
