import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_portfolio_web_app/config/app_config.dart';
import 'package:my_portfolio_web_app/data/network/utils/helper/urls.dart';
import 'package:my_portfolio_web_app/data/theme/app_colors.dart';
import 'package:my_portfolio_web_app/data/values/strings_constants.dart';
import 'package:my_portfolio_web_app/data/values/textstyles.dart';
import 'package:my_portfolio_web_app/modules/home/bloc/home_cubit.dart';
import 'package:my_portfolio_web_app/modules/home/widgets/dot_field.dart';
import 'package:my_portfolio_web_app/modules/home/widgets/reveal.dart';
import 'package:my_portfolio_web_app/modules/home/widgets/section.dart';
import 'package:my_portfolio_web_app/modules/home/widgets/social_links.dart';
import 'package:my_portfolio_web_app/modules/home/widgets/terminal.dart';
import 'package:my_portfolio_web_app/modules/home/widgets/typed_greeting.dart';

class HeroSection extends StatelessWidget {
  final Map<String, VoidCallback> sections;

  const HeroSection({super.key, required this.sections});

  static const _name = '${Strings.name}.';

  /// Entrance order; starts as the loading screen in web/index.html fades.
  static Duration _stagger(int step) =>
      Duration(milliseconds: 350 + step * 110);

  @override
  Widget build(BuildContext context) {
    final mobile = AppConfig.isMobile(context);
    final desktop = AppConfig.isDesktop(context);
    final headline = context.textStyles.display(
      switch (MediaQuery.sizeOf(context).width) {
        >= 1400 => 70,
        >= 1280 => 64,
        >= AppConfig.mobileBreakpoint => 52,
        >= 360 => 40,
        _ => 34,
      },
    );

    final intro = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          header: true,
          label: '${Strings.heroGreeting} $_name ${Strings.heroRole}',
          excludeSemantics: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TypedGreeting(
                greeting: Strings.heroGreeting,
                greetingStyle: context.textStyles.title
                    .copyWith(fontSize: mobile ? 22 : 28),
                name: _name,
                nameStyle: headline,
                gap: mobile ? 6 : 10,
              ),
              Reveal(
                delay: _stagger(0),
                child: Text(
                  Strings.heroRole,
                  style: headline.copyWith(color: context.colors.accent),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: mobile ? 24 : 32),
        Reveal(
          delay: _stagger(1),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Text(
              Strings.heroLead,
              style: mobile
                  ? context.textStyles.lead.copyWith(fontSize: 16)
                  : context.textStyles.lead,
            ),
          ),
        ),
        SizedBox(height: mobile ? 32 : 40),
        Reveal(
          delay: _stagger(2),
          child: Wrap(
            spacing: 16,
            runSpacing: 12,
            children: [
              FilledButton.icon(
                onPressed: sections[Strings.contact],
                iconAlignment: IconAlignment.end,
                icon: const Icon(Icons.arrow_forward, size: 17),
                label: const Text(Strings.hi),
              ),
              OutlinedButton.icon(
                onPressed: () =>
                    context.read<HomeCubit>().openWebUrls(URLs.resumeLink),
                iconAlignment: IconAlignment.end,
                icon: const Icon(Icons.north_east, size: 17),
                label: const Text(Strings.resume),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        // Lines the first icon up with the text, not its tap area.
        Reveal(
          delay: _stagger(3),
          child: Transform.translate(
            offset: const Offset(-12, 0),
            child: const SocialLinks(),
          ),
        ),
      ],
    );

    final terminal =
        Reveal(
      delay: _stagger(2),
      child: Terminal(
        sections: sections,
        // One thing types at a time.
        introDelay: TypedGreeting.typingTime(Strings.heroGreeting, _name),
      ),
    );

    return Column(
      children: [
        DotField(
          child: PageWidth(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: mobile ? 48 : 96),
              child: desktop
                  ? Row(
                      children: [
                        Expanded(flex: 11, child: intro),
                        const SizedBox(width: 56),
                        Expanded(flex: 10, child: terminal),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [intro, const SizedBox(height: 48), terminal],
                    ),
            ),
          ),
        ),
        const Divider(),
        PageWidth(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: LayoutBuilder(
              builder: (context, constraints) => Wrap(
                runSpacing: 12,
                children: [
                  for (final fact in Strings.heroFacts)
                    SizedBox(
                      width: constraints.maxWidth / (mobile ? 2 : 4),
                      child: Row(
                        children: [
                          Container(
                              width: 5, height: 5, color: context.colors.accent),
                          const SizedBox(width: 10),
                          Flexible(
                              child: Text(fact, style: context.textStyles.meta)),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
