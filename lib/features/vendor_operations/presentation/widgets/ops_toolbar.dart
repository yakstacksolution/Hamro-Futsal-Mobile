import 'package:flutter/material.dart';
import 'package:hamro_futsal/core/theme/futsal_text.dart';
import 'package:hamro_futsal/features/dashboard/presentation/widgets/home_action_icon.dart';
import 'package:hamro_futsal/features/dashboard/presentation/widgets/home_header_style.dart';
import 'package:hamro_futsal/core/date_time/app_date_format.dart';
import 'package:hamro_futsal/features/bookings/presentation/widgets/bookings_phone_style.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hamro_futsal/core/theme/app_colors.dart';
import 'package:hamro_futsal/core/theme/futsal_theme.dart';
import 'package:hamro_futsal/core/utils/app_utils.dart';
import 'package:hamro_futsal/core/utils/dimens.dart';
import 'package:hamro_futsal/core/utils/kathmandu_time.dart';
import 'package:hamro_futsal/core/utils/responsive.dart';
import 'package:hamro_futsal/core/widgets/custom_bottom_sheet.dart';
import 'package:hamro_futsal/features/vendor_operations/domain/ops_models.dart';
import 'package:hamro_futsal/features/vendor_operations/presentation/bloc/vendor_ops_bloc.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';

class OpsToolbar extends StatelessWidget {
  const OpsToolbar({
    super.key,
    required this.onManualBooking,
    this.operationalHomeEnabled = true,
    this.onHomeModeChanged,
    this.hasUnreadNotifications = false,
    this.onNotifications,
    this.userName,
  });

  final VoidCallback onManualBooking;
  final bool operationalHomeEnabled;
  final ValueChanged<bool>? onHomeModeChanged;
  final bool hasUnreadNotifications;
  final VoidCallback? onNotifications;

  final String? userName;

  @override
  Widget build(BuildContext context) {
    final String name = userName?.trim().isNotEmpty == true
        ? userName!.trim()
        : StringConstants.there;
    final FutsalTextTheme textTheme = FutsalTheme.getTextTheme(context);
    // Same background as the page below, so the top reads as part of the page
    // rather than a separate bar.
    return ColoredBox(
      color: BookingsColors.page,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: context.responsive<double>(
            mobile: AppDimens.paddingX20,
            tablet: AppDimens.paddingX32,
          ),
          vertical: AppDimens.paddingX10,
        ),
        child: Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  // The player home's greeting, word for word and in its style.
                  Text(
                    StringConstants.greetingWithName(
                      AppUtils().greeting(),
                      name,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyTextLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: LightColor.primaryTextColor,
                    ),
                  ),
                  Text(
                    _today,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodyTextSmall?.copyWith(
                      color: HomeHeaderColors.hint,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppDimens.paddingX8),
            // Where a tap goes, not where you are.
            HomeActionIcon(
              glyph: BookingsGlyph.home,
              tooltip: StringConstants.showNormalHome,
              onTap: onHomeModeChanged == null
                  ? null
                  : () => onHomeModeChanged!(!operationalHomeEnabled),
            ),
            const SizedBox(width: AppDimens.paddingX8),
            HomeActionIcon(
              glyph: BookingsGlyph.bell,
              tooltip: StringConstants.notifications,
              onTap: onNotifications,
              showDot: hasUnreadNotifications,
            ),
          ],
        ),
      ),
    );
  }

  /// "Friday, Poush 10, 2083".
  static String get _today {
    final DateTime today = KathmanduClock.today();
    return '${AppDateFormat.weekdayName(today)}, ${AppDateFormat.date(today)}';
  }
}

// ignore: unused_element
class _Filters extends StatelessWidget {
  const _Filters({required this.state, required this.search});

  final VendorOpsState state;
  final TextEditingController search;

