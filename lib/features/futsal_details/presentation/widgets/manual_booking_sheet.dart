import 'package:flutter/material.dart';
import 'package:hamro_futsal/core/date_time/app_date_format.dart';
import 'package:hamro_futsal/core/theme/app_colors.dart';
import 'package:hamro_futsal/core/utils/currency.dart';
import 'package:hamro_futsal/core/utils/dimens.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';
import 'package:hamro_futsal/core/widgets/custom_bottom_sheet.dart';
import 'package:hamro_futsal/core/widgets/custom_button.dart';
import 'package:hamro_futsal/core/widgets/custom_checkbox.dart';
import 'package:hamro_futsal/core/widgets/custom_dropdown_field.dart';
import 'package:hamro_futsal/core/widgets/custom_text_field.dart';
import 'package:hamro_futsal/features/bookings/data/model/manual_booking_details.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/booking_details_widgets.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/bookings_phone_style.dart';
import 'package:hamro_futsal/features/dashboard/presentation/widgets/home_header_style.dart';
import 'package:hamro_futsal/features/futsal_details/data/model/booking_draft.dart';
import 'package:hamro_futsal/features/vendor_operations/presentation/widgets/ops_payment_section.dart';

/// Books [details]; answers with what went wrong, or null once booked.
typedef ManualBookingSubmit =
    Future<String?> Function(ManualBookingDetails details);

/// The last step of a manual booking: what is being booked, and the payment
/// for all of it at once. True once booked.
Future<bool?> showManualBookingSheet(
  BuildContext context, {
  required BookingDraft draft,
  required ManualBookingDetails customer,
  required ManualBookingSubmit onSubmit,
}) => showAppBottomSheet<bool>(
  context: context,
  wrapWithCustomSheet: false,
  // Dragging would close it while the booking is on its way.
  enableDrag: false,
  builder: (_) => HomeHeaderTheme(
    child: _ManualBookingSheet(
      draft: draft,
      customer: customer,
      onSubmit: onSubmit,
    ),
  ),
);

class _ManualBookingSheet extends StatefulWidget {
  const _ManualBookingSheet({
    required this.draft,
    required this.customer,
    required this.onSubmit,
  });

  final BookingDraft draft;
  final ManualBookingDetails customer;
  final ManualBookingSubmit onSubmit;

  @override
  State<_ManualBookingSheet> createState() => _ManualBookingSheetState();
}

class _ManualBookingSheetState extends State<_ManualBookingSheet> {
  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final ManualPaymentLines _payments = ManualPaymentLines();
  final TextEditingController _note = TextEditingController(
    text: StringConstants.paidAtCounter,
  );

  /// Unticked: a free booking, created at NPR 0 with nothing to collect.
  bool _paymentEnabled = true;
  String _bookingStatus = 'confirmed';
  bool _busy = false;
  String? _error;

  /// Every date that will be booked, together.
  double get _price => widget.draft.subtotal;
  bool get _unpriced => _price <= 0;
  double get _total => _paymentEnabled ? _price : 0;
  double get _received => _paymentEnabled ? _payments.received : 0;

  @override
  void dispose() {
    _payments.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    if (_busy) return;
    FocusScope.of(context).unfocus();
    if (!(_form.currentState?.validate() ?? false)) return;
    // The field checks what it was last drawn with; this, what is sent.
    final String? problem = _paymentEnabled ? _payments.problem(_price) : null;
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final String? error = await widget.onSubmit(
      widget.customer.withPayment(
        // Free: priced at 0. Otherwise the server prices the slots.
        totalAmount: _paymentEnabled ? null : 0,
        method: _payments.primaryMethod,
        status: _paymentEnabled
            ? _payments.planFor(_price, unpriced: _unpriced).apiStatus
            : 'pending',
        amounts: <String, double>{
          if (_paymentEnabled)
            for (final line in _payments.paidLines) line.method: line.amount,
        },
        bookingStatus: _bookingStatus,
        note: _note.text.trim(),
      ),
    );
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _busy = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_busy,
      child: CustomBottomSheet(
        backgroundColor: BookingsColors.page,
        padding: const EdgeInsets.only(top: AppDimens.paddingX12),
        useSafeArea: false,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.85,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _header(context),
              Flexible(
                child: SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(
                    BookingDetailsSpacing.page,
                    AppDimens.paddingX8,
                    BookingDetailsSpacing.page,
                    BookingDetailsSpacing.page,
                  ),
                  child: AbsorbPointer(
                    absorbing: _busy,
                    child: Form(key: _form, child: _fields(context)),
                  ),
                ),
              ),
              _footer(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: BookingDetailsSpacing.page, right: 8),
    child: Row(
      children: <Widget>[
        Expanded(
          child: Text(
            StringConstants.bookingDetailsSentenceCase,
            style: bookingsText(
              context,
              size: 18,
              color: BookingsColors.ink,
              weight: FontWeight.w700,
            ),
          ),
        ),
        IconButton(
          tooltip: StringConstants.close,
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
          icon: Icon(
            Icons.close_rounded,
            size: 22,
            color: BookingsColors.muted,
          ),
        ),
      ],
    ),
  );

