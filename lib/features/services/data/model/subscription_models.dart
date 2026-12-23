import 'package:hamro_futsal/features/services/data/model/service_qr_code.dart';

/// Vendor service plans (`/auth/vendor/subscription…`, `/auth/packages`).
///
/// Prices are NPR per venue. Dates come in AD as `Y-m-d`; they are parsed to
/// local midnight and the UI formats them in the user's calendar (AD or BS).

/// A paid plan the vendor can buy (`GET /auth/packages`).
class ServicePackage {
  const ServicePackage({
    required this.id,
    required this.name,
    required this.durationMonths,
    required this.finalPrice,
    this.durationLabel = '',
    this.monthlyPrice = 0,
    this.grossPrice = 0,
    this.discountAmount = 0,
    this.effectiveMonthlyPrice = 0,
    this.savePercent = 0,
    this.badge,
    this.isPopular = false,
    this.discountLabel,
    this.description = '',
    this.hasTrial = false,
    this.trialMonths = 0,
  });

  final int id;
  final String name;
  final int durationMonths;
  final String durationLabel;
  final double monthlyPrice;
  final double grossPrice;

  /// The price on the card, for one venue.
  final double finalPrice;
  final double discountAmount;
  final double effectiveMonthlyPrice;
  final int savePercent;

  /// "Most popular", "Best value" or null.
  final String? badge;
  final bool isPopular;

  /// The server's own wording for the discount, e.g. "10% off"; may be null.
  final String? discountLabel;

  /// Plain text; the API sends HTML (`<p>Balanced package…</p>`).
  final String description;
  final bool hasTrial;
  final int trialMonths;

  /// "NPR 1,000/month": the effective monthly price, rounded.
  double get monthlyFigure => effectiveMonthlyPrice.roundToDouble();

  factory ServicePackage.fromJson(Map<String, dynamic> json) {
    final String badge = _str(json['badge']);
    final String discountLabel = _str(json['discount_label']);
    return ServicePackage(
      id: _int(json['id']),
      name: _str(json['name']),
      durationMonths: _int(json['duration_months']),
      durationLabel: _str(json['duration_label']),
      monthlyPrice: _num(json['monthly_price']),
      grossPrice: _num(json['gross_price']),
      finalPrice: _num(json['final_price'] ?? json['price']),
      discountAmount: _num(json['discount_amount']),
      effectiveMonthlyPrice: _num(json['effective_monthly_price']),
      savePercent: _num(json['save_percent']).round(),
      badge: badge.isEmpty ? null : badge,
      isPopular: _bool(json['is_popular']),
      discountLabel: discountLabel.isEmpty ? null : discountLabel,
      description: htmlToPlainText(_str(json['description'])),
      hasTrial: _bool(json['has_trial']),
      trialMonths: _int(json['trial_months']),
    );
  }

  static List<ServicePackage> listFrom(dynamic payload) {
    final dynamic data = payload is Map ? payload['data'] ?? payload : payload;
    final dynamic list = data is Map ? data['packages'] : data;
    if (list is! List) return const <ServicePackage>[];
    return list
        .whereType<Map>()
        .map((Map m) => ServicePackage.fromJson(Map<String, dynamic>.from(m)))
        .where((ServicePackage p) => p.id > 0)
        .toList(growable: false);
  }
}

class SubscriptionVenueRef {
  const SubscriptionVenueRef({
    required this.id,
    this.name = '',
    this.slug = '',
  });

  final int id;
  final String name;
  final String slug;

  static SubscriptionVenueRef? maybeFrom(dynamic json) {
    if (json is! Map) return null;
    final int id = _int(json['id']);
    if (id <= 0) return null;
    return SubscriptionVenueRef(
      id: id,
      name: _str(json['name']),
      slug: _str(json['slug']),
    );
  }
}

/// Where one venue stands today.
enum CoverageStatus {
  trial,
  active,
  scheduled,
  expired,
  none;

