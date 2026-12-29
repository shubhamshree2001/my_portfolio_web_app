import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_portfolio_web_app/config/app_config.dart';
import 'package:my_portfolio_web_app/data/network/utils/helper/urls.dart';
import 'package:my_portfolio_web_app/data/theme/app_colors.dart';
import 'package:my_portfolio_web_app/data/theme/theme_cubit.dart';
import 'package:my_portfolio_web_app/data/values/app_images.dart';
import 'package:my_portfolio_web_app/data/values/strings_constants.dart';
import 'package:my_portfolio_web_app/modules/home/bloc/home_cubit.dart';
import 'package:my_portfolio_web_app/modules/home/widgets/section.dart';

class TopNav extends StatefulWidget {
  final VoidCallback onHome;
  final Map<String, VoidCallback> links;

  /// Label of the section currently in view, if any.
  final String? active;

  const TopNav({
    super.key,
    required this.onHome,
    required this.links,
    this.active,
  });

  @override
  State<TopNav> createState() => _TopNavState();
}

class _TopNavState extends State<TopNav> {
  bool _menuOpen = false;

  @override
  Widget build(BuildContext context) {
    final compact =
        MediaQuery.sizeOf(context).width < AppConfig.desktopBreakpoint;
    void openResume() =>
        context.read<HomeCubit>().openWebUrls(URLs.resumeLink);

    return Column(
      children: [
        PageWidth(
          child: SizedBox(
            height: 64,
            child: Row(
              children: [
                IconButton(
                  tooltip: Strings.backToTop,
                  onPressed: widget.onHome,
                  padding: EdgeInsets.zero,
                  icon: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      image: const DecorationImage(
                        image: AssetImage(AppImages.avatar),
                        fit: BoxFit.cover,
                        filterQuality: FilterQuality.medium,
                      ),
                      border: Border.all(color: context.colors.border),
                    ),
                  ),
                ),
                const Spacer(),
                if (compact) ...[
                  const _ThemeToggle(),
                  IconButton(
                    tooltip: _menuOpen ? 'Close menu' : 'Open menu',
                    onPressed: () => setState(() => _menuOpen = !_menuOpen),
                    icon: Icon(_menuOpen ? Icons.close : Icons.menu),
                  ),
                ] else ...[
                  for (final link in widget.links.entries)
                    Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: TextButton(
                        onPressed: link.value,
                        style: link.key == widget.active
                            ? TextButton.styleFrom(
                                foregroundColor: context.colors.accent)
                            : null,
                        child: Text(link.key),
                      ),
                    ),
                  const _ThemeToggle(),
                  const SizedBox(width: 12),
                  FilledButton(
                    onPressed: openResume,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 18, vertical: 14),
                    ),
                    child: const Text(Strings.resume),
                  ),
                ],
              ],
            ),
          ),
        ),
        const Divider(),
        if (compact && _menuOpen) ...[
          PageWidth(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final link in {
                    ...widget.links,
                    Strings.resume: openResume,
                  }.entries)
                    TextButton(
                      onPressed: () {
                        setState(() => _menuOpen = false);
                        // Scroll once the menu has closed and layout settled.
                        WidgetsBinding.instance
                            .addPostFrameCallback((_) => link.value());
                      },
                      style: const ButtonStyle(
                        alignment: Alignment.centerLeft,
                        padding: WidgetStatePropertyAll(EdgeInsets.zero),
                        minimumSize: WidgetStatePropertyAll(Size(0, 48)),
                      ),
                      child: Text(link.key),
                    ),
                ],
              ),
            ),
          ),
          const Divider(),
        ],
      ],
    );
  }
}

/// Shows the mode you would switch to: a sun in dark mode, a moon in light.
class _ThemeToggle extends StatelessWidget {
  const _ThemeToggle();

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return IconButton(
      tooltip: dark ? Strings.useLightMode : Strings.useDarkMode,
      onPressed: () => context.read<ThemeCubit>().pick(dark: !dark),
      icon: AnimatedSwitcher(
        duration: MediaQuery.disableAnimationsOf(context)
            ? Duration.zero
            : const Duration(milliseconds: 250),
        transitionBuilder: (child, animation) => RotationTransition(
          turns: Tween(begin: 0.75, end: 1.0).animate(animation),
          child: FadeTransition(opacity: animation, child: child),
        ),
        child: Icon(
          dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          key: ValueKey(dark),
          size: 20,
        ),
      ),
    );
  }
}
