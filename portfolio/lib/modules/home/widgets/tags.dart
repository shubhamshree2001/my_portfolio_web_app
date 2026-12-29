import 'package:flutter/material.dart';
import 'package:my_portfolio_web_app/data/theme/app_colors.dart';
import 'package:my_portfolio_web_app/data/theme/app_theme.dart';
import 'package:my_portfolio_web_app/data/values/textstyles.dart';

/// A wrapping row of small technology or topic labels.
class Tags extends StatelessWidget {
  final List<String> labels;

  const Tags(this.labels, {super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final label in labels)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: context.colors.accent.withValues(alpha: 0.1),
              borderRadius: AppTheme.radius,
            ),
            child: Text(
              label,
              style: context.textStyles.meta.copyWith(color: context.colors.accent),
            ),
          ),
      ],
    );
  }
}