  static CoverageStatus parse(dynamic value) {
    switch (_str(value).toLowerCase()) {
      case 'trial':
        return CoverageStatus.trial;
      case 'active':
        return CoverageStatus.active;
      case 'scheduled':
        return CoverageStatus.scheduled;
      case 'expired':
        return CoverageStatus.expired;
      default:
        return CoverageStatus.none;
    }
  }
}

/// A trial or paid plan for one venue.
class SubscriptionPeriod {
  const SubscriptionPeriod({
    required this.id,
    this.type = '',
    this.packageName = '',
    this.startsOn,
    this.endsOn,
    this.daysLeft = 0,
    this.totalDays = 0,
    this.progressPercent = 0,
  });

  final int id;
  final String type;
  final String packageName;
  final DateTime? startsOn;
  final DateTime? endsOn;
  final int daysLeft;
  final int totalDays;
  final double progressPercent;

  bool get isTrial => type.toLowerCase() == 'trial';

  static SubscriptionPeriod? maybeFrom(dynamic json) {
    if (json is! Map) return null;
    final dynamic package = json['package'];
    return SubscriptionPeriod(
      id: _int(json['id']),
      type: _str(json['type']),
      packageName: package is Map ? _str(package['name']) : _str(package),
      startsOn: parseApiDate(json['starts_on']),
      endsOn: parseApiDate(json['ends_on']),
      daysLeft: _int(json['days_left']),
      totalDays: _int(json['total_days']),
      progressPercent: _num(json['progress_percent']),
    );
  }
}

class VenueCoverage {
  const VenueCoverage({
    required this.venue,
    required this.status,
    this.statusLabel = '',
    this.isCovered = false,
    this.daysLeft = 0,
    this.coveredUntil,
    this.current,
    this.next,
    this.endedOn,
    this.hasPendingPayment = false,
  });

  final SubscriptionVenueRef venue;
  final CoverageStatus status;
  final String statusLabel;
  final bool isCovered;
  final int daysLeft;
  final DateTime? coveredUntil;
  final SubscriptionPeriod? current;
  final SubscriptionPeriod? next;
  final DateTime? endedOn;

  /// A payment for this venue is under review: it cannot be paid for again.
  final bool hasPendingPayment;

  int get id => venue.id;
  String get name => venue.name;

  static VenueCoverage? maybeFrom(dynamic json) {
    if (json is! Map) return null;
    final SubscriptionVenueRef? venue = SubscriptionVenueRef.maybeFrom(
      json['venue'],
    );
    if (venue == null) return null;
    return VenueCoverage(
      venue: venue,
      status: CoverageStatus.parse(json['status']),
      statusLabel: _str(json['status_label']),
      isCovered: _bool(json['is_covered']),
      daysLeft: _int(json['days_left']),
      coveredUntil: parseApiDate(json['covered_until']),
      current: SubscriptionPeriod.maybeFrom(json['current_subscription']),
      next: SubscriptionPeriod.maybeFrom(json['next_subscription']),
      endedOn: parseApiDate(json['ended_on']),
      hasPendingPayment: _bool(json['has_pending_payment']),
    );
  }
}

/// The green card: the covered venue that ends soonest, or the reason none is.
class SubscriptionSummary {
  const SubscriptionSummary({
    required this.state,
    this.stateLabel = '',
    this.venue,
    this.startsOn,
    this.endsOn,
    this.coveredUntil,
    this.daysLeft = 0,
    this.totalDays = 0,
    this.progressPercent = 0,
    this.venuesCovered = 0,
    this.venuesTotal = 0,
    this.needsRenewal = false,
    this.message,
  });

  final CoverageStatus state;
  final String stateLabel;
  final SubscriptionVenueRef? venue;
  final DateTime? startsOn;
  final DateTime? endsOn;
  final DateTime? coveredUntil;
  final int daysLeft;
  final int totalDays;
  final double progressPercent;
  final int venuesCovered;
  final int venuesTotal;
  final bool needsRenewal;
  final String? message;

