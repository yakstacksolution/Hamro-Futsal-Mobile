/// A booking the vendor takes for a customer. Who it is for is known first;
/// the payment follows once the time is chosen, see [withPayment].
class ManualBookingDetails {
  const ManualBookingDetails({
    required this.customerName,
    required this.customerPhone,
    this.totalAmount,
    this.paymentMethod = 'cash',
    this.paymentStatus = 'pending',
    this.bookingStatus = 'confirmed',
    this.paymentNote = '',
    this.paymentAmounts = const <String, double>{},
  });

  final String customerName;
  final String customerPhone;

  final double? totalAmount;
  final String paymentMethod;
  final String paymentStatus;
  final String bookingStatus;
  final String paymentNote;

  /// Amount received now per method (`cash`, `online`), in the order entered;
  /// methods that received nothing are left out. Empty: nothing received.
  final Map<String, double> paymentAmounts;

  ManualBookingDetails withPayment({
    required double? totalAmount,
    required String method,
    required String status,
    required Map<String, double> amounts,
    required String bookingStatus,
    required String note,
  }) => ManualBookingDetails(
    customerName: customerName,
    customerPhone: customerPhone,
    totalAmount: totalAmount,
    paymentMethod: method,
    paymentStatus: status,
    paymentAmounts: amounts,
    bookingStatus: bookingStatus,
    paymentNote: note,
  );
}
