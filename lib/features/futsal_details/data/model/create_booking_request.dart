import 'package:hamro_futsal/core/utils/upload_attachment.dart';

class CreateBookingRequest {
  const CreateBookingRequest({
    required this.venueId,
    required this.courtId,
    required this.bookingDate,
    required this.startTime,
    this.endTime,
    required this.paymentMethod,
    this.notes,
    this.couponCode,
    this.repeatWeeks,
    this.bookingDates = const <String>[],
    this.paymentProof,
    this.paymentNote,
    this.bookingType,
    this.customerName,
    this.customerPhone,
    this.customerEmail,
    this.paymentType,
    this.paymentStatus,
    this.bookingStatus,
    this.totalAmount,
    this.paymentAmounts = const <String, double>{},
  });

  final int? venueId;
  final int? courtId;

  final String bookingDate;

  final String startTime;
  final String? endTime;

  final String paymentMethod;
  final String? notes;
  final String? couponCode;

  final int? repeatWeeks;

  final List<String> bookingDates;

  final UploadAttachment? paymentProof;

  final String? paymentNote;
  final String? bookingType;
  final String? customerName;
  final String? customerPhone;
  final String? customerEmail;
  final String? paymentType;
  final String? paymentStatus;
  final String? bookingStatus;

  final double? totalAmount;

  /// Manual bookings: the amount received per method, sent as the same
  /// `payment` list the operations panel's manual booking sends. Cash and
  /// online together make a split payment.
  final Map<String, double> paymentAmounts;

  Map<String, dynamic> toFields() => <String, dynamic>{
    'venue_id': venueId,
    'court_id': courtId,
    'booking_date': bookingDate,
    'start_time': startTime,
    'end_time': endTime,
    'payment_method': paymentMethod,
    'notes': notes,
    'coupon_code': couponCode,
    'repeat_weeks': repeatWeeks,
    // `[]` on the key because these fields go out as multipart form data,
    // where a repeated bare key would collapse to its last value server-side.
    if (bookingDates.isNotEmpty) 'booking_dates[]': bookingDates,
    'payment_note': paymentNote,
    'booking_type': bookingType,
    'customer_name': customerName,
    'customer_phone': customerPhone,
    'customer_email': customerEmail,
    'payment_type': paymentType,
    'payment_status': paymentStatus,
    'booking_status': bookingStatus,
    // Whole amounts go out as integers: `0`, not `0.0`.
    if (totalAmount case final double total)
      'total_amount': total == total.roundToDouble() ? total.round() : total,
    if (paymentAmounts.isNotEmpty)
      'payment': <Map<String, dynamic>>[
        for (final MapEntry<String, double> e in paymentAmounts.entries)
          if (e.value > 0)
            <String, dynamic>{
              'payment_type': e.key,
              'value': e.value == e.value.roundToDouble()
                  ? e.value.round()
                  : e.value,
            },
      ],
  };
}