  bool get isCovered =>
      state == CoverageStatus.trial || state == CoverageStatus.active;

  factory SubscriptionSummary.fromJson(dynamic json) {
    final Map<dynamic, dynamic> map = json is Map ? json : const {};
    final String message = _str(map['message']);
    return SubscriptionSummary(
      state: CoverageStatus.parse(map['state']),
      stateLabel: _str(map['state_label']),
      venue: SubscriptionVenueRef.maybeFrom(map['venue']),
      startsOn: parseApiDate(map['starts_on']),
      endsOn: parseApiDate(map['ends_on']),
      coveredUntil: parseApiDate(map['covered_until']),
      daysLeft: _int(map['days_left']),
      totalDays: _int(map['total_days']),
      progressPercent: _num(map['progress_percent']),
      venuesCovered: _int(map['venues_covered']),
      venuesTotal: _int(map['venues_total']),
      needsRenewal: _bool(map['needs_renewal']),
      message: message.isEmpty ? null : message,
    );
  }
}

class SubscriptionCounts {
  const SubscriptionCounts({
    this.trial = 0,
    this.active = 0,
    this.expired = 0,
    this.scheduled = 0,
    this.none = 0,
  });

  final int trial;
  final int active;
  final int expired;
  final int scheduled;
  final int none;

  /// Nothing covers today: run out, never had a plan, or one not started yet.
  int get notCovered => expired + none + scheduled;

  factory SubscriptionCounts.fromJson(dynamic json) {
    final Map<dynamic, dynamic> map = json is Map ? json : const {};
    return SubscriptionCounts(
      trial: _int(map['trial']),
      active: _int(map['active']),
      expired: _int(map['expired']),
      scheduled: _int(map['scheduled']),
      none: _int(map['none']),
    );
  }
}

/// `GET /auth/vendor/subscription`.
class SubscriptionOverview {
  const SubscriptionOverview({
    required this.summary,
    required this.counts,
    required this.venues,
    this.isExempt = false,
    this.paymentsCount = 0,
    this.pendingPaymentsCount = 0,
  });

  final bool isExempt;
  final SubscriptionSummary summary;
  final SubscriptionCounts counts;
  final int paymentsCount;
  final int pendingPaymentsCount;
  final List<VenueCoverage> venues;

  factory SubscriptionOverview.fromResponse(dynamic payload) {
    final Map<dynamic, dynamic> data = _data(payload);
    final dynamic payments = data['payments'];
    final dynamic venues = data['venues'];
    return SubscriptionOverview(
      isExempt: _bool(data['is_exempt']),
      summary: SubscriptionSummary.fromJson(data['summary']),
      counts: SubscriptionCounts.fromJson(data['counts']),
      paymentsCount: payments is Map ? _int(payments['count']) : 0,
      pendingPaymentsCount: payments is Map
          ? _int(payments['pending_count'])
          : 0,
      venues: venues is List
          ? venues
                .map(VenueCoverage.maybeFrom)
                .whereType<VenueCoverage>()
                .toList(growable: false)
          : const <VenueCoverage>[],
    );
  }
}

/// "Per venue" pays for the picked venues; "All at once" for every venue.
enum CheckoutScope {
  selected,
  all;

  String get apiValue => name;
}

/// What a checkout or payment is for: a plan, a scope and maybe venues.
class SubscriptionOrder {
  const SubscriptionOrder({
    required this.packageId,
    required this.scope,
    this.venueIds = const <int>[],
  });

  final int packageId;
  final CheckoutScope scope;

  /// Only sent for [CheckoutScope.selected].
  final List<int> venueIds;

  Map<String, dynamic> toJson() => <String, dynamic>{
    'package_id': packageId,
    'scope': scope.apiValue,
    if (scope == CheckoutScope.selected) 'venue_ids': venueIds,
  };
}

