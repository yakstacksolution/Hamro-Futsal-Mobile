import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hamro_futsal/core/api/api_client/result.dart';
import 'package:hamro_futsal/core/api/client.dart';
import 'package:hamro_futsal/core/helper/exception_helper.dart';
import 'package:hamro_futsal/core/helper/response_helper.dart';
import 'package:hamro_futsal/core/theme/app_colors.dart';
import 'package:hamro_futsal/core/theme/futsal_theme.dart';
import 'package:hamro_futsal/core/utils/currency.dart';
import 'package:hamro_futsal/core/utils/date_format.dart';
import 'package:hamro_futsal/core/utils/dimens.dart';
import 'package:hamro_futsal/core/utils/kathmandu_time.dart';
import 'package:hamro_futsal/core/widgets/custom_button.dart';
import 'package:hamro_futsal/core/widgets/custom_dropdown_field.dart';
import 'package:hamro_futsal/core/widgets/custom_text_field.dart';
import 'package:hamro_futsal/features/bookings/data/model/candidate_model.dart';
import 'package:hamro_futsal/features/vendor_operations/data/manual_group_booking_service.dart';
import 'package:hamro_futsal/features/vendor_operations/domain/ops_models.dart';
import 'package:hamro_futsal/features/vendor_operations/presentation/bloc/vendor_ops_bloc.dart';
import 'package:hamro_futsal/features/vendor_operations/presentation/widgets/ops_payment_section.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';

enum _Step { selection, details, review, result }

class OpsBookingPanel extends StatefulWidget {
  const OpsBookingPanel({
    super.key,
    required this.onClose,
    this.service,
    this.scrollController,
    this.inSheet = false,
  });

  final VoidCallback onClose;
  final ManualGroupBookingService? service;
  final ScrollController? scrollController;

  final bool inSheet;

  @override
  State<OpsBookingPanel> createState() => _OpsBookingPanelState();
}

class _OpsBookingPanelState extends State<OpsBookingPanel> {
  static const int _candidatePageSize = 20;

  late final ManualGroupBookingService _service =
      widget.service ?? ManualGroupBookingService();

  final GlobalKey<FormState> _form = GlobalKey<FormState>();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _name = TextEditingController();

  final TextEditingController _note = TextEditingController();

  final ManualPaymentLines _paymentLines = ManualPaymentLines();
  List<PaymentLineField> get _payments => _paymentLines.lines;

  _Step _step = _Step.selection;
  OpsBookingStatus _bookingStatus = OpsBookingStatus.confirmed;

  bool _busy = false;
  String? _error;
  List<CandidateModel> _candidates = const <CandidateModel>[];
  Timer? _candidateSearchDebounce;
  String _candidateSearch = '';
  int _candidatePage = 1;
  bool _candidatesLoading = false;
  bool _candidatesLoadingMore = false;
  bool _candidateHasMore = false;
  String? _candidateError;
  bool _showCandidatePicker = false;
  bool _applyingCandidate = false;

  bool _closing = false;

  String? _conflictKey;
  List<OpsRangeTicket> _tickets = const <OpsRangeTicket>[];
  bool _acceptedRevisedPrices = false;
  Timer? _holdTicker;

  @override
  void initState() {
    super.initState();
    _loadCandidates();
  }

  @override
  void dispose() {
    _candidateSearchDebounce?.cancel();
    _holdTicker?.cancel();
    // Holds not turned into bookings are given back straight away rather
    // than left to expire — unless a booking is being created from them.
    if (_step == _Step.review && !_busy) {
      unawaited(_service.release(_tickets));
    }
    _phone.dispose();
    _name.dispose();
    _note.dispose();
    _paymentLines.dispose();
    super.dispose();
  }

  void _onCandidateSearchChanged(String value) {
    if (_applyingCandidate) return;
    setState(() => _showCandidatePicker = true);
    _candidateSearchDebounce?.cancel();
    _candidateSearchDebounce = Timer(const Duration(milliseconds: 350), () {
      final String search = _candidateQuery;
      if (search == _candidateSearch && _candidates.isNotEmpty) return;
      _loadCandidates(search: search);
    });
  }

  String get _candidateQuery {
    final String name = _name.text.trim();
    if (name.isNotEmpty) return name;
    return _phone.text.trim();
  }

  Future<void> _loadCandidates({String? search, bool loadMore = false}) async {
    final int page = loadMore ? _candidatePage + 1 : 1;
    final String querySearch = search ?? _candidateSearch;
    if (loadMore && (!_candidateHasMore || _candidatesLoadingMore)) return;
    setState(() {
      if (loadMore) {
        _candidatesLoadingMore = true;
      } else {
        _candidatesLoading = true;
        _candidateError = null;
      }
    });

    final Result response = await Client.instance()
        .getAuthManager()
        .getCandidates(
          query: <String, dynamic>{
            'page': page,
            'per_page': _candidatePageSize,
            if (querySearch.isNotEmpty) 'search': querySearch,
          },
        );
    if (!mounted) return;
    if (response.isError()) {
      final AppException error = ResponseHelper.error(response);
      setState(() {
        _candidatesLoading = false;
        _candidatesLoadingMore = false;
        _candidateError = error.errorMessage;
      });
      return;
    }

    try {
      final CandidatePage result = CandidatePage.fromResponse(
        response.getValue(),
      );
      setState(() {
        _candidateSearch = querySearch;
        _candidatePage = result.currentPage;
        _candidateHasMore = result.hasMorePages;
        _candidates = loadMore
            ? _mergeCandidates(_candidates, result.items)
            : result.items;
        _candidatesLoading = false;
        _candidatesLoadingMore = false;
        _candidateError = null;
      });
    } catch (_) {
      setState(() {
        _candidatesLoading = false;
        _candidatesLoadingMore = false;
        _candidateError = StringConstants.couldNotReadCandidates;
      });
    }
  }

