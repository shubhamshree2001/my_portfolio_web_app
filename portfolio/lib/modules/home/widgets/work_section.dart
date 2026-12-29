import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_portfolio_web_app/config/app_config.dart';
import 'package:my_portfolio_web_app/data/theme/app_colors.dart';
import 'package:my_portfolio_web_app/data/values/strings_constants.dart';
import 'package:my_portfolio_web_app/data/values/textstyles.dart';
import 'package:my_portfolio_web_app/modules/home/bloc/home_cubit.dart';
import 'package:my_portfolio_web_app/modules/home/widgets/hover_focus_list.dart';
import 'package:my_portfolio_web_app/modules/home/widgets/section.dart';
import 'package:my_portfolio_web_app/modules/home/widgets/tags.dart';

class WorkSection extends StatelessWidget {
  const WorkSection({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HomeCubit>();
    return Section(
      heading: Strings.workExp,
      child: HoverFocusList(
        children: [
          for (final job in cubit.experienceItems)
            _JobRow(job: job, onOpen: cubit.openWebUrls),
        ],
      ),
    );
  }
}

class _JobRow extends StatelessWidget {
  final Map<String, dynamic> job;
  final void Function(String url) onOpen;

  const _JobRow({required this.job, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final duration = (job['duration'] as String).replaceAll(RegExp('[()]'), '');
    final when = Text(
      '$duration\n${job['location']}',
      style: context.textStyles.meta,
    );

    final appList = job['apps'] as List<Map<String, dynamic>>;
    final skills = {
      for (final app in appList) ...app['skills'] as List<String>,
    }.toList();

    final company = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LogoTile(asset: job['companyLogo'] as String),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              NameLink(
                name: job['companyName'] as String,
                style: context.textStyles.title,
                onPressed: () => onOpen(job['organizationUrls'] as String),
              ),
              const SizedBox(height: 6),
              Text(job['role'] as String, style: context.textStyles.label),
              const SizedBox(height: 12),
              Tags(skills),
            ],
          ),
        ),
      ],
    );

    final apps = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (index, app) in appList.indexed) ...[
          if (index > 0) const SizedBox(height: 24),
          if (app['appLink'] case final String link)
            NameLink(
              name: app['appName'] as String,
              style: context.textStyles.label.copyWith(fontSize: 16),
              onPressed: () => onOpen(link),
            )
          else
            Text(app['appName'] as String,
                style: context.textStyles.label.copyWith(fontSize: 16)),
          const SizedBox(height: 6),
          Text(app['appDescription'] as String, style: context.textStyles.body),
        ],
      ],
    );

    if (!AppConfig.isDesktop(context)) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            when,
            const SizedBox(height: 20),
            company,
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.only(left: 20),
              decoration: BoxDecoration(
                border: Border(left: BorderSide(color: context.colors.border)),
              ),
              child: apps,
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 220, child: when),
          Expanded(child: company),
          const SizedBox(width: 64),
          Expanded(child: apps),
        ],
      ),
    );
  }
}
