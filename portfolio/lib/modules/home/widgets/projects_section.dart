import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_portfolio_web_app/config/app_config.dart';
import 'package:my_portfolio_web_app/data/theme/app_colors.dart';
import 'package:my_portfolio_web_app/data/theme/app_theme.dart';
import 'package:my_portfolio_web_app/data/values/strings_constants.dart';
import 'package:my_portfolio_web_app/data/values/textstyles.dart';
import 'package:my_portfolio_web_app/modules/home/bloc/home_cubit.dart';
import 'package:my_portfolio_web_app/modules/home/widgets/section.dart';
import 'package:my_portfolio_web_app/modules/home/widgets/tilt.dart';

class ProjectsSection extends StatelessWidget {
  const ProjectsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HomeCubit>();
    final cards = [
      for (final project in cubit.projectItems)
        Tilt(
          borderRadius: AppTheme.radius,
          child: _ProjectCard(
            project: project,
            onOpen: () => cubit.openWebUrls(project['projectUrl']!),
          ),
        ),
    ];
    return Section(
      heading: Strings.projects,
      child: AppConfig.isDesktop(context)
          ? IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (index, card) in cards.indexed) ...[
                    if (index > 0) const SizedBox(width: 24),
                    Expanded(child: card),
                  ],
                ],
              ),
            )
          : Column(
              children: [
                for (final (index, card) in cards.indexed) ...[
                  if (index > 0) const SizedBox(height: 24),
                  card,
                ],
              ],
            ),
    );
  }
}

class _ProjectCard extends StatefulWidget {
  final Map<String, String> project;
  final VoidCallback onOpen;

  const _ProjectCard({required this.project, required this.onOpen});

  @override
  State<_ProjectCard> createState() => _ProjectCardState();
}

class _ProjectCardState extends State<_ProjectCard> {
  bool _active = false;

  @override
  Widget build(BuildContext context) {
    final image = AspectRatio(
      aspectRatio: 1170 / 936,
      child: Image.asset(
        widget.project['iconPath']!,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.medium,
        excludeFromSemantics: true,
      ),
    );
    final details = Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.project['title']!, style: context.textStyles.title),
          const SizedBox(height: 12),
          Text(widget.project['projectDescription']!,
              style: context.textStyles.body),
          const SizedBox(height: 20),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                Strings.viewCode,
                style: context.textStyles.label.copyWith(
                  color: _active ? context.colors.accent : context.colors.text,
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.north_east,
                size: 15,
                color: _active ? context.colors.accent : context.colors.text,
              ),
            ],
          ),
        ],
      ),
    );
    final sideBySide =
        !AppConfig.isMobile(context) && !AppConfig.isDesktop(context);

    return Material(
      color: context.colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: AppTheme.radius,
        side: BorderSide(color: _active ? context.colors.accent : context.colors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: widget.onOpen,
        onHover: (value) => setState(() => _active = value),
        onFocusChange: (value) => setState(() => _active = value),
        child: sideBySide
            ? Row(
                children: [
                  Expanded(flex: 2, child: image),
                  Expanded(flex: 3, child: details),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [image, details],
              ),
      ),
    );
  }
}
