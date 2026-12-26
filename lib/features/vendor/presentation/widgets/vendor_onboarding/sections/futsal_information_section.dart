import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_quill_delta_from_html/flutter_quill_delta_from_html.dart';
import 'package:hamro_futsal/core/utils/app_utils.dart';
import 'package:hamro_futsal/core/utils/dimens.dart';
import 'package:hamro_futsal/core/widgets/loading_widget.dart';
import 'package:hamro_futsal/features/courts/data/model/picked_location.dart';
import 'package:vsc_quill_delta_to_html/vsc_quill_delta_to_html.dart';
import 'package:hamro_futsal/core/widgets/custom_quill_editor.dart';
import 'package:hamro_futsal/features/courts/presentation/widgets/create_futsal_courts/exact_location_picker_sheet.dart';
import 'package:hamro_futsal/features/public/presentation/bloc/public_templates/public_templates_bloc.dart';
import 'package:hamro_futsal/features/vendor/presentation/bloc/vendor_onboarding_cubit/vendor_onboarding_cubit.dart';
import 'package:hamro_futsal/features/vendor/presentation/models/vendor_onboarding_models.dart';
import 'package:hamro_futsal/features/vendor/presentation/utils/vendor_template_defaults.dart';
import 'package:hamro_futsal/features/vendor/presentation/validation/vendor_onboarding_validator.dart';
import 'package:hamro_futsal/features/vendor/presentation/widgets/vendor_onboarding/vendor_form_components.dart';
import 'package:hamro_futsal/features/vendor/presentation/widgets/vendor_onboarding/venue_type_dropdown.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';

class FutsalInformationSection extends StatefulWidget {
  const FutsalInformationSection({
    super.key,
    required this.cubit,
    required this.draft,
    required this.subsectionIndex,
  });

  final VendorOnboardingCubit cubit;
  final FutsalDraft draft;
  final int subsectionIndex;

  @override
  State<FutsalInformationSection> createState() =>
      _FutsalInformationSectionState();
}

class _FutsalInformationSectionState extends State<FutsalInformationSection> {
  final ScrollController _scrollController = ScrollController();
  TextEditingController? _exactLocationController;
  TextEditingController? _longitudeController;
  TextEditingController? _latitudeController;
  late final QuillController _quillController;
  Timer? _debounceTimer;
  String _lastHtmlContent = '';
  bool _initialized = false;
  bool _isFlushRegistered = false;
  final Object _flushOwner = Object();

  // Basic Information (subsection 0) field focus nodes, for keyboard "next"
  // traversal and focusing the first invalid field when validation fails.
  final FocusNode _nameFocus = FocusNode();
  final FocusNode _registrationFocus = FocusNode();
  final FocusNode _phoneFocus = FocusNode();
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _websiteFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _lastHtmlContent = widget.draft.description;

    if (widget.subsectionIndex == 2) {
      _exactLocationController = TextEditingController();
      _longitudeController = TextEditingController();
      _latitudeController = TextEditingController();
      _syncLocationControllers();
    }

    if (widget.subsectionIndex == 1) {
      _registerFlush();
      _initializeEditor();
    }

