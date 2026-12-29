import 'package:flutter/material.dart';
import 'package:my_portfolio_web_app/config/app_config.dart';
import 'package:my_portfolio_web_app/data/theme/app_colors.dart';
import 'package:my_portfolio_web_app/data/theme/app_theme.dart';
import 'package:my_portfolio_web_app/data/values/textstyles.dart';
import 'package:my_portfolio_web_app/modules/home/widgets/reveal.dart';

/// Centres content to the site's maximum width with responsive side gutters.
class PageWidth extends StatelessWidget {
  final Widget child;

  const PageWidth({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final gutter = AppConfig.isMobile(context) ? 20.0 : 40.0;
    return Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints:
            BoxConstraints(maxWidth: AppConfig.maxContentWidth + gutter * 2),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: gutter),
          child: SizedBox(width: double.infinity, child: child),
        ),
      ),
    );
  }
}

/// A page section: hairline on top, serif heading, then content.
class Section extends StatelessWidget {
  final String heading;
  final Widget child;

  const Section({super.key, required this.heading, required this.child});

  @override
  Widget build(BuildContext context) {
    final mobile = AppConfig.isMobile(context);
    return Column(
      children: [
        const Divider(),
        PageWidth(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: mobile ? 64 : 112),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Reveal(
                  child: Semantics(
                    header: true,
                    child: Text(
                      heading,
                      style: context.textStyles.display(mobile ? 34 : 48),
                    ),
                  ),
                ),
                SizedBox(height: mobile ? 32 : 56),
                Reveal(child: child),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Text link with a trailing arrow that opens an external page.
class ArrowLink extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const ArrowLink({super.key, required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 8),
        minimumSize: const Size(0, 40),
      ).merge(Theme.of(context).textButtonTheme.style),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: Text(label)),
          const SizedBox(width: 8),
          const Icon(Icons.north_east, size: 15),
        ],
      ),
    );
  }
}

/// A name that is itself the link: it lights up and its arrow lifts on hover.
class NameLink extends StatefulWidget {
  final String name;
  final TextStyle style;
  final VoidCallback onPressed;

  const NameLink({
    super.key,
    required this.name,
    required this.style,
    required this.onPressed,
  });

  @override
  State<NameLink> createState() => _NameLinkState();
}

class _NameLinkState extends State<NameLink> {
  bool _active = false;

  @override
  Widget build(BuildContext context) {
    final size = widget.style.fontSize! * 0.75;
    return Semantics(
      link: true,
      child: InkWell(
        onTap: widget.onPressed,
        onHover: (value) => setState(() => _active = value),
        onFocusChange: (value) => setState(() => _active = value),
        hoverColor: Colors.transparent,
        child: Text.rich(
          TextSpan(
            text: widget.name,
            children: [
              WidgetSpan(
                alignment: PlaceholderAlignment.middle,
                child: Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: AnimatedSlide(
                    offset: _active ? const Offset(0.15, -0.15) : Offset.zero,
                    duration: const Duration(milliseconds: 160),
                    child: Icon(
                      Icons.north_east,
                      size: size,
                      color: _active ? context.colors.accent : context.colors.textMuted,
                    ),
                  ),
                ),
              ),
            ],
          ),
          style: widget.style
              .copyWith(color: _active ? context.colors.accent : context.colors.text),
        ),
      ),
    );
  }
}

/// Small square logo tile; the logos are all made for light backgrounds.
class LogoTile extends StatelessWidget {
  final String asset;
  final double size;

  const LogoTile({super.key, required this.asset, this.size = 44});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: AppTheme.radius,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: context.colors.border),
          borderRadius: AppTheme.radius,
        ),
        padding: const EdgeInsets.all(2),
        child: Image.asset(
          asset,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.medium,
          excludeFromSemantics: true,
        ),
      ),
    );
  }
}
