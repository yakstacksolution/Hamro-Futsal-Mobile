import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hamro_futsal/core/helper/recent_search_store.dart';
import 'package:hamro_futsal/core/theme/app_colors.dart';
import 'package:hamro_futsal/core/theme/futsal_theme.dart';
import 'package:hamro_futsal/core/utils/dimens.dart';
import 'package:hamro_futsal/core/utils/string_constants.dart';
import 'package:hamro_futsal/features/dashboard/presentation/widgets/home_header_style.dart';
import 'package:hamro_futsal/features/dashboard/presentation/widgets/home_search_field.dart';

class ExpandableFocusSearchBar extends StatefulWidget {
  final ValueChanged<String>? onChanged;

  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onFilterTap;
  final int filterCount;

  const ExpandableFocusSearchBar({
    super.key,
    this.onChanged,
    this.onSubmitted,
    this.onFilterTap,
    this.filterCount = 0,
  });

  @override
  State<ExpandableFocusSearchBar> createState() =>
      _ExpandableFocusSearchBarState();
}

class _ExpandableFocusSearchBarState extends State<ExpandableFocusSearchBar>
    with SingleTickerProviderStateMixin {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  /// The term the venue list is currently searched by.
  String _applied = '';

  late final AnimationController _expandController;
  late final Animation<double> _expandAnimation;

  final RecentSearchStore _recentStore = RecentSearchStore.instance;

  @override
  void initState() {
    super.initState();
    _recentStore.load();
    _expandController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _expandAnimation = CurvedAnimation(
      parent: _expandController,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );

    _focusNode.addListener(() {
      if (_focusNode.hasFocus) {
        _expandController.forward();
      } else {
        _expandController.reverse();
      }
    });

    _controller.addListener(() {
      final hasText = _controller.text.isNotEmpty;
      // Emptying the field ends the search, whether by the clear button or by
      // deleting the text.
      if (!hasText && _applied.isNotEmpty) _apply('');
      widget.onChanged?.call(_controller.text);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    _expandController.dispose();
    super.dispose();
  }

  void _apply(String term) {
    _applied = term;
    widget.onSubmitted?.call(term);
  }

  void _submit(String raw) {
    final String term = raw.trim();
    if (term.isNotEmpty) {
      _recentStore.add(term);
      if (_controller.text != term) {
        _controller.text = term;
        _controller.selection = TextSelection.fromPosition(
          TextPosition(offset: term.length),
        );
      }
    }
    _focusNode.unfocus();
    _apply(term);
  }

  void _clear() {
    HapticFeedback.lightImpact();
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    // Groups the field with its buttons and recent searches, so that only a tap
    // outside all of them closes the keyboard.
    return TextFieldTapRegion(
      child: Column(
        children: [
          HomeSearchField(
            controller: _controller,
            focusNode: _focusNode,
            hintText: StringConstants.whereDoYouWantToPlay,
            onSubmitted: _submit,
            onClear: _clear,
            onFilterTap: widget.onFilterTap,
            filterCount: widget.filterCount,
          ),

          SizeTransition(
            sizeFactor: _expandAnimation,
            child: FadeTransition(
              opacity: _expandAnimation,
              child: ValueListenableBuilder<List<String>>(
                valueListenable: _recentStore.searches,
                builder: (context, recents, _) {
                  if (recents.isEmpty) return const SizedBox.shrink();
                  return Container(
                    margin: const EdgeInsets.only(top: AppDimens.sizeX8),
                    padding: const EdgeInsets.all(AppDimens.paddingX16),
                    decoration: BoxDecoration(
                      color: HomeHeaderColors.surface,
                      borderRadius: BorderRadius.circular(AppDimens.radiusX14),
                      boxShadow: [
                        BoxShadow(
                          color: LightColor.shadowOf(0.04),
                          blurRadius: AppDimens.radiusX6,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              StringConstants.recentSearches,
                              style: FutsalTheme.getTextTheme(context)
                                  .bodyTextMedium
                                  ?.copyWith(
                                    color: LightColor.secondaryTextColor,
                                  ),
                            ),
                            GestureDetector(
                              onTap: _recentStore.clear,
                              child: Text(
                                StringConstants.clearAll,
                                style: FutsalTheme.getTextTheme(context)
                                    .bodyTextSmall
                                    ?.copyWith(color: LightColor.redColor),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppDimens.sizeX12),
                        ...recents.map((s) => _buildRecentItem(s)),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentItem(String text) {
    return GestureDetector(
      onTap: () => _submit(text),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppDimens.sizeX10),

        child: Row(
          children: [
            Icon(
              Icons.history_rounded,
              color: LightColor.iconGrey,
              size: AppDimens.sizeX18,
            ),
            const SizedBox(width: AppDimens.sizeX12),
            Expanded(
              child: Text(
                text,
                style: FutsalTheme.getTextTheme(context).bodyTextSmall,
              ),
            ),
            GestureDetector(
              onTap: () {
                HapticFeedback.lightImpact();
                _recentStore.remove(text);
              },
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: EdgeInsets.all(AppDimens.sizeX4),
                child: Icon(
                  Icons.close_rounded,
                  color: LightColor.iconGrey,
                  size: AppDimens.sizeX16,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
