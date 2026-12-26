import 'package:hamro_futsal/features/vendor/presentation/models/vendor_onboarding_drafts.dart';

class VendorOnboardingResponseModel {
  const VendorOnboardingResponseModel({
    this.id,
    this.vendorOnboardingId,
    this.userId,
    this.mainStep = 0,
    this.subStep = 0,
    this.onboardingCompleted = false,
    this.status = '',
    this.futsalName = '',
    this.venueTypeId,
    this.venueTypeName = '',
    this.slug = '',
    this.registrationNumber = '',
    this.phone = '',
    this.email = '',
    this.socialLink = '',
    this.description = '',
    this.futsalAddress = '',
    this.exactAddress = '',
    this.latitude,
    this.longitude,
    this.cancelledPolicy = '',
    this.futsalRules = '',
    this.coverImage,
    this.galleryImages = const <UploadRef>[],
    this.companyDocuments = const <UploadRef>[],
  });

  final int? id;
  final int? vendorOnboardingId;
  final int? userId;
  final int mainStep;
  final int subStep;

  /// The venue's onboarding is finished on the server (`onboarding_completed`).
  final bool onboardingCompleted;

  /// The venue's own `status`: `active`, `approved`, `pending`, `inactive`, …
  final String status;

  /// A venue goes live once approved, so `active` counts as approved too.
  bool get isApproved =>
      const <String>{'active', 'approved'}.contains(status.toLowerCase());
  final String futsalName;
  final int? venueTypeId;
  final String venueTypeName;
  final String slug;
  final String registrationNumber;
  final String phone;
  final String email;
  final String socialLink;
  final String description;
  final String futsalAddress;
  final String exactAddress;
  final double? latitude;
  final double? longitude;
  final String cancelledPolicy;
  final String futsalRules;
  final UploadRef? coverImage;
  final List<UploadRef> galleryImages;
  final List<UploadRef> companyDocuments;

  factory VendorOnboardingResponseModel.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> data = (json['data'] is Map<String, dynamic>)
        ? json['data'] as Map<String, dynamic>
        : json;

    return VendorOnboardingResponseModel(
      id: _asInt(data['id'] ?? data['court_id']),
      vendorOnboardingId: _asInt(data['vendor_onboarding_id']),
      userId: _asInt(data['user_id']),
      mainStep: _asInt(data['main_step']) ?? 0,
      subStep: _asInt(data['sub_step']) ?? 0,
      onboardingCompleted: _onboardingCompleted(data),
      status: _asTrimmedString(data['status']),
      futsalName: _asTrimmedString(data['futsal_name'] ?? data['name']),
      venueTypeId: _venueTypeId(data),
      venueTypeName: _venueTypeName(data),
      slug: _asTrimmedString(data['slug']),
      registrationNumber: _asTrimmedString(data['registration_number']),
      phone: _asTrimmedString(data['phone'] ?? data['phone_number']),
      email: _asTrimmedString(data['email'] ?? data['email_address']),
      socialLink: _asTrimmedString(data['social_link']),
      description: _asTrimmedString(data['description']),
      futsalAddress: _asTrimmedString(
        data['futsal_address'] ?? data['address'],
      ),
      exactAddress: _asTrimmedString(data['exact_address']),
      latitude: _asDouble(data['latitude']),
      longitude: _asDouble(data['longitude']),
      cancelledPolicy: _asTrimmedString(
        data['cancelled_policy'] ?? data['cancellation_policy'],
      ),
      futsalRules: _asTrimmedString(data['futsal_rules'] ?? data['rules']),
      coverImage: _uploadFromAny(
        data['cover_image_media'] ?? data['cover_image_id'],
      ),
      galleryImages: _uploadsFromAny(
        data['gallery_media'] ?? data['gallery_image_ids'],
      ),
      companyDocuments: _uploadsFromAny(
        data['company_document_media'] ?? data['company_document_ids'],
      ),
    );
  }

  FutsalDraft toDraft() {
    return FutsalDraft(
      title: futsalName.trim(),
      venueTypeId: venueTypeId,
      venueTypeName: venueTypeName,
      slug: slug.trim(),
      registrationNumber: registrationNumber.trim(),
      phone: phone.trim(),
      email: email.trim(),
      websiteOrSocialLink: socialLink.trim(),
      description: description.trim(),
      location: LocationDraft(
        fullAddress: futsalAddress.trim(),
        exactLocation: exactAddress.trim(),
        latitude: latitude,
        longitude: longitude,
      ),
      cancellationPolicy: cancelledPolicy.trim(),
      futsalRules: futsalRules.trim(),
      coverImage: coverImage,
      gallery: galleryImages,
      selectedCoverImage: coverImage == null
          ? null
          : SelectedImageRef.fromUploadRef(coverImage!),
      selectedGalleryImages: galleryImages
          .map(SelectedImageRef.fromUploadRef)
          .toList(growable: false),
      companyDocuments: companyDocuments,
    );
  }
}