  @override
  Widget build(BuildContext context) {
    final VendorOpsBloc bloc = context.read<VendorOpsBloc>();
    final List<(int, String)> venues = state.venues;
    final List<OpsCourt> courts = state.filterableCourts;

    String venueLabel() {
      if (state.venueIds.isEmpty) return StringConstants.allVenues;
      if (state.venueIds.length == 1) {
        return venues
                .where(((int, String) v) => v.$1 == state.venueIds.first)
                .firstOrNull
                ?.$2 ??
            StringConstants.oneVenue;
      }
      return StringConstants.venuesCount(state.venueIds.length);
    }

    String courtLabel() {
      if (state.courtIds.isEmpty) return StringConstants.allCourts;
      if (state.courtIds.length == 1) {
        final OpsCourt? c = courts
            .where((OpsCourt c) => c.id == state.courtIds.first)
            .firstOrNull;
        return c?.name ?? StringConstants.oneCourt;
      }
      return StringConstants.courtsCount(state.courtIds.length);
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        _FilterButton(
          icon: Icons.stadium_rounded,
          label: venueLabel(),
          active: state.venueIds.isNotEmpty,
          onTap: () async {
            final Set<int>? picked = await showOpsMultiSelect<int>(
              context,
              title: StringConstants.venues,
              options: <OpsOption<int>>[
                for (final (int id, String name) in venues)
                  OpsOption<int>(id, name),
              ],
              selected: state.venueIds,
            );
            if (picked == null) return;
            bloc.add(VendorOpsVenuesFiltered(picked));
            // Courts outside the new venues no longer apply.
            final Set<int> keep = state.courtIds
                .where(
                  (int id) => state.courts.any(
                    (OpsCourt c) =>
                        c.id == id &&
                        (picked.isEmpty || picked.contains(c.venueId)),
                  ),
                )
                .toSet();
            if (keep.length != state.courtIds.length) {
              bloc.add(VendorOpsCourtsFiltered(keep));
            }
          },
        ),
        _FilterButton(
          icon: Icons.grid_view_rounded,
          label: courtLabel(),
          active: state.courtIds.isNotEmpty,
          onTap: () async {
            final Set<int>? picked = await showOpsMultiSelect<int>(
              context,
              title: StringConstants.courts,
              options: <OpsOption<int>>[
                for (final OpsCourt c in courts)
                  OpsOption<int>(c.id, c.name, subtitle: c.venueName),
              ],
              selected: state.courtIds,
            );
            if (picked != null) bloc.add(VendorOpsCourtsFiltered(picked));
          },
        ),
        PopupMenuButton<OpsFocus>(
          tooltip: StringConstants.bookingStatus,
          initialValue: state.focus,
          onSelected: (OpsFocus f) => bloc.add(VendorOpsFocusChanged(f)),
          itemBuilder: (_) => <PopupMenuEntry<OpsFocus>>[
            for (final OpsFocus f in OpsFocus.values)
              CheckedPopupMenuItem<OpsFocus>(
                value: f,
                checked: f == state.focus,
                child: Text(f.label),
              ),
          ],
          child: IgnorePointer(
            child: _FilterButton(
              icon: Icons.tune_rounded,
              label: state.focus == OpsFocus.all
                  ? StringConstants.anyStatus
                  : state.focus.label,
              active: state.focus != OpsFocus.all,
              onTap: () {},
            ),
          ),
        ),
        // Rebuilds with the text so the clear button tracks it.
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: search,
          builder: (BuildContext context, TextEditingValue value, _) =>
              SizedBox(
                width: 240,
                height: 40,
                child: TextField(
                  controller: search,
                  onChanged: (String q) => bloc.add(VendorOpsSearchChanged(q)),
                  textInputAction: TextInputAction.search,
                  style: const TextStyle(fontSize: 13),
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: StringConstants.namePhoneOrReference,
                    prefixIcon: const Icon(Icons.search_rounded, size: 18),
                    suffixIcon: search.text.isEmpty
                        ? null
                        : IconButton(
                            tooltip: StringConstants.clearSearch,
                            icon: const Icon(Icons.close_rounded, size: 16),
                            onPressed: () {
                              search.clear();
                              bloc.add(const VendorOpsSearchChanged(''));
                            },
                          ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 10),
                    filled: true,
                    fillColor: LightColor.background,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide(color: LightColor.dividerColor),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                      borderSide: BorderSide(color: LightColor.dividerColor),
                    ),
                  ),
                ),
              ),
        ),
        if (state.hasActiveFilters)
          TextButton.icon(
            onPressed: () {
              search.clear();
              bloc
                ..add(const VendorOpsVenuesFiltered(<int>{}))
                ..add(const VendorOpsCourtsFiltered(<int>{}))
                ..add(const VendorOpsFocusChanged(OpsFocus.all))
                ..add(const VendorOpsSearchChanged(''));
            },
            icon: const Icon(Icons.restart_alt_rounded, size: 16),
            label: Text(StringConstants.resetFilters),
          ),
      ],
    );
  }
}