  List<CandidateModel> _mergeCandidates(
    List<CandidateModel> existing,
    List<CandidateModel> incoming,
  ) {
    final Map<String, CandidateModel> keyed = <String, CandidateModel>{
      for (final CandidateModel item in existing) _candidateKey(item): item,
      for (final CandidateModel item in incoming) _candidateKey(item): item,
    };
    return keyed.values.toList(growable: false);
  }

  String _candidateKey(CandidateModel candidate) {
    if (candidate.id > 0) return 'id:${candidate.id}';
    return '${candidate.name}|${candidate.phone}';
  }

  void _selectCandidate(CandidateModel candidate) {
    _applyingCandidate = true;
    _name.text = candidate.name;
    _phone.text = candidate.phone;
    _applyingCandidate = false;
    setState(() => _showCandidatePicker = false);
    FocusScope.of(context).unfocus();
  }

  // ───────────────────────────── Totals ─────────────────────────────

  double _estimateTotal(List<OpsBookingRange> ranges) => ranges.fold<double>(
    0,
    (double sum, OpsBookingRange r) => sum + (r.estimate ?? 0),
  );

  bool _hasUnpriced(List<OpsBookingRange> ranges) =>
      ranges.any((OpsBookingRange r) => r.estimate == null);

  double get _payable => _tickets.isEmpty
      ? 0
      : _tickets.fold<double>(
          0,
          (double sum, OpsRangeTicket t) => sum + (t.effectiveTotal ?? 0),
        );

  double get _received => _paymentLines.received;

  OpsPaymentPlan _planFor(double total, {bool unpriced = false}) =>
      _paymentLines.planFor(total, unpriced: unpriced);

  OpsPayment get _payment => OpsPayment(
    lines: _paymentLines.paidLines,
    bookingStatus: _bookingStatus,
    note: _note.text.trim().isEmpty ? null : _note.text.trim(),
  );

  String get _methodsLabel => _paymentLines.methodsLabel;

  static String _methodLabel(String method) =>
      ManualPaymentLines.methodLabel(method);

  // ───────────────────────────── Actions ─────────────────────────────  // ───────────────────────────── Actions ─────────────────────────────

  Future<void> _review(List<OpsBookingRange> ranges) async {
    if (!(_form.currentState?.validate() ?? false)) return;
    setState(() {
      _busy = true;
      _error = null;
      _conflictKey = null;
    });
    final OpsPrepareOutcome outcome = await _service.prepare(ranges);
    if (!mounted) {
      unawaited(_service.release(outcome.tickets));
      return;
    }
    if (outcome.isConflict) {
      setState(() {
        _busy = false;
        _step = _Step.selection;
        final OpsBookingRange? conflict = outcome.conflict;
        _conflictKey = conflict?.key;
        _error = conflict == null
            ? StringConstants.nothingWasBookedReason(outcome.message)
            : StringConstants.slotConflictNothingBooked(
                conflict.courtName,
                formatMinuteOfDay(conflict.start),
                formatMinuteOfDay(conflict.end),
                outcome.message,
              );
      });
      context.read<VendorOpsBloc>().add(const VendorOpsRefreshed(silent: true));
      return;
    }
    setState(() {
      _busy = false;
      _tickets = outcome.tickets;
      _acceptedRevisedPrices = false;
      _step = _Step.review;
    });
    _holdTicker?.cancel();
    _holdTicker = Timer.periodic(
      const Duration(seconds: 1),
      (_) => mounted ? setState(() {}) : null,
    );
  }

  Future<void> _backToDetails() async {
    _holdTicker?.cancel();
    final List<OpsRangeTicket> held = _tickets;
    setState(() {
      _tickets = const <OpsRangeTicket>[];
      _step = _Step.details;
      _error = null;
    });
    await _service.release(held);
  }

  String? _paymentProblem(double payable) {
    return _paymentLines.problem(payable);
  }

  Future<void> _confirm() async {
    if (_busy) return; // A second tap while confirming does nothing.
    final double payable = _payable;
    final String? problem = _paymentProblem(payable);
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final List<OpsRangeTicket> result = await _service.confirm(
      tickets: _tickets,
      customer: OpsCustomer(name: _name.text.trim(), phone: _phone.text.trim()),
      payment: _payment,
    );
    if (!mounted) return;
    final bool allCreated = result.every((OpsRangeTicket t) => t.isCreated);
    final VendorOpsBloc bloc = context.read<VendorOpsBloc>();
    setState(() {
      _busy = false;
      if (allCreated) {
        _tickets = result;
        _holdTicker?.cancel();
        _step = _Step.result;
      } else {
        // All or nothing: one message for the whole booking, not one per
        // slot. The slots stay held, so confirming again is safe.
        final String? reason = result
            .map((OpsRangeTicket t) => t.error)
            .whereType<String>()
            .firstOrNull;
        _tickets = <OpsRangeTicket>[
          for (final OpsRangeTicket t in result) t.copyWith(clearError: true),
        ];
        _error = StringConstants.nothingBookedSlotsStillHeld(reason);
      }
    });
    if (allCreated) {
      bloc
        ..add(const VendorOpsSelectionCleared())
        ..add(const VendorOpsRefreshed(silent: true));
    } else {
      // Keep only what still needs booking in the selection.
      final Set<String> done = <String>{
        for (final OpsRangeTicket t in result.where((t) => t.isCreated))
          for (final OpsSelectionItem i in t.range.items) i.key,
      };
      if (done.isNotEmpty) {
        bloc
          ..add(VendorOpsSelectionRemoved(done))
          ..add(const VendorOpsRefreshed(silent: true));
      }
    }
  }

  bool get _holdingSlots =>
      _step == _Step.review && _tickets.any((OpsRangeTicket t) => !t.isCreated);

