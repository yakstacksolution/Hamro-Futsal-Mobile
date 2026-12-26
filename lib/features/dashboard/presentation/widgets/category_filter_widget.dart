import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hamro_futsal/core/theme/app_colors.dart';
import 'package:hamro_futsal/core/theme/futsal_theme.dart';
import 'package:hamro_futsal/core/utils/dimens.dart';
import 'package:hamro_futsal/features/dashboard/presentation/widgets/home_header_style.dart';
import 'package:hamro_futsal/features/dashboard/presentation/widgets/loading/tab_selection_loading.dart';
import 'package:hamro_futsal/features/public/data/model/category_filter_model.dart';
import 'package:hamro_futsal/features/public/presentation/bloc/category_filter/category_filter_bloc.dart';

class CategoryFilterWidget extends StatelessWidget {
  const CategoryFilterWidget({
    super.key,
    this.selectedFilterIds = const <int>{},
    this.onSelectionChanged,
    this.horizontalPadding = 0,
  });

  final Set<int> selectedFilterIds;
  final ValueChanged<Set<int>>? onSelectionChanged;

  /// Page margin. Inside the scroll view, so chips slide to the screen edge.
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CategoryFilterBloc, CategoryFilterState>(
      builder: (BuildContext context, CategoryFilterState state) {
        if (state.status == CategoryFilterStatus.loading ||
            state.status == CategoryFilterStatus.idle) {
          return TabSelectionLoading(horizontalPadding: horizontalPadding);
        }

        if (state.status == CategoryFilterStatus.success) {
          return _CategoryFilterRow(
            filters: state.filters,
            selectedFilterIds: selectedFilterIds,
            onSelectionChanged: onSelectionChanged,
            horizontalPadding: horizontalPadding,
          );
        }

        return const SizedBox.shrink();
      },
    );
  }
}

class _CategoryFilterRow extends StatefulWidget {
  const _CategoryFilterRow({
    required this.filters,
    required this.selectedFilterIds,
    required this.horizontalPadding,
    this.onSelectionChanged,
  });

  final List<CategoryFilterModel> filters;
  final double horizontalPadding;
  final Set<int> selectedFilterIds;
  final ValueChanged<Set<int>>? onSelectionChanged;

  @override
  State<_CategoryFilterRow> createState() => _CategoryFilterRowState();
}

class _CategoryFilterRowState extends State<_CategoryFilterRow> {
  @override
  Widget build(BuildContext context) {
    return _buildFilterRow();
  }

  /// The backend's "All" row. It means no category, so it is what is selected
  /// when nothing else is, and picking it clears the others.
  static bool _isAll(CategoryFilterModel filter) =>
      filter.slug.trim().toLowerCase() == 'all' ||
      filter.title.trim().toLowerCase() == 'all';

  bool _isSelected(CategoryFilterModel filter) => _isAll(filter)
      ? widget.selectedFilterIds.isEmpty
      : widget.selectedFilterIds.contains(int.tryParse(filter.id));

  void _toggle(CategoryFilterModel filter) {
    if (_isAll(filter)) {
      if (widget.selectedFilterIds.isNotEmpty) {
        widget.onSelectionChanged?.call(const <int>{});
      }
      return;
    }
    final int? id = int.tryParse(filter.id);
    if (id == null) return;

    final Set<int> next = <int>{...widget.selectedFilterIds};
    if (next.contains(id)) {
      next.remove(id);
    } else {
      next.add(id);
    }
    widget.onSelectionChanged?.call(next);
  }

  Widget _buildFilterRow() {
    return SizedBox(
      height: 35,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.symmetric(horizontal: widget.horizontalPadding),
        separatorBuilder: (_, _) => const SizedBox(width: AppDimens.sizeX8),
        itemCount: widget.filters.length,
        itemBuilder: (BuildContext context, int i) {
          final bool selected = _isSelected(widget.filters[i]);
          return Semantics(
            button: true,
            selected: selected,
            child: GestureDetector(
              onTap: () {
                HapticFeedback.selectionClick();
                _toggle(widget.filters[i]);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                alignment: Alignment.center,
                // Keeps a short name, such as "All", a pill and not a circle.
                constraints: const BoxConstraints(minWidth: 54),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimens.paddingX14,
                ),
                decoration: BoxDecoration(
                  color: selected
                      ? LightColor.secondaryColor
                      : HomeHeaderColors.surface,
                  borderRadius: BorderRadius.circular(AppDimens.radiusX18),
                  border: Border.all(
                    color: selected
                        ? LightColor.secondaryColor
                        : HomeHeaderColors.border,
                  ),
                ),
                child: Text(
                  widget.filters[i].title,
                  maxLines: 1,
                  // The row has a fixed height, so its text can only grow so far.
                  textScaler: MediaQuery.textScalerOf(
                    context,
                  ).clamp(maxScaleFactor: 1.3),
                  style: FutsalTheme.getTextTheme(context).bodyTextMedium
                      ?.copyWith(
                        fontSize: 12.5,
                        height: 1.2,
                        fontWeight: FontWeight.w500,
                        color: selected
                            ? LightColor.onBrandSurface
                            : HomeHeaderColors.inkMuted,
                      ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
