import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:my_portfolio_web_app/data/network/utils/helper/urls.dart';
import 'package:my_portfolio_web_app/data/theme/app_colors.dart';
import 'package:my_portfolio_web_app/data/theme/app_theme.dart';
import 'package:my_portfolio_web_app/data/values/textstyles.dart';
import 'package:my_portfolio_web_app/modules/home/bloc/home_cubit.dart';

/// A single-colour brand icon that follows the surrounding [IconTheme].
class BrandIcon extends StatelessWidget {
  /// One of the SVGs in AppImages.
  final String asset;
  final double size;

  const BrandIcon(this.asset, {super.key, this.size = 18});

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      asset,
      width: size,
      height: size,
      excludeFromSemantics: true,
      colorFilter: ColorFilter.mode(
        IconTheme.of(context).color ?? context.colors.text,
        BlendMode.srcIn,
      ),
    );
  }
}

/// Links to every social profile, as icons or as icon-and-name buttons.
class SocialLinks extends StatelessWidget {
  final bool showNames;

  const SocialLinks({super.key, this.showNames = false});

  @override
  Widget build(BuildContext context) {
    final open = context.read<HomeCubit>().openWebUrls;
    return Wrap(
      spacing: showNames ? 10 : 4,
      runSpacing: 10,
      children: [
        for (final MapEntry(key: name, value: (:url, :icon)) in URLs.socials.entries)
          if (showNames)
            OutlinedButton.icon(
              onPressed: () => open(url),
              icon: BrandIcon(icon, size: 16),
              label: Text(name),
              style: ButtonStyle(
                backgroundColor:
                    WidgetStatePropertyAll(context.colors.surface),
                foregroundColor: _hoverColor(context, context.colors.text),
                iconColor: _hoverColor(context, context.colors.text),
                side: WidgetStatePropertyAll(
                    BorderSide(color: context.colors.border)),
                padding: const WidgetStatePropertyAll(
                    EdgeInsets.symmetric(horizontal: 14, vertical: 14)),
                minimumSize: const WidgetStatePropertyAll(Size.zero),
                shape: WidgetStatePropertyAll(RoundedRectangleBorder(
                    borderRadius: AppTheme.radius)),
                textStyle: WidgetStatePropertyAll(
                    context.textStyles.label.copyWith(fontSize: 14)),
              ),
            )
          else
            IconButton(
              onPressed: () => open(url),
              tooltip: name,
              icon: BrandIcon(icon, size: 20),
              style: ButtonStyle(
                foregroundColor: _hoverColor(context, context.colors.textMuted),
                minimumSize: const WidgetStatePropertyAll(Size.square(44)),
              ),
            ),
      ],
    );
  }

  static WidgetStateProperty<Color> _hoverColor(BuildContext context, Color idle) =>
      WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.focused)
            ? context.colors.accent
            : idle,
      );
}