class CheckoutItem {
  const CheckoutItem({
    required this.venueId,
    required this.venueName,
    required this.amount,
    this.status = CoverageStatus.none,
    this.statusLabel = '',
    this.startsOn,
    this.endsOn,
    this.bonusDays = 0,
  });

  final int venueId;
  final String venueName;
  final CoverageStatus status;
  final String statusLabel;
  final double amount;

  /// Estimates; the admin's verification sets the final dates.
  final DateTime? startsOn;
  final DateTime? endsOn;

  /// Unused trial days carried onto the end of the paid plan.
  final int bonusDays;

  factory CheckoutItem.fromJson(Map<dynamic, dynamic> json) => CheckoutItem(
    venueId: _int(json['venue_id']),
    venueName: _str(json['venue_name']),
    status: CoverageStatus.parse(json['status']),
    statusLabel: _str(json['status_label']),
    amount: _num(json['amount']),
    startsOn: parseApiDate(json['starts_on']),
    endsOn: parseApiDate(json['ends_on']),
    bonusDays: _int(json['bonus_days']),
  );
}

/// `POST /auth/vendor/subscription/checkout`: the breakdown, total and QR.
class SubscriptionCheckout {
  const SubscriptionCheckout({
    required this.packageId,
    required this.packageName,
    required this.title,
    required this.items,
    required this.total,
    this.durationLabel = '',
    this.currency = 'NPR',
    this.unitPrice = 0,
    this.venueCount = 0,
    this.payToName = '',
    this.qrCodes = const <ServiceQrCode>[],
  });

  final int packageId;
  final String packageName;
  final String durationLabel;
  final String title;
  final String currency;
  final double unitPrice;
  final int venueCount;
  final List<CheckoutItem> items;

  /// What must be paid, in one payment.
  final double total;
  final String payToName;
  final List<ServiceQrCode> qrCodes;

  factory SubscriptionCheckout.fromResponse(dynamic payload) {
    final Map<dynamic, dynamic> data = _data(payload);
    final dynamic package = data['package'];
    final Map<dynamic, dynamic> payTo = data['pay_to'] is Map
        ? data['pay_to'] as Map
        : const {};
    final List<ServiceQrCode> codes = <ServiceQrCode>[
      if (payTo['qr_codes'] is List)
        for (final dynamic item in payTo['qr_codes'] as List)
          if (item is Map)
            ServiceQrCode.fromJson(Map<String, dynamic>.from(item)),
    ].where((ServiceQrCode c) => c.hasQr).toList();
    // An older server may send only the single `qr_image`.
    if (codes.isEmpty && _str(payTo['qr_image']).isNotEmpty) {
      codes.add(
        ServiceQrCode.fromJson(<String, dynamic>{
          'title': _str(payTo['name']),
          'image': _str(payTo['qr_image']),
        }),
      );
    }
    final dynamic items = data['items'];
    return SubscriptionCheckout(
      packageId: package is Map ? _int(package['id']) : 0,
      packageName: package is Map ? _str(package['name']) : '',
      durationLabel: package is Map ? _str(package['duration_label']) : '',
      title: _str(data['title']),
      currency: _str(data['currency']).isEmpty ? 'NPR' : _str(data['currency']),
      unitPrice: _num(data['unit_price']),
      venueCount: _int(data['venue_count']),
      items: items is List
          ? items.whereType<Map>().map(CheckoutItem.fromJson).toList()
          : const <CheckoutItem>[],
      total: _num(data['total']),
      payToName: _str(payTo['name']),
      qrCodes: codes,
    );
  }
}

enum SubscriptionPaymentStatus {
  pending,
  verified,
  rejected;

  static SubscriptionPaymentStatus parse(dynamic value) {
    switch (_str(value).toLowerCase()) {
      case 'verified':
        return SubscriptionPaymentStatus.verified;
      case 'rejected':
        return SubscriptionPaymentStatus.rejected;
      default:
        return SubscriptionPaymentStatus.pending;
    }
  }
}