/// `venue_type_id`, or the id of a nested `venue_type` object.
int? _venueTypeId(Map<String, dynamic> data) {
  final Object? type = data['venue_type'];
  return _asInt(data['venue_type_id'] ?? (type is Map ? type['id'] : type));
}

String _venueTypeName(Map<String, dynamic> data) {
  final Object? type = data['venue_type'];
  return type is Map ? _asTrimmedString(type['name']) : '';
}

UploadRef? _uploadFromAny(dynamic value) {
  if (value == null) return null;

  if (value is Map) {
    final map = Map<String, dynamic>.from(value);
    final int? id = _asInt(map['id']);
    final String remoteUrl = _asTrimmedString(
      map['url'] ??
          map['full_url'] ??
          map['original_url'] ??
          map['preview_url'] ??
          map['media_url'] ??
          map['file_url'] ??
          map['fileUrl'] ??
          map['thumbnail_url'] ??
          map['thumbnailUrl'] ??
          map['src'] ??
          map['remoteUrl'] ??
          map['remote_url'] ??
          map['path'] ??
          map['file_path'],
    );
    final String name = _asTrimmedString(
      map['name'] ?? map['file_name'] ?? _fileNameFromUrl(remoteUrl),
    );
    if (id == null && remoteUrl.isEmpty && name.isEmpty) return null;

    return UploadRef(
      id: id,
      name: name,
      remoteUrl: remoteUrl.isEmpty ? null : remoteUrl,
      verificationStatus: UploadVerificationStatus.fromString(
        _asTrimmedString(map['verification_status']),
      ),
    );
  }

  final id = _asInt(value);
  if (id == null) return null;

  return UploadRef(id: id, name: '', remoteUrl: '');
}

String _fileNameFromUrl(String url) {
  if (url.trim().isEmpty) return '';
  final Uri? uri = Uri.tryParse(url);
  final String path = uri?.path.trim().isNotEmpty == true ? uri!.path : url;
  final List<String> parts = path.split('/');
  return parts.isEmpty ? '' : parts.last;
}

List<UploadRef> _uploadsFromAny(dynamic value) {
  if (value is List) {
    return value
        .map(_uploadFromAny)
        .whereType<UploadRef>()
        .toList(growable: false);
  }

  final single = _uploadFromAny(value);
  if (single == null) return const [];
  return [single];
}

/// `onboarding_completed` anywhere in the venue payload: on the venue itself,
/// beside it, or on a nested onboarding record (`vendor_onboarding_data`, …).
bool _onboardingCompleted(Map<String, dynamic> data) =>
    hasOnboardingCompletedFlag(data);

/// Looks a few levels deep, so the flag is found wherever the API puts it.
bool hasOnboardingCompletedFlag(Object? node, [int depth = 0]) {
  if (depth > 3) return false;
  if (node is Map) {
    if (_asBool(node['onboarding_completed'])) return true;
    for (final Object? value in node.values) {
      if (value is Map && hasOnboardingCompletedFlag(value, depth + 1)) {
        return true;
      }
    }
  }
  return false;
}

bool _asBool(Object? value) {
  if (value is bool) return value;
  if (value is num) return value == 1;
  final String text = value?.toString().trim().toLowerCase() ?? '';
  return text == 'true' || text == '1';
}

int? _asInt(Object? value) {
  if (value == null) return null;
  if (value is int) return value;
  return int.tryParse(value.toString());
}

double? _asDouble(Object? value) {
  if (value == null) return null;
  if (value is double) return value;
  if (value is int) return value.toDouble();
  return double.tryParse(value.toString());
}

String _asTrimmedString(Object? value) {
  if (value == null) return '';
  return value.toString().trim();
}
