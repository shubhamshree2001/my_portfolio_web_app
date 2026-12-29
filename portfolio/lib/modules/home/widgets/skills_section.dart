import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_portfolio_web_app/config/app_config.dart';
import 'package:my_portfolio_web_app/data/theme/app_colors.dart';
import 'package:my_portfolio_web_app/data/theme/app_theme.dart';
import 'package:my_portfolio_web_app/data/values/strings_constants.dart';
import 'package:my_portfolio_web_app/data/values/textstyles.dart';
import 'package:my_portfolio_web_app/modules/home/bloc/home_cubit.dart';
import 'package:my_portfolio_web_app/modules/home/widgets/section.dart';
import 'package:my_portfolio_web_app/modules/home/widgets/social_links.dart';

/// Skills by category. Picking one shows the products it was used in.
class SkillsSection extends StatefulWidget {
  const SkillsSection({super.key});

  @override
  State<SkillsSection> createState() => _SkillsSectionState();
}

class _SkillsSectionState extends State<SkillsSection> {
  String _selected = 'Flutter';

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HomeCubit>();
    final desktop = AppConfig.isDesktop(context);
    final mobile = AppConfig.isMobile(context);

    final groups = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final MapEntry(key: group, value: skills)
            in cubit.skillGroups.entries) ...[
          const Divider(),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Flex(
              direction: mobile ? Axis.vertical : Axis.horizontal,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: mobile ? null : 170,
                  child: Padding(
                    padding: EdgeInsets.only(
                        top: mobile ? 0 : 9, bottom: mobile ? 14 : 0),
                    child: Text(group, style: context.textStyles.meta),
                  ),
                ),
                Flexible(
                  flex: mobile ? 0 : 1,
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      for (final MapEntry(key: skill, value: icon)
                          in skills.entries)
                        _SkillChip(
                          name: skill,
                          icon: icon,
                          selected: skill == _selected,
                          onSelect: cubit.productsUsing(skill).isEmpty
                              ? null
                              : () => setState(() => _selected = skill),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
        const Divider(),
      ],
    );

    final panel = _UsedInPanel(
      skill: _selected,
      products: cubit.productsUsing(_selected),
    );

    return Section(
      heading: Strings.skills,
      child: desktop
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 8, child: groups),
                const SizedBox(width: 56),
                Expanded(flex: 5, child: panel),
              ],
            )
          : Column(children: [panel, const SizedBox(height: 32), groups]),
    );
  }
}

class _SkillChip extends StatelessWidget {
  final String name;
  final String? icon;
  final bool selected;

  /// Null when there is no listed product to show for this skill.
  final VoidCallback? onSelect;

  const _SkillChip({
    required this.name,
    required this.icon,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected
        ? context.colors.onAccent
        : onSelect == null
            ? context.colors.textMuted
            : context.colors.text;
    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            IconTheme(
              data: IconThemeData(color: color),
              child: BrandIcon(icon!, size: 16),
            ),
            const SizedBox(width: 9),
          ],
          Flexible(
            child: Text(
              name,
              style: context.textStyles.label.copyWith(fontSize: 14, color: color),
            ),
          ),
        ],
      ),
    );
    return Semantics(
      selected: selected,
      child: Material(
        color: selected
            ? context.colors.accent
            : onSelect == null
                ? Colors.transparent
                : context.colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: AppTheme.radius,
          side: BorderSide(
            color: selected
                ? context.colors.accent
                : onSelect == null
                    ? context.colors.border
                    : context.colors.borderStrong,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: onSelect == null
            ? content
            : InkWell(
                onTap: onSelect,
                onHover: (hovering) {
                  if (hovering) onSelect!();
                },
                child: content,
              ),
      ),
    );
  }
}

class _UsedInPanel extends StatelessWidget {
  final String skill;
  final List<({String product, String company})> products;

  const _UsedInPanel({required this.skill, required this.products});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      // Tall enough for the longest list, so the page never jumps.
      constraints: const BoxConstraints(minHeight: 372),
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: context.colors.surface,
        border: Border.all(color: context.colors.border),
        borderRadius: AppTheme.radius,
      ),
      child: AnimatedSwitcher(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 180),
        layoutBuilder: (current, previous) => Stack(
          alignment: Alignment.topLeft,
          children: [...previous, if (current != null) current],
        ),
        child: Column(
          key: ValueKey(skill),
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(Strings.skillsHint, style: context.textStyles.meta),
            const SizedBox(height: 16),
            Text(skill, style: context.textStyles.display(34)),
            const SizedBox(height: 20),
            for (final use in products) ...[
              const Divider(),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 9),
                child: Row(
                  children: [
                    Expanded(
                        child: Text(use.product, style: context.textStyles.label)),
                    Text(use.company, style: context.textStyles.meta),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