class _FilterButton extends StatelessWidget {
  const _FilterButton({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Color fg = active
        ? LightColor.brandTextColor
        : LightColor.primaryTextColor;
    return Material(
      color: active
          ? LightColor.secondaryColor.withValues(alpha: 0.10)
          : LightColor.background,
      shape: StadiumBorder(
        side: BorderSide(
          color: active
              ? LightColor.secondaryColor.withValues(alpha: 0.5)
              : LightColor.dividerColor,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40, maxWidth: 220),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(icon, size: 16, color: fg),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: fg,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 2),
                Icon(Icons.expand_more_rounded, size: 18, color: fg),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class OpsOption<T> {
  const OpsOption(this.value, this.label, {this.subtitle});

  final T value;
  final String label;
  final String? subtitle;
}

Future<Set<T>?> showOpsMultiSelect<T>(
  BuildContext context, {
  required String title,
  required List<OpsOption<T>> options,
  required Set<T> selected,
}) {
  return showAppBottomSheet<Set<T>>(
    context: context,
    builder: (_) =>
        _MultiSelectSheet<T>(title: title, options: options, initial: selected),
  );
}

class _MultiSelectSheet<T> extends StatefulWidget {
  const _MultiSelectSheet({
    required this.title,
    required this.options,
    required this.initial,
  });

  final String title;
  final List<OpsOption<T>> options;
  final Set<T> initial;

  @override
  State<_MultiSelectSheet<T>> createState() => _MultiSelectSheetState<T>();
}

class _MultiSelectSheetState<T> extends State<_MultiSelectSheet<T>> {
  late final Set<T> _selected = Set<T>.of(widget.initial);
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final textTheme = FutsalTheme.getTextTheme(context);
    final String q = _query.trim().toLowerCase();
    final List<OpsOption<T>> shown = widget.options
        .where(
          (OpsOption<T> o) =>
              q.isEmpty ||
              o.label.toLowerCase().contains(q) ||
              (o.subtitle?.toLowerCase().contains(q) ?? false),
        )
        .toList();
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.7,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            widget.title,
            style: textTheme.bodyTextLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: LightColor.primaryTextColor,
            ),
          ),
          const SizedBox(height: 10),
          if (widget.options.length > 6)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: TextField(
                autofocus: false,
                onChanged: (String v) => setState(() => _query = v),
                decoration: InputDecoration(
                  isDense: true,
                  hintText: StringConstants.searchIn(
                    widget.title.toLowerCase(),
                  ),
                  prefixIcon: const Icon(Icons.search_rounded, size: 18),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          CheckboxListTile(
            value: _selected.isEmpty,
            onChanged: (_) => setState(_selected.clear),
            title: Text(
              StringConstants.allOf(widget.title.toLowerCase()),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            controlAffinity: ListTileControlAffinity.leading,
            activeColor: LightColor.secondaryColor,
            contentPadding: EdgeInsets.zero,
          ),
          const Divider(height: 1),
          Flexible(
            child: shown.isEmpty
                ? Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      StringConstants.noMatches,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: LightColor.secondaryTextColor),
                    ),
                  )
                : ListView(
                    shrinkWrap: true,
                    children: <Widget>[
                      for (final OpsOption<T> o in shown)
                        CheckboxListTile(
                          value: _selected.contains(o.value),
                          onChanged: (bool? v) => setState(() {
                            if (v ?? false) {
                              _selected.add(o.value);
                            } else {
                              _selected.remove(o.value);
                            }
                          }),
                          title: Text(o.label),
                          subtitle: o.subtitle == null
                              ? null
                              : Text(o.subtitle!),
                          controlAffinity: ListTileControlAffinity.leading,
                          activeColor: LightColor.secondaryColor,
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                        ),
                    ],
                  ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(Set<T>.of(_selected)),
            style: FilledButton.styleFrom(
              backgroundColor: LightColor.secondaryColor,
              foregroundColor: LightColor.onBrandSurface,
              minimumSize: const Size.fromHeight(46),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              _selected.isEmpty
                  ? StringConstants.showAll
                  : StringConstants.applyCount(_selected.length),
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}