  Future<bool> _requestClose() async {
    if (_busy || _closing) return false;
    if (_holdingSlots) {
      final int held = _tickets
          .where((OpsRangeTicket t) => !t.isCreated)
          .length;
      final bool? release = await showDialog<bool>(
        context: context,
        builder: (BuildContext context) => AlertDialog(
          title: Text(StringConstants.releaseHeldSlotsTitle),
          content: Text(
            held == 1
                ? StringConstants.releaseOneHeldSlotMessage
                : StringConstants.releaseHeldSlotsMessage(held),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(StringConstants.keepReviewing),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: TextButton.styleFrom(foregroundColor: LightColor.redColor),
              child: Text(StringConstants.releaseAndClose),
            ),
          ],
        ),
      );
      if (release != true || !mounted || _busy || _closing) return false;
    }
    _closing = true;
    widget.onClose();
    return true;
  }

  Future<void> _clearAll(int count) async {
    final VendorOpsBloc bloc = context.read<VendorOpsBloc>();
    if (count > 1) {
      final bool? clear = await showDialog<bool>(
        context: context,
        builder: (BuildContext context) => AlertDialog(
          title: Text(StringConstants.removeAllSlotsTitle(count)),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(StringConstants.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: TextButton.styleFrom(foregroundColor: LightColor.redColor),
              child: Text(StringConstants.removeAll),
            ),
          ],
        ),
      );
      if (clear != true || !mounted) return;
    }
    setState(() => _conflictKey = null);
    bloc.add(const VendorOpsSelectionCleared());
  }

  void _startOver() {
    _phone.clear();
    _name.clear();
    _note.clear();
    setState(() {
      _paymentLines.reset();
      _tickets = const <OpsRangeTicket>[];
      _bookingStatus = OpsBookingStatus.confirmed;
      _step = _Step.selection;
      _error = null;
    });
  }

  // ───────────────────────────── Build ─────────────────────────────

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<VendorOpsBloc, VendorOpsState>(
      buildWhen: (VendorOpsState a, VendorOpsState b) =>
          a.selection != b.selection || a.date != b.date,
      builder: (BuildContext context, VendorOpsState state) {
        final List<OpsBookingRange> ranges = state.ranges;
        // System back and a tap outside the sheet go through here: never
        // while booking, and only after asking while slots are held.
        return PopScope<Object?>(
          canPop: !_busy && !_holdingSlots,
          onPopInvokedWithResult: (bool didPop, _) {
            if (!didPop) unawaited(_requestClose());
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _header(context, state),
              if (_error != null) _ErrorBanner(message: _error!),
              Expanded(
                child: SingleChildScrollView(
                  controller: widget.scrollController,
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
                  // Its own layer: a scroll then only moves the painted form
                  // instead of repainting every field on every frame.
                  child: RepaintBoundary(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 180),
                      child: KeyedSubtree(
                        key: ValueKey<_Step>(_step),
                        child: switch (_step) {
                          _Step.selection => _selection(context, state, ranges),
                          _Step.details => _details(context, ranges),
                          _Step.review => _reviewView(context),
                          _Step.result => _resultView(context),
                        },
                      ),
                    ),
                  ),
                ),
              ),
              // The footer reads the keyboard inset; a Builder keeps that
              // dependency on the footer alone, so the keyboard opening or
              // closing (a scroll dismisses it) no longer rebuilds the form.
              Builder(
                builder: (BuildContext context) =>
                    _footer(context, state, ranges),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _header(BuildContext context, VendorOpsState state) {
    final textTheme = FutsalTheme.getTextTheme(context);
    final Map<_Step, String> titles = <_Step, String>{
      _Step.selection: StringConstants.manualBookingSentence,
      _Step.details: StringConstants.customerAndPayment,
      _Step.review: StringConstants.reviewBooking,
      _Step.result: StringConstants.bookingConfirmed,
    };
    final int slots = state.selection.length;
    final int courts = state.selection.values
        .map((OpsSelectionItem i) => i.courtId)
        .toSet()
        .length;
    final String? subtitle = switch (_step) {
      _Step.result => null,
      _ when slots == 0 => StringConstants.pickFreeSlotsOnBoard,
      _ => StringConstants.slotsAndCourtsCount(slots, courts),
    };
    final bool canGoBack = _step == _Step.details || _step == _Step.review;
    return Container(
      padding: EdgeInsets.fromLTRB(8, widget.inSheet ? 12 : 8, 8, 10),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: LightColor.dividerColor)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              if (canGoBack)
                // The app's back button, as in [CustomAppBar].
                IconButton(
                  tooltip: StringConstants.back,
                  visualDensity: VisualDensity.compact,
                  onPressed: _busy
                      ? null
                      : () => _step == _Step.review
                            ? _backToDetails()
                            : setState(() => _step = _Step.selection),
                  icon: Icon(
                    Icons.arrow_back_ios_new_rounded,
                    size: 18,
                    color: LightColor.primaryTextColor,
                  ),
                )
              else
                const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      titles[_step]!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyTextLarge?.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: LightColor.primaryTextColor,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: LightColor.secondaryTextColor,
                        ),
                      ),
                  ],
                ),
              ),
              IconButton(
                tooltip: StringConstants.closePanel,
                visualDensity: VisualDensity.compact,
                onPressed: _busy ? null : _requestClose,
                icon: Icon(
                  Icons.close_rounded,
                  size: 20,
                  color: LightColor.primaryTextColor,
                ),
              ),
            ],
          ),
          if (_step != _Step.result)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: _Stepper(step: _step.index),
            ),
        ],
      ),
    );
  }

  Widget _selection(
    BuildContext context,
    VendorOpsState state,
    List<OpsBookingRange> ranges,
  ) {
    final VendorOpsBloc bloc = context.read<VendorOpsBloc>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (!state.isToday)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: OutlinedButton.icon(
              onPressed: () =>
                  bloc.add(VendorOpsDateChanged(KathmanduClock.today())),
              style: OutlinedButton.styleFrom(
                foregroundColor: LightColor.brandTextColor,
                minimumSize: const Size.fromHeight(42),
              ),
              icon: const Icon(Icons.today_rounded, size: 18),
              label: Text(StringConstants.bookForToday),
            ),
          ),
        if (ranges.isEmpty)
          const _EmptySelection()
        else
          ..._groupedRanges(context, ranges),
      ],
    );
  }

  List<Widget> _groupedRanges(
    BuildContext context,
    List<OpsBookingRange> ranges,
  ) {
    final VendorOpsBloc bloc = context.read<VendorOpsBloc>();
    // Insertion-ordered, so the board's order is kept.
    final Map<int, (String, Map<int, List<OpsBookingRange>>)> venues =
        <int, (String, Map<int, List<OpsBookingRange>>)>{};
    for (final OpsBookingRange r in ranges) {
      final (String, Map<int, List<OpsBookingRange>>) venue = venues
          .putIfAbsent(
            r.venueId,
            () => (r.venueName, <int, List<OpsBookingRange>>{}),
          );
      venue.$2.putIfAbsent(r.courtId, () => <OpsBookingRange>[]).add(r);
    }

    final List<Widget> out = <Widget>[];
    for (final (String venueName, Map<int, List<OpsBookingRange>> courts)
        in venues.values) {
      out.add(
        Padding(
          padding: EdgeInsets.only(top: out.isEmpty ? 0 : 8, bottom: 8),
          child: Row(
            children: <Widget>[
              Icon(
                Icons.stadium_rounded,
                size: 15,
                color: LightColor.brandTextColor,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  venueName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: LightColor.primaryTextColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
      for (final List<OpsBookingRange> courtRanges in courts.values) {
        out.add(
          _CourtGroup(
            ranges: courtRanges,
            conflictKey: _conflictKey,
            onRemove: (OpsBookingRange r, OpsSelectionItem item) {
              if (_conflictKey == r.key) setState(() => _conflictKey = null);
              bloc.add(VendorOpsSelectionRemoved(<String>{item.key}));
            },
          ),
        );
      }
    }
    return out;
  }

  Widget _details(BuildContext context, List<OpsBookingRange> ranges) {
    final double estimate = _estimateTotal(ranges);
    final bool unpriced = _hasUnpriced(ranges);
    final double received = _received;
    const SizedBox gap = SizedBox(height: AppDimens.paddingX16);
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _SectionLabel(StringConstants.customer),
          const SizedBox(height: AppDimens.paddingX6),
          AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                CustomTextField(
                  controller: _name,
                  labelText: StringConstants.customerName,
                  hintText: StringConstants.fullNameSentenceCase,
                  icon: Icons.person_rounded,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  autofillHints: const <String>[AutofillHints.name],
                  onChanged: _onCandidateSearchChanged,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  ensureVisibleOnFocus: true,
                  validator: (String? v) => (v?.trim().isEmpty ?? true)
                      ? StringConstants.enterCustomerName
                      : null,
                ),
                gap,
                CustomTextField(
                  controller: _phone,
                  labelText: StringConstants.phoneNumberSentenceCase,
                  hintText: StringConstants.text98xxxxxxxx,
                  icon: Icons.phone_rounded,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  autofillHints: const <String>[AutofillHints.telephoneNumber],
                  onChanged: _onCandidateSearchChanged,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  ensureVisibleOnFocus: true,
                  inputFormatters: <TextInputFormatter>[
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9+]')),
                    LengthLimitingTextInputFormatter(15),
                  ],
                  validator: (String? v) {
                    final String t = v?.trim() ?? '';
                    if (t.isEmpty) return StringConstants.enterCustomerPhone;
                    final String digits = t.replaceAll('+', '');
                    if (digits.length < 7) {
                      return StringConstants.enterValidPhoneNumber;
                    }
                    return null;
                  },
                ),
                _candidatePicker(context),
              ],
            ),
          ),
          const SizedBox(height: AppDimens.paddingX20),
          _SectionLabel(StringConstants.payment),
          const SizedBox(height: AppDimens.paddingX6),
          ManualPaymentSection(
            payments: _paymentLines,
            total: estimate,
            unpriced: unpriced,
            onChanged: () => setState(() {}),
          ),
          gap,
          CustomDropdownField<OpsBookingStatus>(
            key: const Key('ops-booking-status'),
            labelText: StringConstants.bookingStatus,
            icon: Icons.event_available_outlined,
            initialValue: _bookingStatus,
            isRequired: true,
            items: <DropdownMenuItem<OpsBookingStatus>>[
              for (final OpsBookingStatus b in OpsBookingStatus.values)
                DropdownMenuItem<OpsBookingStatus>(
                  value: b,
                  child: Text(b.label),
                ),
            ],
            onChanged: (OpsBookingStatus? v) {
              if (v != null) setState(() => _bookingStatus = v);
            },
          ),
          gap,
          CustomTextField(
            controller: _note,
            labelText: StringConstants.paymentNote,
            hintText: StringConstants.addPaymentRemark,
            isRequired: false,
            icon: Icons.notes_rounded,
            textCapitalization: TextCapitalization.sentences,
            ensureVisibleOnFocus: true,
            minLines: 1,
            maxLines: 3,
          ),
          const SizedBox(height: AppDimens.paddingX16),
          PaymentMoneyBox(
            rows: <(String, String, bool)>[
              (
                unpriced
                    ? StringConstants.subtotalEstimateFrom
                    : StringConstants.subtotalEstimate,
                Money.npr(estimate),
                false,
              ),
              (StringConstants.received, Money.npr(received), false),
              (
                StringConstants.remaining,
                Money.npr((estimate - received).clamp(0, double.infinity)),
                true,
              ),
            ],
            footnote: StringConstants.finalPricesFromServerFootnote,
          ),
        ],
      ),
    );
  }

  Widget _candidatePicker(BuildContext context) {
    if (!_showCandidatePicker) return const SizedBox.shrink();
    final textTheme = FutsalTheme.getTextTheme(context);
    return Padding(
      padding: const EdgeInsets.only(top: AppDimens.paddingX10),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: LightColor.cardColor,
          borderRadius: BorderRadius.circular(AppDimens.radiusX12),
          border: Border.all(
            color: _candidateError == null
                ? LightColor.dividerColor
                : LightColor.redColor.withValues(alpha: 0.7),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimens.paddingX12,
                AppDimens.paddingX10,
                AppDimens.paddingX8,
                AppDimens.paddingX6,
              ),
              child: Row(
                children: <Widget>[
                  Icon(
                    Icons.person_search_rounded,
                    size: AppDimens.sizeX18,
                    color: LightColor.brandTextColor,
                  ),
                  const SizedBox(width: AppDimens.paddingX8),
                  Expanded(
                    child: Text(
                      StringConstants.existingCandidates,
                      style: textTheme.bodyTextSmall?.copyWith(
                        color: LightColor.primaryTextColor,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: StringConstants.hideCandidates,
                    onPressed: () =>
                        setState(() => _showCandidatePicker = false),
                    icon: Icon(
                      Icons.close_rounded,
                      size: AppDimens.sizeX18,
                      color: LightColor.secondaryTextColor,
                    ),
                  ),
                ],
              ),
            ),
            if (_candidatesLoading)
              const Padding(
                padding: EdgeInsets.all(AppDimens.paddingX14),
                child: Center(
                  child: SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              )
            else if (_candidateError != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppDimens.paddingX12,
                  AppDimens.paddingX4,
                  AppDimens.paddingX12,
                  AppDimens.paddingX12,
                ),
                child: Text(
                  _candidateError!,
                  style: textTheme.bodyTextSmall?.copyWith(
                    color: LightColor.redColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              )
            else if (_candidates.isEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppDimens.paddingX12,
                  AppDimens.paddingX4,
                  AppDimens.paddingX12,
                  AppDimens.paddingX12,
                ),
                child: Text(
                  StringConstants.noMatchingCandidate,
                  style: textTheme.bodyTextSmall?.copyWith(
                    color: LightColor.secondaryTextColor,
                    height: 1.3,
                  ),
                ),
              )
            else
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 260),
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  itemCount: _candidates.length + (_candidateHasMore ? 1 : 0),
                  separatorBuilder: (_, __) =>
                      Divider(height: 1, color: LightColor.dividerColor),
                  itemBuilder: (BuildContext context, int index) {
                    if (index >= _candidates.length) {
                      return TextButton.icon(
                        onPressed: _candidatesLoadingMore
                            ? null
                            : () => _loadCandidates(loadMore: true),
                        style: TextButton.styleFrom(
                          foregroundColor: LightColor.brandTextColor,
                        ),
                        icon: _candidatesLoadingMore
                            ? const SizedBox.square(
                                dimension: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.expand_more_rounded),
                        label: Text(StringConstants.loadMoreCandidates),
                      );
                    }
                    final CandidateModel candidate = _candidates[index];
                    return ListTile(
                      dense: true,
                      leading: CircleAvatar(
                        radius: 17,
                        backgroundColor: LightColor.secondaryLight,
                        child: Icon(
                          Icons.person_rounded,
                          size: AppDimens.sizeX18,
                          color: LightColor.brandTextColor,
                        ),
                      ),
                      title: Text(
                        candidate.name.isEmpty
                            ? StringConstants.unnamedCustomer
                            : candidate.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyTextSmall?.copyWith(
                          color: LightColor.primaryTextColor,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      subtitle: candidate.phone.isEmpty
                          ? null
                          : Text(
                              candidate.phone,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodyTextSmall?.copyWith(
                                color: LightColor.secondaryTextColor,
                              ),
                            ),
                      onTap: () => _selectCandidate(candidate),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _reviewView(BuildContext context) {
    final DateTime? expiry = _tickets
        .map((OpsRangeTicket t) => t.holdExpiresAt)
        .whereType<DateTime>()
        .fold<DateTime?>(
          null,
          (DateTime? min, DateTime e) =>
              min == null || e.isBefore(min) ? e : min,
        );
    final bool anyChanged = _tickets.any((OpsRangeTicket t) => t.priceChanged);
    final double payable = _payable;
    final double received = _received;
    final List<PaymentLineField> paid = <PaymentLineField>[
      for (final PaymentLineField p in _payments)
        if (p.value > 0) p,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (expiry != null) _HoldCountdown(expiresAt: expiry),
        _SectionLabel(StringConstants.slots),
        for (final OpsRangeTicket t in _tickets) _TicketLine(ticket: t),
        if (anyChanged) ...<Widget>[
          const SizedBox(height: 8),
          // Material, not a coloured box: the tile paints its ink on the
          // nearest Material, and a coloured box in between would hide it.
          Material(
            color: LightColor.warningLightColor,
            borderRadius: BorderRadius.circular(10),
            clipBehavior: Clip.antiAlias,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: CheckboxListTile(
                value: _acceptedRevisedPrices,
                onChanged: (bool? v) =>
                    setState(() => _acceptedRevisedPrices = v ?? false),
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: LightColor.warningColor,
                title: Text(
                  StringConstants.reviewedRevisedPrices,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: LightColor.onWarningLightColor,
                  ),
                ),
              ),
            ),
          ),
        ],
        const SizedBox(height: 14),
        _SectionLabel(StringConstants.customer),
        _InfoCard(
          lines: <(IconData, String, bool)>[
            (Icons.person_rounded, _name.text.trim(), true),
            (Icons.phone_rounded, _phone.text.trim(), false),
          ],
        ),
        const SizedBox(height: 14),
        _SectionLabel(StringConstants.payment),
        _InfoCard(
          lines: <(IconData, String, bool)>[
            (
              Icons.account_balance_wallet_outlined,
              StringConstants.paymentMethodLine(_methodsLabel),
              false,
            ),
            (
              Icons.verified_outlined,
              StringConstants.paymentStatusLine(_planFor(payable).label),
              false,
            ),
            (
              Icons.event_available_outlined,
              StringConstants.bookingStatusLine(_bookingStatus.label),
              false,
            ),
            if (_note.text.trim().isNotEmpty)
              (Icons.notes_rounded, _note.text.trim(), false),
          ],
        ),
        const SizedBox(height: 14),
        PaymentMoneyBox(
          rows: <(String, String, bool)>[
            (StringConstants.payable, Money.npr(payable), true),
            if (paid.isEmpty)
              (StringConstants.receivedNow, Money.npr(0), false)
            else
              for (final PaymentLineField p in paid)
                (
                  StringConstants.receivedNowBy(_methodLabel(p.method)),
                  Money.npr(p.value),
                  false,
                ),
            (
              StringConstants.remainingBalance,
              Money.npr((payable - received).clamp(0, double.infinity)),
              false,
            ),
          ],
          footnote: StringConstants.manualSourceFootnote,
        ),
      ],
    );
  }

  Widget _resultView(BuildContext context) {
    final double payable = _payable;
    // Paid up front with the booking, or recorded payment by payment.
    final OpsPayment payment = _payment;
    final double paid =
        payment.planFor(payable) == OpsPaymentPlan.full && !payment.isSplit
        ? payable
        : _tickets.fold<double>(
            0,
            (double s, OpsRangeTicket t) => s + t.paidNow,
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Center(
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: LightColor.greenLightColor,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.check_rounded,
              size: 38,
              color: LightColor.successColor,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          _tickets.length == 1
              ? StringConstants.bookedFor(_name.text.trim())
              : StringConstants.bookingsFor(_tickets.length, _name.text.trim()),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: LightColor.primaryTextColor,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          paid <= 0
              ? StringConstants.paymentPendingToCollect(Money.npr(payable))
              : paid >= payable
              ? StringConstants.paidInFullBy(_methodsLabel)
              : StringConstants.paidAndToCollect(
                  Money.npr(paid),
                  Money.npr(payable - paid),
                ),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: LightColor.secondaryTextColor,
          ),
        ),
        const SizedBox(height: 16),
        for (final OpsRangeTicket t in _tickets) _TicketLine(ticket: t),
        const SizedBox(height: 12),
        PaymentMoneyBox(
          rows: <(String, String, bool)>[
            (StringConstants.total, Money.npr(payable), true),
            (StringConstants.paid, Money.npr(paid), false),
            (
              StringConstants.balanceDue,
              Money.npr((payable - paid).clamp(0, double.infinity)),
              false,
            ),
          ],
        ),
      ],
    );
  }

  Widget _footer(
    BuildContext context,
    VendorOpsState state,
    List<OpsBookingRange> ranges,
  ) {
    final int minutes = state.selectedMinutes;
    final double estimate = _estimateTotal(ranges);
    final Widget summary = Text(
      StringConstants.selectionFooterSummary(
        state.selection.length,
        formatHours(minutes),
        StringConstants.maybeFromPrice(
          Money.npr(estimate),
          from: _hasUnpriced(ranges),
        ),
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontWeight: FontWeight.w700,
        color: LightColor.primaryTextColor,
        fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
      ),
    );

    final Widget primary;
    final Widget secondary;
    switch (_step) {
      case _Step.selection:
        // The first step has nothing to go back to: Back leaves the booking,
        // as the close button does. The selection is kept on the board.
        secondary = _SecondaryButton(
          label: StringConstants.back,
          icon: Icons.arrow_back_ios,
          onPressed: _busy ? null : _requestClose,
        );
        primary = _PrimaryButton(
          label: StringConstants.continueText,
          onPressed: ranges.isEmpty
              ? null
              : () => setState(() {
                  _step = _Step.details;
                  _error = null;
                }),
        );
      case _Step.details:
        secondary = _SecondaryButton(
          label: StringConstants.back,
          icon: Icons.arrow_back_ios,
          onPressed: _busy
              ? null
              : () => setState(() {
                  _step = _Step.selection;
                  _error = null;
                }),
        );
        primary = _PrimaryButton(
          label: StringConstants.holdSlotsAndReview,
          busy: _busy,
          onPressed: ranges.isEmpty ? null : () => _review(ranges),
        );
      case _Step.review:
        final bool blocked =
            _tickets.any((OpsRangeTicket t) => t.priceChanged) &&
            !_acceptedRevisedPrices;
        // All or nothing: nothing is booked until confirming succeeds, so
        // going back is always safe.
        secondary = _SecondaryButton(
          label: StringConstants.back,
          icon: Icons.arrow_back_ios,
          onPressed: _busy ? null : _backToDetails,
        );
        primary = _PrimaryButton(
          label: StringConstants.confirmBookingSentence,
          busy: _busy,
          onPressed: blocked ? null : _confirm,
        );
      case _Step.result:
        secondary = _SecondaryButton(
          label: StringConstants.done,
          onPressed: _requestClose,
        );
        primary = _PrimaryButton(
          label: StringConstants.newBooking,
          onPressed: _startOver,
        );
    }

    // The sheet is already lifted above the keyboard, and the keyboard covers
    // the home indicator — so while it is up, no safe-area gap, and no
    // summary line: the footer sits right on the keyboard.
    final bool keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    return Container(
      padding: EdgeInsets.fromLTRB(
        16,
        keyboardOpen ? 8 : 10,
        16,
        keyboardOpen ? 8 : 12 + MediaQuery.viewPaddingOf(context).bottom,
      ),
      decoration: BoxDecoration(
        color: LightColor.cardColor,
        border: Border(top: BorderSide(color: LightColor.dividerColor)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          if (!keyboardOpen &&
              (_step == _Step.selection || _step == _Step.details)) ...<Widget>[
            Row(
              children: <Widget>[
                Expanded(child: summary),
                if (_step == _Step.selection && state.selection.isNotEmpty)
                  TextButton(
                    onPressed: () => _clearAll(state.selection.length),
                    style: TextButton.styleFrom(
                      foregroundColor: LightColor.redColor,
                      visualDensity: VisualDensity.compact,
                    ),
                    child: Text(StringConstants.clearAllSentence),
                  ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          // Back and the step's action split the bar evenly, as in venue
          // onboarding's [VendorBottomActionBar].
          Row(
            children: <Widget>[
              Expanded(child: secondary),
              const SizedBox(width: AppDimens.sizeX12),
              Expanded(child: primary),
            ],
          ),
        ],
      ),
    );
  }
}

// ───────────────────────────── Pieces ─────────────────────────────

class _EmptySelection extends StatelessWidget {
  const _EmptySelection();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: Column(
        children: <Widget>[
          Icon(Icons.touch_app_rounded, size: 36, color: LightColor.iconGrey),
          const SizedBox(height: 10),
          Text(
            StringConstants.tapFreeSlotsOnBoard,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: LightColor.primaryTextColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            StringConstants.pickAnyMixOfSlots,
            textAlign: TextAlign.center,
            style: TextStyle(color: LightColor.secondaryTextColor),
          ),
        ],
      ),
    );
  }
}

class _SelectionLine extends StatelessWidget {
  const _SelectionLine({
    required this.item,
    required this.onRemove,
    this.conflict = false,
  });

  final OpsSelectionItem item;
  final VoidCallback onRemove;
  final bool conflict;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.fromLTRB(10, 8, 4, 8),
      decoration: BoxDecoration(
        color: conflict ? LightColor.redLightColor : LightColor.cardColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: conflict ? LightColor.redColor : LightColor.dividerColor,
        ),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '${formatMinuteOfDay(item.start)} – '
                  '${formatMinuteOfDay(item.end)}',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: LightColor.primaryTextColor,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${formatDuration(item.minutes)} · '
                  '${item.price == null ? StringConstants.pricedOnHold : Money.npr(item.price!)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: LightColor.secondaryTextColor,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: StringConstants.removeSlotAt(
              formatMinuteOfDay(item.start),
            ),
            onPressed: onRemove,
            icon: Icon(
              Icons.remove_circle_outline_rounded,
              color: LightColor.redColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _TicketLine extends StatelessWidget {
  const _TicketLine({required this.ticket});

  final OpsRangeTicket ticket;

  @override
  Widget build(BuildContext context) {
    final OpsBookingRange r = ticket.range;
    final DateTime? date = DateTime.tryParse(r.date);
    final bool failed = !ticket.isCreated && ticket.error != null;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: ticket.isCreated
            ? LightColor.greenLightColor
            : failed
            ? LightColor.redLightColor
            : LightColor.background,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: LightColor.dividerColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            ticket.isCreated
                ? Icons.check_circle_rounded
                : failed
                ? Icons.error_rounded
                : Icons.lock_clock_rounded,
            size: 18,
            color: ticket.isCreated
                ? LightColor.successColor
                : failed
                ? LightColor.redColor
                : LightColor.brandTextColor,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '${r.venueName} · ${r.courtName}',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: LightColor.primaryTextColor,
                  ),
                ),
                Text(
                  StringConstants.ticketRangeLine(
                    date == null ? r.date : DateFmt.date(date),
                    formatMinuteOfDay(r.start),
                    formatMinuteOfDay(r.end),
                    formatDuration(r.minutes),
                    r.items.length,
                  ),
                  style: TextStyle(
                    fontSize: 12,
                    color: LightColor.secondaryTextColor,
                  ),
                ),
                if (ticket.isCreated && (ticket.bookingId ?? -1) > 0)
                  Text(
                    StringConstants.bookingNumber(ticket.bookingId),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: LightColor.successColor,
                    ),
                  ),
                if (ticket.error != null)
                  Text(
                    ticket.error!,
                    style: TextStyle(fontSize: 12, color: LightColor.redColor),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Text(
                ticket.effectiveTotal == null
                    ? '—'
                    : Money.npr(ticket.effectiveTotal!),
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: LightColor.primaryTextColor,
                ),
              ),
              if (ticket.priceChanged && r.estimate != null)
                Text(
                  StringConstants.wasPrice(Money.npr(r.estimate!)),
                  style: TextStyle(
                    fontSize: 11,
                    color: LightColor.warningColor,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HoldCountdown extends StatelessWidget {
  const _HoldCountdown({required this.expiresAt});

  final DateTime expiresAt;

  @override
  Widget build(BuildContext context) {
    final Duration left = expiresAt.difference(DateTime.now());
    final bool expired = left.isNegative;
    final String text = expired
        ? StringConstants.holdExpired
        : StringConstants.slotsHeldFor(
            left.inMinutes,
            (left.inSeconds % 60).toString().padLeft(2, '0'),
          );
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: expired
            ? LightColor.warningLightColor
            : LightColor.secondaryColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: <Widget>[
          Icon(
            Icons.lock_clock_rounded,
            size: 16,
            color: expired
                ? LightColor.warningColor
                : LightColor.brandTextColor,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: expired
                    ? LightColor.onWarningLightColor
                    : LightColor.brandTextColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 10, 16, 0),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: LightColor.redLightColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(
              Icons.error_outline_rounded,
              size: 18,
              color: LightColor.redColor,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: LightColor.onRedLightColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppDimens.paddingX8),
      child: Text(
        text.toUpperCase(),
        style: FutsalTheme.getTextTheme(context).bodySubTitle?.copyWith(
          letterSpacing: 0.6,
          fontWeight: FontWeight.w800,
          color: LightColor.hintTextColor,
        ),
      ),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  const _PrimaryButton({
    required this.label,
    required this.onPressed,
    this.busy = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppDimens.sizeX46,
      child: CustomButton(
        text: label,
        isLoading: busy,
        onPressed: onPressed,
        minWidth: 0,
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({required this.step});

  final int step;

  static List<String> get _labels => <String>[
    StringConstants.slots,
    StringConstants.customer,
    StringConstants.review,
  ];

  @override
  Widget build(BuildContext context) {
    Widget dot(int i) {
      final bool done = i < step;
      final bool current = i == step;
      return AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 20,
        height: 20,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: done || current
              ? LightColor.secondaryColor
              : LightColor.cardColor,
          border: Border.all(
            color: done || current
                ? LightColor.secondaryColor
                : LightColor.dividerColor,
            width: 1.5,
          ),
        ),
        child: done
            ? const Icon(
                Icons.check_rounded,
                size: 13,
                color: LightColor.onBrandSurface,
              )
            : Text(
                '${i + 1}',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  color: current
                      ? LightColor.onBrandSurface
                      : LightColor.secondaryTextColor,
                ),
              ),
      );
    }

    return Semantics(
      container: true,
      label: StringConstants.stepOfThree(step + 1, _labels[step.clamp(0, 2)]),
      child: ExcludeSemantics(
        child: Row(
          children: <Widget>[
            for (int i = 0; i < _labels.length; i++) ...<Widget>[
              dot(i),
              const SizedBox(width: 6),
              Text(
                _labels[i],
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: i == step ? FontWeight.w800 : FontWeight.w600,
                  color: i <= step
                      ? LightColor.primaryTextColor
                      : LightColor.hintTextColor,
                ),
              ),
              if (i < _labels.length - 1)
                Expanded(
                  child: Container(
                    height: 1.5,
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    color: i < step
                        ? LightColor.secondaryColor
                        : LightColor.dividerColor,
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CourtGroup extends StatelessWidget {
  const _CourtGroup({
    required this.ranges,
    required this.conflictKey,
    required this.onRemove,
  });

  final List<OpsBookingRange> ranges;
  final String? conflictKey;
  final void Function(OpsBookingRange range, OpsSelectionItem item) onRemove;

  @override
  Widget build(BuildContext context) {
    final List<OpsSelectionItem> items = <OpsSelectionItem>[
      for (final OpsBookingRange r in ranges) ...r.items,
    ];
    final bool unpriced = items.any((OpsSelectionItem i) => i.price == null);
    final double subtotal = items.fold<double>(
      0,
      (double s, OpsSelectionItem i) => s + (i.price ?? 0),
    );
    final String total = unpriced && subtotal == 0
        ? StringConstants.pricedOnHold
        : StringConstants.maybeFromPrice(Money.npr(subtotal), from: unpriced);
    final bool conflict = ranges.any(
      (OpsBookingRange r) => r.key == conflictKey,
    );

    final List<Widget> lines = <Widget>[];
    String? date;
    for (final OpsBookingRange r in ranges) {
      if (r.date != date) {
        date = r.date;
        final DateTime? d = DateTime.tryParse(r.date);
        lines.add(
          Padding(
            padding: EdgeInsets.only(top: lines.isEmpty ? 0 : 6, bottom: 6),
            child: Text(
              d == null
                  ? r.date
                  : KathmanduClock.isToday(d)
                  ? StringConstants.todayWithDate(DateFmt.date(d))
                  : DateFmt.date(d),
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: LightColor.secondaryTextColor,
              ),
            ),
          ),
        );
      }
      for (final OpsSelectionItem item in r.items) {
        lines.add(
          _SelectionLine(
            item: item,
            conflict: conflictKey == r.key,
            onRemove: () => onRemove(r, item),
          ),
        );
      }
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(12, 10, 8, 6),
      decoration: BoxDecoration(
        color: LightColor.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: conflict ? LightColor.redColor : LightColor.dividerColor,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 4, bottom: 8),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    ranges.first.courtName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: LightColor.primaryTextColor,
                    ),
                  ),
                ),
                Text(
                  StringConstants.slotsCountWithTotal(items.length, total),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: LightColor.brandTextColor,
                    fontFeatures: const <FontFeature>[
                      FontFeature.tabularFigures(),
                    ],
                  ),
                ),
              ],
            ),
          ),
          ...lines,
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.lines});

  final List<(IconData, String, bool)> lines;

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);
    return Container(
      padding: const EdgeInsets.all(AppDimens.paddingX12),
      decoration: BoxDecoration(
        color: LightColor.background,
        borderRadius: BorderRadius.circular(AppDimens.radiusX12),
        border: Border.all(color: LightColor.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (final (IconData icon, String text, bool strong) in lines)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Icon(
                    icon,
                    size: AppDimens.sizeX16,
                    color: LightColor.iconGrey,
                  ),
                  const SizedBox(width: AppDimens.paddingX8),
                  Expanded(
                    child: Text(
                      text,
                      style:
                          (strong
                                  ? textTheme.bodyTextMedium
                                  : textTheme.bodyTextSmall)
                              ?.copyWith(
                                fontWeight: strong
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                                color: strong
                                    ? LightColor.primaryTextColor
                                    : LightColor.secondaryTextColor,
                              ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _SecondaryButton extends StatelessWidget {
  const _SecondaryButton({
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final Color fg = onPressed == null
        ? LightColor.greyBorderColor
        : LightColor.primaryTextColor;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(AppDimens.radiusX8),
        child: Ink(
          height: AppDimens.sizeX46,
          padding: const EdgeInsets.symmetric(horizontal: AppDimens.paddingX12),
          decoration: BoxDecoration(
            color: LightColor.whiteColor,
            borderRadius: BorderRadius.circular(AppDimens.radiusX8),
            border: Border.all(color: LightColor.greyBorderColor),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(icon, size: AppDimens.sizeX16, color: fg),
                const SizedBox(width: AppDimens.sizeX8),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: FutsalTheme.getTextTheme(context).bodyTextSmall
                      ?.copyWith(fontWeight: FontWeight.w600, color: fg),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
