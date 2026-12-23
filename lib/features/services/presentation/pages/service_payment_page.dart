import 'package:dartz/dartz.dart' hide State;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hamro_futsal/core/helper/exception_helper.dart';
import 'package:hamro_futsal/core/theme/app_colors.dart';
import 'package:hamro_futsal/core/theme/futsal_theme.dart';
import 'package:hamro_futsal/core/utils/app_utils.dart';
import 'package:hamro_futsal/core/utils/dimens.dart';
import 'package:hamro_futsal/core/utils/responsive.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';
import 'package:hamro_futsal/core/utils/upload_attachment.dart';
import 'package:hamro_futsal/core/widgets/custom_app_bar.dart';
import 'package:hamro_futsal/core/widgets/custom_button.dart';
import 'package:hamro_futsal/core/widgets/custom_text_field.dart';
import 'package:hamro_futsal/core/utils/currency.dart';
import 'package:hamro_futsal/features/services/presentation/widgets/service_shared_widgets.dart';
import 'package:hamro_futsal/features/services/data/model/subscription_models.dart';
import 'package:hamro_futsal/features/services/data/repositories/services_repository.dart';
import 'package:hamro_futsal/features/services/presentation/widgets/services_widgets.dart';

const int kServiceReferenceMaxLength = 100;
const int kServiceNoteMaxLength = 1000;

/// Pays a priced checkout: what it buys, the QR, then the reference and the
/// receipt. Pops with the filed [SubscriptionPayment].
class ServicePaymentPage extends StatefulWidget {
  const ServicePaymentPage({
    super.key,
    required this.checkout,
    required this.order,
    required this.repository,
    this.pickProof,
  });

  final SubscriptionCheckout checkout;
  final SubscriptionOrder order;
  final ServicesRepository repository;

  /// Supplied by tests; the system file picker otherwise.
  final Future<UploadAttachment?> Function()? pickProof;

  @override
  State<ServicePaymentPage> createState() => _ServicePaymentPageState();
}

class _ServicePaymentPageState extends State<ServicePaymentPage> {
  static const UploadPolicy _proofPolicy = UploadPolicy(
    allowedExtensions: <String>{'jpg', 'jpeg', 'png', 'pdf'},
    maxInputBytes: kServiceProofMaxMb * 1024 * 1024,
  );

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _refCtrl = TextEditingController();
  final TextEditingController _noteCtrl = TextEditingController();

  UploadAttachment? _proof;
  String? _proofError;
  bool _submitting = false;

  /// The server's 422 messages, shown on their fields until edited.
  Map<String, String> _serverErrors = const <String, String>{};

  double get _total => widget.checkout.total;

  @override
  void dispose() {
    _refCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<UploadAttachment?> _pickFromDevice() async {
    final FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: kServiceProofTypes,
      // Read now, while the pick is fresh: the OS can reclaim the picker's
      // cached copy before the form is submitted.
      withData: true,
    );
    final PlatformFile? file = result?.files.singleOrNull;
    if (file == null) return null;
    final Uint8List? bytes = file.bytes;
    if (bytes != null && bytes.isNotEmpty) {
      return normalizeUploadAttachment(
        bytes: bytes,
        filename: file.name,
        sourcePath: file.path,
        originalSize: file.size,
        policy: _proofPolicy,
      );
    }
    return loadUploadAttachment(
      path: file.path ?? '',
      filename: file.name,
      policy: _proofPolicy,
    );
  }

  Future<void> _pickProof() async {
    try {
      final UploadAttachment? picked =
          await (widget.pickProof ?? _pickFromDevice)();
      if (!mounted || picked == null) return;
      setState(() {
        _proof = picked;
        _proofError = null;
        _serverErrors = Map<String, String>.of(_serverErrors)
          ..remove('payment_proof');
      });
    } on UploadValidationException catch (error) {
      if (!mounted) return;
      setState(() {
        _proof = null;
        _proofError = error.message;
      });
    }
  }

