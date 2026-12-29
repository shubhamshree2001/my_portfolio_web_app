import 'package:flutter/material.dart';
import 'package:my_portfolio_web_app/config/app_config.dart';
import 'package:my_portfolio_web_app/data/values/strings_constants.dart';
import 'package:my_portfolio_web_app/data/values/textstyles.dart';
import 'package:my_portfolio_web_app/modules/home/widgets/section.dart';
import 'package:my_portfolio_web_app/modules/home/widgets/social_links.dart';

class SiteFooter extends StatelessWidget {
  const SiteFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final copyright = Text(
      '© ${DateTime.now().year} ${Strings.name}.',
      style: context.textStyles.body,
    );
    const socials = SocialLinks(showNames: true);
    return Column(
      children: [
        const Divider(),
        PageWidth(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 32),
            child: AppConfig.isMobile(context)
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [socials, const SizedBox(height: 24), copyright],
                  )
                : Row(
                    children: [Expanded(child: copyright), socials],
                  ),
          ),
        ),
      ],
    );
  }
}
