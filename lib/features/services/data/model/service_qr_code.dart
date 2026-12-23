import 'package:hamro_futsal/features/futsal_details/data/model/payment_qr_model.dart';

/// One way to pay Hamro Futsal for a service plan: a titled QR from the
/// checkout's `pay_to.qr_codes`.
class ServiceQrCode {
  const ServiceQrCode({
    this.id = 0,
    this.title = '',
    this.sortOrder = 0,
    this.qr = const PaymentQrModel(),
  });

  final int id;
  final String title;
  final int sortOrder;
  final PaymentQrModel qr;

  bool get hasQr => qr.hasQr;

  factory ServiceQrCode.fromJson(Map<String, dynamic> json) {
    final String title = _asString(
      json['title'] ??
          json['label'] ??
          json['name'] ??
          json['bank_name'] ??
          json['payment_method'],
    );
    final PaymentQrModel qr = PaymentQrModel.fromResponse(json);
    return ServiceQrCode(
      id: _asInt(json['id'] ?? json['qr_id']),
      title: title.isEmpty ? _asString(qr.payeeName) : title,
      sortOrder: _asInt(json['sort_order'] ?? json['sortOrder']),
      qr: qr,
    );
  }
}

String _asString(dynamic v) => (v ?? '').toString().trim();

int _asInt(dynamic v) {
  if (v is int) return v;
  if (v is num) return v.toInt();
  return int.tryParse(_asString(v)) ?? 0;
}
