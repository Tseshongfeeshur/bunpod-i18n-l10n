import 'package:bunpod/bunpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:motor/motor.dart';

class ExploreCategoryChips extends StatelessWidget {
  const ExploreCategoryChips({
    super.key,
    required this.categories,
    required this.selected,
    required this.onSelected,
  });

  final List<Category> categories;
  final Category? selected;
  final ValueChanged<Category?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const .symmetric(horizontal: 16),
        children: [
          _Chip(
            label: context.l10n.all,
            selected: selected == null,
            onTap: () => onSelected(null),
          ),
          for (final Category category in categories)
            _Chip(
              label: switch (category.id) {
                1303 => context.l10n.categoryComedy,
                1489 => context.l10n.categoryNews,
                1488 => context.l10n.categoryTrueCrime,
                1545 => context.l10n.categorySports,
                1321 => context.l10n.categoryBusiness,
                1324 => context.l10n.categorySocietyCulture,
                1318 => context.l10n.categoryTechnology,
                1533 => context.l10n.categoryScience,
                1512 => context.l10n.categoryHealthFitness,
                1487 => context.l10n.categoryHistory,
                1304 => context.l10n.categoryEducation,
                1309 => context.l10n.categoryTvFilm,
                1310 => context.l10n.categoryMusic,
                1301 => context.l10n.categoryArts,
                1483 => context.l10n.categoryFiction,
                1502 => context.l10n.categoryLeisure,
                1314 => context.l10n.categoryReligion,
                1305 => context.l10n.categoryKidsFamily,
                1511 => context.l10n.categoryGovernment,
                _ => category.name ?? '',
              },
              selected: category.id == selected?.id,
              onTap: () => onSelected(category),
            ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;
    final TextTheme tt = Theme.of(context).textTheme;

    return Padding(
      padding: const .only(right: 8),
      child: SingleMotionBuilder(
        motion: const MaterialSpringMotion.standardSpatialFast(),
        value: selected ? 1.0 : 0.0,
        builder: (context, t, _) {
          final double tc = t.clamp(0.0, 1.0);

          return Material(
            color: Color.lerp(cs.surfaceContainerHigh, cs.primary, tc),
            shape: RoundedRectangleBorder(
              borderRadius: .circular(12 + 8 * t),
            ),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: .symmetric(horizontal: 16),
                child: Center(
                  child: Text(
                    label,
                    style: tt.labelLarge?.copyWith(
                      color: Color.lerp(cs.onSurfaceVariant, cs.onPrimary, tc),
                      fontWeight: FontWeight.w600,
                    ),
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