class SubscriptionPaymentVenue {
  const SubscriptionPaymentVenue({
    required this.venueId,
    required this.venueName,
    this.amount = 0,
  });

  final int venueId;
  final String venueName;
  final double amount;
}

/// A plan a verified payment created.
class CreatedSubscription {
  const CreatedSubscription({
    required this.id,
    required this.venueId,
    this.startsOn,
    this.endsOn,
  });

  final int id;
  final int venueId;
  final DateTime? startsOn;
  final DateTime? endsOn;
}

/// One service payment, in the history or on its own.
class SubscriptionPayment {
  const SubscriptionPayment({
    required this.id,
    required this.title,
    required this.amount,
    required this.status,
    this.statusLabel = '',
    this.packageName = '',
    this.durationLabel = '',
    this.scope = CheckoutScope.selected,
    this.venueCount = 0,
    this.venues = const <SubscriptionPaymentVenue>[],
    this.unitPrice = 0,
    this.amountDue = 0,
    this.currency = 'NPR',
    this.transactionReference = '',
    this.note = '',
    this.proofUrl = '',
    this.proofIsPdf = false,
    this.rejectionReason,
    this.paidAt,
    this.reviewedAt,
    this.subscriptions = const <CreatedSubscription>[],
  });

  final int id;
  final String title;
  final String packageName;
  final String durationLabel;
  final CheckoutScope scope;
  final int venueCount;
  final List<SubscriptionPaymentVenue> venues;
  final double unitPrice;
  final double amountDue;
  final double amount;
  final String currency;
  final String transactionReference;
  final String note;
  final String proofUrl;
  final bool proofIsPdf;
  final SubscriptionPaymentStatus status;
  final String statusLabel;
  final String? rejectionReason;
  final DateTime? paidAt;
  final DateTime? reviewedAt;
  final List<CreatedSubscription> subscriptions;

  String venueName(int venueId) {
    for (final SubscriptionPaymentVenue v in venues) {
      if (v.venueId == venueId) return v.venueName;
    }
    return '';
  }

  factory SubscriptionPayment.fromJson(Map<dynamic, dynamic> json) {
    final dynamic package = json['package'];
    final dynamic venues = json['venues'];
    final dynamic subs = json['subscriptions'];
    final String reason = _str(json['rejection_reason']);
    return SubscriptionPayment(
      id: _int(json['id']),
      title: _str(json['title']),
      packageName: package is Map ? _str(package['name']) : '',
      durationLabel: package is Map ? _str(package['duration_label']) : '',
      scope: _str(json['scope']) == 'all'
          ? CheckoutScope.all
          : CheckoutScope.selected,
      venueCount: _int(json['venue_count']),
      venues: venues is List
          ? venues
                .whereType<Map>()
                .map(
                  (Map v) => SubscriptionPaymentVenue(
                    venueId: _int(v['venue_id']),
                    venueName: _str(v['venue_name']),
                    amount: _num(v['amount']),
                  ),
                )
                .toList(growable: false)
          : const <SubscriptionPaymentVenue>[],
      unitPrice: _num(json['unit_price']),
      amountDue: _num(json['amount_due']),
      amount: _num(json['amount']),
      currency: _str(json['currency']).isEmpty ? 'NPR' : _str(json['currency']),
      transactionReference: _str(json['transaction_reference']),
      note: _str(json['note']),
      proofUrl: _str(json['proof_url']),
      proofIsPdf: _bool(json['proof_is_pdf']),
      status: SubscriptionPaymentStatus.parse(json['status']),
      statusLabel: _str(json['status_label']),
      rejectionReason: reason.isEmpty ? null : reason,
      paidAt: _parseDateTime(json['paid_at']),
      reviewedAt: _parseDateTime(json['reviewed_at']),
      subscriptions: subs is List
          ? subs
                .whereType<Map>()
                .map(
                  (Map s) => CreatedSubscription(
                    id: _int(s['id']),
                    venueId: _int(s['venue_id']),
                    startsOn: parseApiDate(s['starts_on']),
                    endsOn: parseApiDate(s['ends_on']),
                  ),
                )
                .toList(growable: false)
          : const <CreatedSubscription>[],
    );
  }