    widget.cubit.focusInvalidFieldRequest.addListener(
      _handleFocusInvalidRequest,
    );
  }

  void _handleFocusInvalidRequest() {
    if (widget.subsectionIndex != 0) return;
    final String? raw = widget.cubit.focusInvalidFieldRequest.value;
    if (raw == null) return;
    if (raw.split('#').first !=
        VendorOnboardingValidator.futsalSubstepKey(0, 0)) {
      return;
    }
    final FocusNode? target = _firstInvalidBasicInfoFocus();
    if (target == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) target.requestFocus();
    });
  }

  FocusNode? _firstInvalidBasicInfoFocus() {
    final FutsalDraft draft = widget.cubit.state.futsal;
    final String slug = draft.slug.trim();
    final bool slugValid = RegExp(r'^[a-z0-9]+(?:-[a-z0-9]+)*$').hasMatch(slug);
    if (draft.title.trim().isEmpty || slug.isEmpty || !slugValid) {
      return _nameFocus;
    }
    if (draft.phone.trim().isEmpty) return _phoneFocus;
    if (draft.email.trim().isEmpty) return _emailFocus;
    return _websiteFocus;
  }

  @override
  void didUpdateWidget(covariant FutsalInformationSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.subsectionIndex != widget.subsectionIndex) {
      if (oldWidget.subsectionIndex == 1) {
        _flushPendingChanges();
        _unregisterFlush();
      }
      if (widget.subsectionIndex == 1) {
        _registerFlush();
        _initializeEditor();
      }
      if (widget.subsectionIndex == 2 && _exactLocationController == null) {
        _exactLocationController = TextEditingController();
        _longitudeController = TextEditingController();
        _latitudeController = TextEditingController();
        _syncLocationControllers();
      }
    }

    if (oldWidget.draft.location != widget.draft.location) {
      _syncLocationControllers();
    }

    if (oldWidget.draft.description != widget.draft.description &&
        _initialized) {
      if (widget.draft.description != _lastHtmlContent) {
        _replaceEditorContent(widget.draft.description);
      }
    }
  }

  void _syncLocationControllers() {
    _exactLocationController?.text = widget.draft.location.exactLocation;
    _longitudeController?.text = formatDouble(widget.draft.location.longitude);
    _latitudeController?.text = formatDouble(widget.draft.location.latitude);
  }

  void _initializeEditor() {
    if (_initialized) return;

    _quillController = _initializeQuillController(
      html: widget.draft.description,
    );
    _quillController.addListener(_onEditorChanged);

    setState(() => _initialized = true);
  }

  void _registerFlush() {
    if (_isFlushRegistered) return;
    widget.cubit.registerActiveEditorFlush(_flushOwner, _flushPendingChanges);
    _isFlushRegistered = true;
  }

  void _unregisterFlush() {
    if (!_isFlushRegistered) return;
    widget.cubit.unregisterActiveEditorFlush(_flushOwner);
    _isFlushRegistered = false;
  }

  void _replaceEditorContent(String html) {
    _lastHtmlContent = html;
    final Document document = _buildDocumentFromHtml(html);
    _quillController.document = document;
    _quillController.updateSelection(
      const TextSelection.collapsed(offset: 0),
      ChangeSource.local,
    );
  }

  void _onEditorChanged() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      _debounceTimer = null;

      final String htmlConverter = _currentEditorHtml();

      if (htmlConverter != _lastHtmlContent) {
        _lastHtmlContent = htmlConverter;
        widget.cubit.updateFutsal(
          widget.draft.copyWith(description: htmlConverter),
        );
      }
    });
  }

  String _currentEditorHtml() {
    final delta = _quillController.document.toDelta();
    return QuillDeltaToHtmlConverter(delta.toJson()).convert();
  }

  void _flushPendingChanges() {
    if (!_initialized || _debounceTimer == null) return;

    final String html = _currentEditorHtml();
    if (html == _lastHtmlContent) return;

    _lastHtmlContent = html;
    widget.cubit.updateFutsal(
      widget.cubit.state.futsal.copyWith(description: html),
    );
  }

  @override
  void dispose() {
    _flushPendingChanges();
    _unregisterFlush();
    widget.cubit.focusInvalidFieldRequest.removeListener(
      _handleFocusInvalidRequest,
    );
    _debounceTimer?.cancel();
    if (_initialized) {
      _quillController.removeListener(_onEditorChanged);
      _quillController.dispose();
    }
    _exactLocationController?.dispose();
    _longitudeController?.dispose();
    _latitudeController?.dispose();
    _nameFocus.dispose();
    _registrationFocus.dispose();
    _phoneFocus.dispose();
    _emailFocus.dispose();
    _websiteFocus.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _openLocationPicker() async {
    final PickedLocation? result = await showModalBottomSheet<PickedLocation>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ExactLocationPickerSheet(
        initialLabel: widget.draft.location.exactLocation,
        initialLatitude: widget.draft.location.latitude,
        initialLongitude: widget.draft.location.longitude,
      ),
    );

    if (result != null && mounted) {
      widget.cubit.updateFutsal(
        widget.draft.copyWith(
          location: widget.draft.location.copyWith(
            exactLocation: result.label,
            latitude: result.latitude,
            longitude: result.longitude,
          ),
        ),
      );
    }
  }

  QuillController _initializeQuillController({String? html}) {
    final Document document = _buildDocumentFromHtml(html);

    return QuillController(
      document: document,
      selection: const TextSelection.collapsed(offset: 0),
    );
  }

  Document _buildDocumentFromHtml(String? html) {
    if (html != null && html.trim().isNotEmpty) {
      try {
        final delta = HtmlToDelta().convert(html);
        return Document.fromDelta(delta);
      } catch (_) {
        final String fallbackText = _stripHtml(html);
        final Document doc = Document();
        if (fallbackText.isNotEmpty) {
          doc.insert(0, '$fallbackText\n');
        }
        return doc;
      }
    }
    return Document();
  }

  String _stripHtml(String html) =>
      html.replaceAll(RegExp(r'<[^>]+>'), '').trim();

  void _resetDescription(String html) {
    final String normalized = html.trim();
    if (normalized.isEmpty) return;

    if (_initialized) {
      _replaceEditorContent(normalized);
    }

    widget.cubit.updateFutsal(widget.draft.copyWith(description: normalized));
  }

  @override
  Widget build(BuildContext context) {
    final _SectionMeta meta = _sectionMeta(widget.subsectionIndex);
    final String? defaultDescription = context.select((
      PublicTemplatesBloc bloc,
    ) {
      return templateDefaultFor(
        bloc.state.templates,
        VendorTemplateField.futsalDescription,
      );
    });

    return VendorPanel(
      padding: AppUtils().getPadding(all: AppDimens.paddingX12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          VendorOnboardingSectionHeader(
            title: meta.title,
            subtitle: meta.subtitle,
            icon: meta.icon,
            trailing:
                widget.subsectionIndex == 1 &&
                    defaultDescription != null &&
                    defaultDescription.trim().isNotEmpty
                ? VendorTemplateResetButton(
                    onTap: () => _resetDescription(defaultDescription),
                  )
                : null,
          ),
          const SizedBox(height: AppDimens.sizeX12),
          if (widget.subsectionIndex == 0) _buildBasicInfo(),
          if (widget.subsectionIndex == 1) _buildDescription(),
          if (widget.subsectionIndex == 2) _buildLocationInfo(),
          if (widget.subsectionIndex == 3) _buildAmenitiesAndFeatures(),
        ],
      ),
    );
  }

  Widget _buildBasicInfo() {
    return Column(
      children: <Widget>[
        const SizedBox(height: 10),
        VendorInputField(
          label: StringConstants.futsalClubName,
          isRequired: true,
          hintText: StringConstants.enterFutsalClubName,
          enableIcon: true,
          focusNode: _nameFocus,
          ensureVisibleOnFocus: true,
          textInputAction: TextInputAction.next,
          onSubmitted: (_) => _registrationFocus.requestFocus(),
          initialValue: widget.draft.title,
          onChanged: widget.cubit.updateFutsalBasicIdentity,
        ),
        const SizedBox(height: 20),
        VenueTypeDropdown(
          selectedId: widget.draft.venueTypeId,
          selectedName: widget.draft.venueTypeName,
          readOnly: widget.cubit.state.venueApproved,
          onChanged: (int id, String name) => widget.cubit.updateFutsal(
            widget.cubit.state.futsal.copyWith(
              venueTypeId: id,
              venueTypeName: name,
            ),
          ),
        ),

        const SizedBox(height: 20),
        VendorInputField(
          isRequired: true,
          label: StringConstants.registrationNumber,
          hintText: StringConstants.enterFutsalRegistrationNumber,
          enableIcon: true,
          readOnly: false,
          focusNode: _registrationFocus,
          ensureVisibleOnFocus: true,
          textInputAction: TextInputAction.next,
          onSubmitted: (_) => _phoneFocus.requestFocus(),
          initialValue: widget.draft.registrationNumber,
          onChanged: (String value) => widget.cubit.updateFutsal(
            widget.draft.copyWith(registrationNumber: value),
          ),
        ),
        const SizedBox(height: 20),

        VendorInputField(
          label: StringConstants.phoneNumber,
          hintText: StringConstants.text98xxxxxxxx,
          initialValue: widget.draft.phone,
          enableIcon: true,
          keyboardType: TextInputType.phone,
          isRequired: true,
          focusNode: _phoneFocus,
          ensureVisibleOnFocus: true,
          textInputAction: TextInputAction.next,
          onSubmitted: (_) => _emailFocus.requestFocus(),
          onChanged: (String value) =>
              widget.cubit.updateFutsal(widget.draft.copyWith(phone: value)),
        ),
        const SizedBox(height: 20),
        VendorInputField(
          isRequired: true,
          label: StringConstants.emailAddress,
          hintText: StringConstants.futsalGmailCom,
          initialValue: widget.draft.email,
          enableIcon: true,
          keyboardType: TextInputType.emailAddress,
          focusNode: _emailFocus,
          ensureVisibleOnFocus: true,
          textInputAction: TextInputAction.next,
          onSubmitted: (_) => _websiteFocus.requestFocus(),
          onChanged: (String value) =>
              widget.cubit.updateFutsal(widget.draft.copyWith(email: value)),
        ),
        const SizedBox(height: 20),
        VendorInputField(
          label: StringConstants.websiteOrSocialMediaLink,
          hintText: StringConstants.hamroFutsalWebsiteUrlWithTrailingSlash,
          initialValue: widget.draft.websiteOrSocialLink,
          enableIcon: true,
          keyboardType: TextInputType.url,
          focusNode: _websiteFocus,
          ensureVisibleOnFocus: true,
          textInputAction: TextInputAction.done,
          onChanged: widget.cubit.updateFutsalWebsiteOrSocialLink,
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  Widget _buildDescription() {
    if (!_initialized) {
      return const SizedBox(height: 250, child: Center(child: LoadingWidget()));
    }

    return Column(
      children: [
        SizedBox(
          height: 450,
          child: CustomQuillEditor(
            isReadOnly: false,
            controller: _quillController,
            scrollController: _scrollController,
            hintText: StringConstants.descriptionAboutYourFutsal,
          ),
        ),
      ],
    );
  }

  Widget _buildLocationInfo() {
    return Column(
      children: <Widget>[
        const SizedBox(height: 10),
        VendorInputField(
          label: StringConstants.futsalAddress,
          enableIcon: true,
          hintText: StringConstants.streetCityArea,
          initialValue: widget.draft.location.fullAddress,
          onChanged: (String value) => widget.cubit.updateFutsal(
            widget.draft.copyWith(
              location: widget.draft.location.copyWith(fullAddress: value),
            ),
          ),
        ),

        const SizedBox(height: 20),
        VendorInputField(
          label: StringConstants.exactLocationSentenceCase,
          hintText: StringConstants.tapToPickLocationOnMap,
          controller: _exactLocationController,
          initialValue: '',
          enableIcon: true,
          readOnly: true,
          onTap: _openLocationPicker,
          onChanged: (_) {},
        ),
        const SizedBox(height: 20),
        Row(
          children: <Widget>[
            Expanded(
              child: VendorInputField(
                label: StringConstants.longitude,
                hintText: StringConstants.autoFilled,
                controller: _longitudeController,
                initialValue: '',
                readOnly: true,
                onChanged: (_) {},
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: VendorInputField(
                label: StringConstants.latitude,
                hintText: StringConstants.autoFilled,
                controller: _latitudeController,
                initialValue: '',
                readOnly: true,
                onChanged: (_) {},
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAmenitiesAndFeatures() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        VendorGroupedContentCard(
          title: StringConstants.amenities,
          icon: Icons.chair_alt_rounded,
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              mainAxisExtent: 48,
            ),
            itemCount: futsalAmenityOptions.length,
            itemBuilder: (context, index) {
              final item = futsalAmenityOptions[index];
              return VendorSelectableChip(
                label: vendorOptionLabel(item),
                icon: futsalAmenityIcons[item],
                isSelected: widget.draft.amenities.contains(item),
                onTap: () => widget.cubit.toggleFutsalAmenity(item),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        VendorGroupedContentCard(
          title: StringConstants.features,
          icon: Icons.auto_awesome_rounded,
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              mainAxisExtent: 48,
            ),
            itemCount: futsalFeatureOptions.length,
            itemBuilder: (context, index) {
              final item = futsalFeatureOptions[index];
              return VendorSelectableChip(
                label: vendorOptionLabel(item),
                icon: futsalFeatureIcons[item],
                isSelected: widget.draft.features.contains(item),
                onTap: () => widget.cubit.toggleFutsalFeature(item),
              );
            },
          ),
        ),
      ],
    );
  }

  _SectionMeta _sectionMeta(int index) {
    switch (index) {
      case 0:
        return _SectionMeta(
          title: StringConstants.basicInformation,
          subtitle: StringConstants.venueIdentityAndContactDetails,
          icon: Icons.storefront_rounded,
        );
      case 1:
        return _SectionMeta(
          title: StringConstants.description,
          subtitle: StringConstants.tellCustomersAboutYourFutsalSubtitle,
          icon: Icons.description_rounded,
        );
      case 2:
        return _SectionMeta(
          title: StringConstants.locationDetails,
          subtitle: StringConstants.addressAndMapCoordinates,
          icon: Icons.location_on_rounded,
        );
      case 3:
        return _SectionMeta(
          title: StringConstants.amenitiesAndFeatures,
          subtitle: StringConstants.highlightWhatYourFutsalOffers,
          icon: Icons.dashboard_customize_rounded,
        );
      default:
        return _SectionMeta(
          title: StringConstants.futsalInformation,
          subtitle: StringConstants.completeTheRequiredDetails,
          icon: Icons.info_rounded,
        );
    }
  }
}

class _SectionMeta {
  const _SectionMeta({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final IconData icon;
}