  Widget _fields(BuildContext context) {
    const SizedBox gap = SizedBox(height: AppDimens.paddingX16);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        _Summary(draft: widget.draft, customer: widget.customer),
        const SizedBox(height: BookingDetailsSpacing.sectionGap),
        BookingSectionHeader(title: StringConstants.payment),
        const SizedBox(height: BookingDetailsSpacing.headerGap),
        BookingDetailCard(
          padding: const EdgeInsets.fromLTRB(17, 21, 17, 17),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              CustomCheckbox(
                key: const Key('manual-booking-enable-payment'),
                value: _paymentEnabled,
                onChanged: (bool? v) =>
                    setState(() => _paymentEnabled = v ?? true),
                activeColor: LightColor.secondaryColor,
                checkColor: LightColor.inverseTextColor,
                isExpanded: true,
                spacing: AppDimens.sizeX12,
                labelWidget: Text(
                  StringConstants.advancedPayment,
                  style: bookingsText(
                    context,
                    size: 14,
                    color: BookingsColors.ink,
                    weight: FontWeight.w600,
                  ),
                ),
              ),
              if (_paymentEnabled) ...<Widget>[
                gap,
                ManualPaymentSection(
                  payments: _payments,
                  total: _price,
                  unpriced: _unpriced,
                  onChanged: () => setState(() {}),
                ),
              ],
              gap,
              CustomDropdownField<String>(
                labelText: StringConstants.bookingStatus,
                icon: Icons.event_available_outlined,
                initialValue: _bookingStatus,
                isRequired: true,
                items: <DropdownMenuItem<String>>[
                  for (final (String value, String label) in <(String, String)>[
                    ('confirmed', StringConstants.confirmed),
                    ('pending', StringConstants.pending),
                  ])
                    DropdownMenuItem<String>(value: value, child: Text(label)),
                ],
                onChanged: (String? v) {
                  if (v != null) setState(() => _bookingStatus = v);
                },
              ),
              gap,
              CustomTextField(
                labelText: StringConstants.paymentNote,
                hintText: StringConstants.addPaymentRemark,
                controller: _note,
                icon: Icons.notes_rounded,
                maxLines: 2,
                isRequired: false,
                textCapitalization: TextCapitalization.sentences,
                ensureVisibleOnFocus: true,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppDimens.paddingX12),
        PaymentMoneyBox(
          rows: <(String, String, bool)>[
            (
              // How many dates the total is for, when more than one.
              widget.draft.sessions > 1
                  ? '${StringConstants.total} · '
                        '${StringConstants.sessionsCount(widget.draft.sessions)}'
                  : StringConstants.total,
              Money.npr(_total),
              false,
            ),
            (StringConstants.received, Money.npr(_received), false),
            (
              StringConstants.remaining,
              Money.npr((_total - _received).clamp(0, double.infinity)),
              true,
            ),
          ],
        ),
      ],
    );
  }

  Widget _footer(BuildContext context) => Container(
    padding: EdgeInsets.fromLTRB(
      BookingDetailsSpacing.page,
      AppDimens.paddingX12,
      BookingDetailsSpacing.page,
      AppDimens.paddingX12 + MediaQuery.paddingOf(context).bottom,
    ),
    decoration: BoxDecoration(
      color: BookingsColors.surface,
      border: Border(top: BorderSide(color: BookingsColors.cardBorder)),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        // Here, not in a snack bar: that would show behind the sheet.
        if (_error case final String error) ...<Widget>[
          Semantics(
            liveRegion: true,
            child: Text(
              error,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: bookingsText(
                context,
                size: 13,
                color: LightColor.redColor,
                weight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: AppDimens.paddingX10),
        ],
        // The same height while it is busy.
        SizedBox(
          height: 48,
          child: CustomButton(
            key: const Key('manual-booking-confirm'),
            text: _busy
                ? StringConstants.confirmingEllipsis
                : StringConstants.confirmBooking,
            isLoading: _busy,
            backgroundColor: BookingsColors.greenFill,
            minHeight: 48,
            borderRadius: 10,
            fontSize: 14,
            onPressed: _confirm,
          ),
        ),
      ],
    ),
  );
}

/// The court, when, and who for.
class _Summary extends StatelessWidget {
  const _Summary({required this.draft, required this.customer});

  final BookingDraft draft;
  final ManualBookingDetails customer;

  @override
  Widget build(BuildContext context) {
    final List<DateTime> dates = draft.sessionDates;
    final TextStyle detail = bookingsText(
      context,
      size: 14,
      color: BookingsColors.muted,
    );
    return BookingDetailCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            draft.courtName,
            style: bookingsText(
              context,
              size: 16,
              color: BookingsColors.ink,
              weight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppDimens.paddingX4),
          Text(
            dates.length > 1
                ? StringConstants.sessionsDateRange(
                    dates.length,
                    AppDateFormat.date(dates.first),
                    AppDateFormat.date(dates.last),
                  )
                : AppDateFormat.date(draft.selectedDate),
            style: detail,
          ),
          const SizedBox(height: AppDimens.paddingX2),
          Text(draft.displayTimeRange, style: detail),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Divider(
              height: 1,
              thickness: 1,
              color: BookingsColors.divider,
            ),
          ),
          Text(
            customer.customerName,
            style: bookingsText(
              context,
              size: 15,
              color: BookingsColors.ink,
              weight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: AppDimens.paddingX2),
          Text(customer.customerPhone, style: detail),
        ],
      ),
    );
  }
}