  /// `{data: {payment: {...}}}`, `{data: {...}}` or the payment itself.
  factory SubscriptionPayment.fromResponse(dynamic payload) {
    final Map<dynamic, dynamic> data = _data(payload);
    final dynamic payment = data['payment'];
    return SubscriptionPayment.fromJson(payment is Map ? payment : data);
  }
}

class SubscriptionPaymentPage {
  const SubscriptionPaymentPage({
    required this.items,
    this.currentPage = 1,
    this.lastPage = 1,
    this.total = 0,
    this.hasMore = false,
  });

  final List<SubscriptionPayment> items;
  final int currentPage;
  final int lastPage;
  final int total;
  final bool hasMore;

  factory SubscriptionPaymentPage.fromResponse(dynamic payload) {
    final Map<dynamic, dynamic> data = _data(payload);
    final dynamic items = data['items'];
    final List<SubscriptionPayment> payments = items is List
        ? items
              .whereType<Map>()
              .map(SubscriptionPayment.fromJson)
              .where((SubscriptionPayment p) => p.id > 0)
              .toList(growable: false)
        : const <SubscriptionPayment>[];
    final dynamic pagination = data['pagination'];
    if (pagination is! Map) {
      // Without `per_page` the server sends every payment, unpaged.
      return SubscriptionPaymentPage(items: payments, total: payments.length);
    }
    final int current = _int(pagination['current_page']);
    final int last = _int(pagination['last_page']);
    return SubscriptionPaymentPage(
      items: payments,
      currentPage: current <= 0 ? 1 : current,
      lastPage: last <= 0 ? 1 : last,
      total: _int(pagination['total']),
      hasMore: pagination.containsKey('has_more_pages')
          ? _bool(pagination['has_more_pages'])
          : current < last,
    );
  }
}

/// `<p>Balanced package&nbsp;for…</p>` → `Balanced package for…`.
String htmlToPlainText(String html) {
  if (html.isEmpty) return '';
  return html
      .replaceAll(RegExp(r'<br\s*/?>|</p>|</li>', caseSensitive: false), ' ')
      .replaceAll(RegExp(r'<[^>]*>'), '')
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&amp;', '&')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

/// `2026-12-20` → local midnight on that AD day; null when absent or invalid.
DateTime? parseApiDate(dynamic value) {
  final String text = _str(value);
  if (text.isEmpty) return null;
  final DateTime? parsed = DateTime.tryParse(text);
  if (parsed == null) return null;
  return DateTime(parsed.year, parsed.month, parsed.day);
}

DateTime? _parseDateTime(dynamic value) {
  final String text = _str(value);
  if (text.isEmpty) return null;
  return DateTime.tryParse(text)?.toLocal();
}

Map<dynamic, dynamic> _data(dynamic payload) {
  if (payload is! Map) return const {};
  final dynamic data = payload['data'];
  return data is Map ? data : payload;
}

String _str(dynamic value) => value == null ? '' : value.toString().trim();

int _int(dynamic value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(_str(value)) ??
      double.tryParse(_str(value))?.toInt() ??
      0;
}

double _num(dynamic value) {
  if (value is num) return value.toDouble();
  return double.tryParse(_str(value).replaceAll(',', '')) ?? 0;
}

bool _bool(dynamic value) {
  if (value is bool) return value;
  if (value is num) return value == 1;
  final String text = _str(value).toLowerCase();
  return text == 'true' || text == '1';
}
