import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:hamro_futsal/core/api/api_client/result.dart';
import 'package:hamro_futsal/core/api/client.dart';
import 'package:hamro_futsal/core/helper/exception_helper.dart';
import 'package:hamro_futsal/core/helper/response_helper.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';
import 'package:hamro_futsal/core/utils/upload_attachment.dart';
import 'package:hamro_futsal/core/utils/upload_part.dart';
import 'package:hamro_futsal/features/services/data/model/subscription_models.dart';

/// What the vendor sends with a service payment.
class SubscriptionPaymentSubmission {
  const SubscriptionPaymentSubmission({
    required this.order,
    required this.amount,
    required this.transactionReference,
    required this.proof,
    this.note = '',
  });

  final SubscriptionOrder order;

  /// The checkout `total`: the plan is paid in one payment.
  final double amount;
  final String transactionReference;
  final UploadAttachment proof;
  final String note;
}

/// The vendor service-plan API (`/auth/packages`, `/auth/vendor/subscription…`).
abstract class ServicesRepository {
  Future<Either<AppException, List<ServicePackage>>> getPackages();

  Future<Either<AppException, SubscriptionOverview>> getOverview();

  /// Prices an order; nothing is saved.
  Future<Either<AppException, SubscriptionCheckout>> checkout(
    SubscriptionOrder order,
  );

  Future<Either<AppException, SubscriptionPayment>> submitPayment(
    SubscriptionPaymentSubmission submission,
  );

  Future<Either<AppException, SubscriptionPaymentPage>> getPayments({
    int page = 1,
    int perPage = 20,
    SubscriptionPaymentStatus? status,
  });

  Future<Either<AppException, SubscriptionPayment>> getPayment(int id);
}

final class ServicesRepositoryImpl implements ServicesRepository {
  const ServicesRepositoryImpl();

  @override
  Future<Either<AppException, List<ServicePackage>>> getPackages() => _call(
    () => Client.instance().getAuthManager().getServicePackages(),
    ServicePackage.listFrom,
  );

  @override
  Future<Either<AppException, SubscriptionOverview>> getOverview() => _call(
    () => Client.instance().getAuthManager().getVendorSubscription(),
    SubscriptionOverview.fromResponse,
  );

  @override
  Future<Either<AppException, SubscriptionCheckout>> checkout(
    SubscriptionOrder order,
  ) => _call(
    () => Client.instance().getAuthManager().vendorSubscriptionCheckout(
      order.toJson(),
    ),
    SubscriptionCheckout.fromResponse,
  );

  @override
  Future<Either<AppException, SubscriptionPayment>> submitPayment(
    SubscriptionPaymentSubmission submission,
  ) async {
    final FormData form;
    try {
      form = buildSubscriptionPaymentForm(submission);
    } on UploadValidationException catch (error) {
      return left(
        ValidationException(errorMessage: error.message, statusCode: 0),
      );
    }
    return _call(
      () => Client.instance().getAuthManager().submitVendorSubscriptionPayment(
        form,
      ),
      SubscriptionPayment.fromResponse,
    );
  }

  @override
  Future<Either<AppException, SubscriptionPaymentPage>> getPayments({
    int page = 1,
    int perPage = 20,
    SubscriptionPaymentStatus? status,
  }) => _call(
    () => Client.instance().getAuthManager().getVendorSubscriptionPayments(
      <String, dynamic>{
        'page': page,
        'per_page': perPage,
        if (status != null) 'status': status.name,
      },
    ),
    SubscriptionPaymentPage.fromResponse,
  );

  @override
  Future<Either<AppException, SubscriptionPayment>> getPayment(int id) => _call(
    () => Client.instance().getAuthManager().getVendorSubscriptionPayment(id),
    SubscriptionPayment.fromResponse,
  );

  Future<Either<AppException, T>> _call<T>(
    Future<Result> Function() request,
    T Function(dynamic payload) parse,
  ) async {
    final Result response = await request();
    if (response.isError()) return left(ResponseHelper.error(response));
    try {
      return right(parse(response.getValue()));
    } catch (_) {
      return left(
        DefaultException(
          errorMessage: StringConstants.couldNotReadServicesResponse,
          statusCode: 0,
        ),
      );
    }
  }
}

/// The multipart body. `venue_ids[]` is written out entry by entry so the
/// server reads an array, and the amount keeps its paisa.
FormData buildSubscriptionPaymentForm(SubscriptionPaymentSubmission s) {
  final double amount = s.amount;
  final FormData form = FormData.fromMap(<String, dynamic>{
    'package_id': s.order.packageId,
    'scope': s.order.scope.apiValue,
    'amount': amount == amount.roundToDouble()
        ? amount.toStringAsFixed(0)
        : amount.toStringAsFixed(2),
    'transaction_reference': s.transactionReference.trim(),
    if (s.note.trim().isNotEmpty) 'note': s.note.trim(),
  });
  if (s.order.scope == CheckoutScope.selected) {
    for (final int id in s.order.venueIds) {
      form.fields.add(MapEntry<String, String>('venue_ids[]', '$id'));
    }
  }
  form.files.add(
    MapEntry<String, MultipartFile>('payment_proof', buildUploadPart(s.proof)),
  );
  return form;
}