  Future<void> _submit() async {
    if (_submitting) return;
    setState(() => _serverErrors = const <String, String>{});
    final bool formValid = _formKey.currentState?.validate() ?? false;
    if (_proof == null) {
      setState(
        () => _proofError ??= StringConstants.uploadReceiptBeforeSubmitting,
      );
    }
    if (!formValid || _proof == null) return;

    HapticFeedback.mediumImpact();
    FocusScope.of(context).unfocus();
    setState(() => _submitting = true);
    final Either<AppException, SubscriptionPayment> result = await widget
        .repository
        .submitPayment(
          SubscriptionPaymentSubmission(
            order: widget.order,
            amount: _total,
            transactionReference: _refCtrl.text.trim(),
            proof: _proof!,
            note: _noteCtrl.text.trim(),
          ),
        );
    if (!mounted) return;
    result.fold(_showFailure, (SubscriptionPayment payment) {
      Navigator.of(context).pop(payment);
    });
  }

  /// Stays on the page with everything still filled in, so a retry does not
  /// mean attaching the receipt again.
  void _showFailure(AppException error) {
    setState(() => _submitting = false);
    if (error is ValidationException && error.fieldErrors.isNotEmpty) {
      final Map<String, String> fields = <String, String>{
        for (final MapEntry<String, List<String>> e
            in error.fieldErrors.entries)
          if (e.value.isNotEmpty) e.key: e.value.first,
      };
      setState(() {
        _serverErrors = fields;
        if (fields['payment_proof'] != null) {
          _proofError = fields['payment_proof'];
        }
      });
      _formKey.currentState?.validate();
      // Plan, venues or amount: the price or coverage moved under the
      // vendor, so they need to start again from Services.
      final String? orderError =
          fields['amount'] ??
          fields['package_id'] ??
          fields['scope'] ??
          fields.entries
              .where(
                (MapEntry<String, String> e) => e.key.startsWith('venue_ids'),
              )
              .map((MapEntry<String, String> e) => e.value)
              .firstOrNull;
      if (orderError != null) {
        AppUtils().showSnackBar(context, MsgType.error, orderError);
        return;
      }
      if (fields.keys.every(
        (String k) => const <String>{
          'transaction_reference',
          'payment_proof',
          'note',
        }.contains(k),
      )) {
        return;
      }
    }
    AppUtils().showSnackBar(
      context,
      MsgType.error,
      error.errorMessage.isNotEmpty
          ? error.errorMessage
          : StringConstants.somethingWentWrong,
    );
  }

  String? _referenceError(String? value) {
    final String text = value?.trim() ?? '';
    if (text.isEmpty) return StringConstants.enterPaymentTransactionReference;
    return _serverErrors['transaction_reference'];
  }

