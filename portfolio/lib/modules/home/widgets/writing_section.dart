import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_portfolio_web_app/config/app_config.dart';
import 'package:my_portfolio_web_app/data/network/utils/helper/urls.dart';
import 'package:my_portfolio_web_app/data/theme/app_colors.dart';
import 'package:my_portfolio_web_app/data/theme/app_theme.dart';
import 'package:my_portfolio_web_app/data/values/strings_constants.dart';
import 'package:my_portfolio_web_app/data/values/textstyles.dart';
import 'package:my_portfolio_web_app/modules/home/bloc/home_cubit.dart';
import 'package:my_portfolio_web_app/modules/home/widgets/hover_focus_list.dart';
import 'package:my_portfolio_web_app/modules/home/widgets/section.dart';
import 'package:my_portfolio_web_app/modules/home/widgets/tags.dart';

class WritingSection extends StatelessWidget {
  const WritingSection({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HomeCubit>();
    return Section(
      heading: Strings.writing,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HoverFocusList(
            children: [
              for (final article in cubit.articleItems)
                _ArticleRow(
                  article: article,
                  onOpen: () => cubit.openWebUrls(article['url'] as String),
                ),
            ],
          ),
          const Divider(),
          const SizedBox(height: 24),
          ArrowLink(
            label: Strings.allArticles,
            onPressed: () => cubit.openWebUrls(URLs.mediumLink),
          ),
        ],
      ),
    );
  }
}

class _ArticleRow extends StatefulWidget {
  final Map<String, dynamic> article;
  final VoidCallback onOpen;

  const _ArticleRow({required this.article, required this.onOpen});

  @override
  State<_ArticleRow> createState() => _ArticleRowState();
}

class _ArticleRowState extends State<_ArticleRow> {
  bool _active = false;

  @override
  Widget build(BuildContext context) {
    final desktop = AppConfig.isDesktop(context);
    final color = _active ? context.colors.accent : context.colors.text;
    final date =
        Text(widget.article['date'] as String, style: context.textStyles.meta);
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.article['title'] as String,
          style: context.textStyles.title.copyWith(color: color),
        ),
        const SizedBox(height: 12),
        Text(widget.article['summary'] as String, style: context.textStyles.body),
        const SizedBox(height: 16),
        Tags(widget.article['tags'] as List<String>),
      ],
    );
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        borderRadius: AppTheme.radius,
        onTap: widget.onOpen,
        onHover: (value) => setState(() => _active = value),
        onFocusChange: (value) => setState(() => _active = value),
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: desktop ? 40 : 32),
          child: desktop
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 220, child: date),
                    Expanded(child: details),
                    const SizedBox(width: 64),
                    AnimatedSlide(
                      offset: _active ? const Offset(0.2, -0.2) : Offset.zero,
                      duration: const Duration(milliseconds: 200),
                      child: Icon(Icons.north_east, color: color),
                    ),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [date, const SizedBox(height: 12), details],
                ),
        ),
      ),
    );
  }
}
