import 'package:flutter/material.dart';
import 'package:hamro_futsal/core/theme/app_colors.dart';
import 'package:hamro_futsal/core/theme/futsal_theme.dart';
import 'package:hamro_futsal/core/utils/dimens.dart';
import 'package:hamro_futsal/features/dashboard/presentation/widgets/home_header_style.dart';

/// The search field of the home page, shared with the bookings page so the two
/// always look the same. What a search does is up to the page.
class HomeSearchField extends StatelessWidget {
  const HomeSearchField({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.hintText,
    required this.onClear,
    this.onChanged,
    this.onSubmitted,
    this.onFilterTap,
    this.filterCount = 0,
    this.fieldKey,
    this.clearTooltip,
    this.filterTooltip,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String hintText;
  final VoidCallback onClear;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onFilterTap;

  /// Shown as a badge on the filter button when above zero.
  final int filterCount;
  final Key? fieldKey;
  final String? clearTooltip;
  final String? filterTooltip;

  @override
  Widget build(BuildContext context) {
    // Groups the field with its buttons, so tapping them keeps the keyboard.
    return TextFieldTapRegion(
      child: ListenableBuilder(
        listenable: Listenable.merge(<Listenable>[controller, focusNode]),
        builder: (BuildContext context, _) {
          final bool isFocused = focusNode.hasFocus;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
            height: AppDimens.sizeX50,
            decoration: BoxDecoration(
              color: HomeHeaderColors.surface,
              borderRadius: BorderRadius.circular(AppDimens.radiusX10),
              border: Border.all(
                color: isFocused
                    ? LightColor.secondaryColor.withValues(alpha: 0.4)
                    : HomeHeaderColors.border,
                width: isFocused ? 1 : 0.8,
              ),
            ),
            child: Row(
              children: [
                const SizedBox(width: AppDimens.sizeX16),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  transitionBuilder: (child, animation) {
                    return ScaleTransition(scale: animation, child: child);
                  },
                  child: Icon(
                    Icons.search_rounded,
                    key: ValueKey(isFocused),
                    color: isFocused
                        ? LightColor.secondaryColor
                        : HomeHeaderColors.hint,
                    size: AppDimens.sizeX22,
                  ),
                ),
                const SizedBox(width: AppDimens.sizeX12),
                Expanded(
                  child: TextField(
                    key: fieldKey,
                    controller: controller,
                    focusNode: focusNode,
                    onChanged: onChanged,
                    textInputAction: TextInputAction.search,
                    onSubmitted: onSubmitted,
                    onTapOutside: (_) => focusNode.unfocus(),
                    cursorColor: LightColor.primaryTextColor,
                    cursorHeight: AppDimens.sizeX20,
                    cursorWidth: 1.5,
                    style: FutsalTheme.getTextTheme(context).bodyTextMedium
                        ?.copyWith(color: LightColor.primaryTextColor),
                    decoration: InputDecoration(
                      filled: false,
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.transparent),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.transparent),
                      ),
                      disabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.transparent),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.transparent),
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.transparent),
                      ),
                      hintText: hintText,

                      hintStyle: FutsalTheme.getTextTheme(context)
                          .bodyTextMedium
                          ?.copyWith(
                            color: HomeHeaderColors.hint,
                            fontWeight: FontWeight.w400,
                          ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.zero,
                      isDense: true,
                    ),
                  ),
                ),
                if (controller.text.isNotEmpty)
                  _iconButton(
                    context,
                    Icons.close_rounded,
                    onTap: onClear,
                    tooltip: clearTooltip,
                    color: LightColor.primaryTextColor,
                    bg: LightColor.greyBorderColor,
                  ),
                SizedBox(width: AppDimens.sizeX2),
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    _iconButton(
                      context,
                      Icons.tune_rounded,
                      onTap: onFilterTap,
                      tooltip: filterTooltip,
                      color: HomeHeaderColors.filterIcon,
                      bg: HomeHeaderColors.greenSoft,
                    ),
                    if (filterCount > 0)
                      Positioned(
                        right: -2,
                        top: -4,
                        child: Container(
                          padding: const EdgeInsets.all(AppDimens.sizeX4),
                          constraints: const BoxConstraints(
                            minWidth: AppDimens.sizeX16,
                            minHeight: AppDimens.sizeX16,
                          ),
                          decoration: BoxDecoration(
                            color: LightColor.redColor,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: HomeHeaderColors.surface,
                              width: 1.5,
                            ),
                          ),
                          child: Text(
                            '$filterCount',
                            textAlign: TextAlign.center,
                            style: FutsalTheme.getTextTheme(context)
                                .bodyMiniSubTitle
                                ?.copyWith(
                                  color: LightColor.inverseTextColor,
                                  fontWeight: FontWeight.w800,
                                  fontSize: AppDimens.sizeX10,
                                  height: 1,
                                ),
                          ),
                        ),
                      ),
                  ],
                ),
                SizedBox(width: AppDimens.sizeX8),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _iconButton(
    BuildContext context,
    IconData icon, {
    String? tooltip,
    VoidCallback? onTap,
    Color? color,
    Color bg = LightColor.transparentColor,
  }) {
    final Widget button = GestureDetector(
      onTap: onTap,
      child: Container(
        width: AppDimens.sizeX36,
        height: AppDimens.sizeX36,
        margin: const EdgeInsets.only(left: AppDimens.sizeX2),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppDimens.radiusX6),
        ),
        child: Icon(
          icon,
          color: color ?? context.appColors.iconMuted,
          size: AppDimens.sizeX20,
        ),
      ),
    );
    return tooltip == null ? button : Tooltip(message: tooltip, child: button);
  }
}