  @override
  Widget build(BuildContext context) {
    final double side = context.responsive<double>(
      mobile: AppDimens.paddingX20,
      tablet: AppDimens.paddingX32,
    );
    final SubscriptionCheckout checkout = widget.checkout;
    return PopScope(
      // Leaving mid-upload would leave the vendor not knowing if they paid.
      canPop: !_submitting,
      child: Scaffold(
        backgroundColor: LightColor.background,
        appBar: CustomAppBar(title: StringConstants.payForServices),
        body: SafeArea(
          top: false,
          child: Form(
            key: _formKey,
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: context.isTabletOrWider
                      ? AppDimens.formContentMaxWidth
                      : double.infinity,
                ),
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(
                    side,
                    AppDimens.paddingX16,
                    side,
                    AppDimens.paddingX32,
                  ),
                  children: <Widget>[
                    Text(
                      checkout.title.isNotEmpty
                          ? checkout.title
                          : StringConstants.planForVenues(
                              checkout.packageName,
                              checkout.items.length,
                            ),
                      style: FutsalTheme.getTextTheme(context).bodyTextSmall
                          ?.copyWith(
                            color: LightColor.secondaryTextColor,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: AppDimens.paddingX12),
                    ServicePayToCard(checkout: checkout),
                    const SizedBox(height: AppDimens.paddingX20),
                    ServiceStepHeader(
                      step: 1,
                      title: StringConstants.scanAndPay,
                      subtitle: StringConstants.sendServicePaymentUsingQr,
                    ),
                    const SizedBox(height: AppDimens.paddingX12),
                    // No QR codes → the card's own "QR unavailable" state.
                    ServiceQrCarouselCard(
                      codes: checkout.qrCodes,
                      fallbackPayeeName: checkout.payToName.isNotEmpty
                          ? checkout.payToName
                          : StringConstants.hamroFutsalPvtLtd,
                      amountLabel: StringConstants.amountToPay,
                      amountValue: Money.npr(_total),
                    ),
                    const SizedBox(height: AppDimens.paddingX20),
                    ServiceStepHeader(
                      step: 2,
                      title: StringConstants.confirmThePayment,
                      subtitle:
                          StringConstants.enterWhatYouSentAndAttachReceipt,
                    ),
                    const SizedBox(height: AppDimens.paddingX12),
                    // Read-only: the server takes exactly the checkout total.
                    CustomTextField(
                      key: const Key('service-amount-field'),
                      labelText: StringConstants.serviceAmountNpr,
                      initialValue: Money.amountInput(_total),
                      readOnly: true,
                      icon: Icons.payments_outlined,
                    ),
                    const SizedBox(height: AppDimens.paddingX6),
                    ServiceHint(StringConstants.fullServiceAmountInOnePayment),
                    const SizedBox(height: AppDimens.paddingX16),
                    CustomTextField(
                      key: const Key('service-reference-field'),
                      labelText: StringConstants.transactionReference,
                      hintText: StringConstants.transactionReferenceHint,
                      controller: _refCtrl,
                      enabled: !_submitting,
                      icon: Icons.tag_rounded,
                      inputFormatters: <TextInputFormatter>[
                        LengthLimitingTextInputFormatter(
                          kServiceReferenceMaxLength,
                        ),
                      ],
                      validator: _referenceError,
                      onChanged: (_) {
                        if (_serverErrors.containsKey(
                          'transaction_reference',
                        )) {
                          setState(() {
                            _serverErrors = Map<String, String>.of(
                              _serverErrors,
                            )..remove('transaction_reference');
                          });
                        }
                      },
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      ensureVisibleOnFocus: true,
                    ),
                    const SizedBox(height: AppDimens.paddingX16),
                    ServiceProofPicker(
                      fileName: _proof?.filename,
                      errorText: _proofError,
                      onTap: _submitting ? null : _pickProof,
                    ),
                    const SizedBox(height: AppDimens.paddingX16),
                    CustomTextField(
                      key: const Key('service-note-field'),
                      labelText: StringConstants.noteOptional,
                      hintText: StringConstants.paymentRemark,
                      controller: _noteCtrl,
                      enabled: !_submitting,
                      maxLines: 2,
                      isRequired: false,
                      inputFormatters: <TextInputFormatter>[
                        LengthLimitingTextInputFormatter(kServiceNoteMaxLength),
                      ],
                      validator: (_) => _serverErrors['note'],
                      textCapitalization: TextCapitalization.sentences,
                      ensureVisibleOnFocus: true,
                    ),
                    const SizedBox(height: AppDimens.paddingX24),
                    _submitButton(context),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _submitButton(BuildContext context) {
    final Widget button = CustomButton(
      key: const Key('service-submit-button'),
      text: _submitting
          ? StringConstants.submitting
          : StringConstants.submitServicePayment,
      icon: Icons.lock_outline_rounded,
      isLoading: _submitting,
      onPressed: _submitting ? () {} : _submit,
    );
    if (!context.isTabletOrWider) return button;
    return Align(
      alignment: Alignment.centerRight,
      child: SizedBox(width: AppDimens.formActionMaxWidth, child: button),
    );
  }
}
