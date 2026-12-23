class ManualBookingDetails {
  const ManualBookingDetails({
    required this.customerName,
    required this.customerPhone,
    this.totalAmount,
    required this.paymentMethod,
    required this.paymentType,
    required this.paymentStatus,
    required this.bookingStatus,
    required this.paymentNote,
    this.paymentAmounts = const <String, double>{},
  });

  final String customerName;
  final String customerPhone;

  final double? totalAmount;
  final String paymentMethod;
  final String paymentType;
  final String paymentStatus;
  final String bookingStatus;
  final String paymentNote;

  /// Amount received now per method (`cash`, `online`), in the order entered;
  /// methods that received nothing are left out. Empty: nothing received.
  final Map<String, double> paymentAmounts;
}
