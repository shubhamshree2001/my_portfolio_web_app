import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_portfolio_web_app/config/app_config.dart';
import 'package:my_portfolio_web_app/data/theme/app_colors.dart';
import 'package:my_portfolio_web_app/data/theme/app_theme.dart';
import 'package:my_portfolio_web_app/data/values/app_images.dart';
import 'package:my_portfolio_web_app/data/values/strings_constants.dart';
import 'package:my_portfolio_web_app/data/values/textstyles.dart';
import 'package:my_portfolio_web_app/modules/home/bloc/home_cubit.dart';
import 'package:my_portfolio_web_app/modules/home/widgets/section.dart';
import 'package:my_portfolio_web_app/modules/home/widgets/tilt.dart';

class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    final desktop = AppConfig.isDesktop(context);
    final mobile = AppConfig.isMobile(context);
    final photo = Tilt(
      borderRadius: AppTheme.radius,
      child: AspectRatio(
        // Landscape, except on tablets where the text beside it runs longer.
        aspectRatio: mobile || desktop ? 5 / 4 : 4 / 5,
        child: Image.asset(
          AppImages.selfPicIcon,
          fit: BoxFit.cover,
          alignment: const Alignment(-0.1, -0.2),
          filterQuality: FilterQuality.medium,
          semanticLabel: 'Portrait of ${Strings.name}',
        ),
      ),
    );
    final story = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          Strings.aboutLead,
          style: context.textStyles.display(mobile
                  ? 26
                  : desktop
                      ? 38
                      : 30)
              .copyWith(height: 1.25),
        ),
        SizedBox(height: mobile ? 24 : 36),
        for (final (index, paragraph) in Strings.aboutParagraphs.indexed) ...[
          if (index > 0) const SizedBox(height: 18),
          Text(paragraph,
              style: context.textStyles.lead.copyWith(fontSize: mobile ? 16 : 17)),
        ],
      ],
    );
    return Section(
      heading: Strings.aboutMeText,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (mobile) ...[
            story,
            const SizedBox(height: 40),
            photo,
          ] else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 8, child: story),
                SizedBox(width: desktop ? 96 : 40),
                Expanded(flex: 4, child: photo),
              ],
            ),
          SizedBox(height: mobile ? 56 : 88),
          Semantics(
            header: true,
            child: Text(Strings.education, style: context.textStyles.title),
          ),
          const SizedBox(height: 28),
          const _EducationTimeline(),
        ],
      ),
    );
  }
}

/// Schools along a line: across on desktop, down the side on small screens.
class _EducationTimeline extends StatelessWidget {
  const _EducationTimeline();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HomeCubit>();
    final schools = cubit.educationItems;
    final line = BorderSide(color: context.colors.border);
    final desktop = AppConfig.isDesktop(context);

    Widget stop(int index) {
      final school = schools[index];
      final dot = Container(
        width: 9,
        height: 9,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: index == 0 ? context.colors.accent : context.colors.borderStrong,
        ),
      );
      return Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              border: desktop
                  ? Border(top: line)
                  : Border(left: line),
            ),
            padding: desktop
                ? const EdgeInsets.only(top: 24, right: 28)
                : const EdgeInsets.only(left: 24, bottom: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(school['duration']!.replaceAll(RegExp('[()]'), ''),
                    style: context.textStyles.meta),
                const SizedBox(height: 10),
                NameLink(
                  name: school['companyName']!,
                  style: context.textStyles.label.copyWith(fontSize: 16),
                  onPressed: () =>
                      cubit.openWebUrls(school['organizationUrls']!),
                ),
                const SizedBox(height: 6),
                Text('${school['role']}\n${school['location']}',
                    style: context.textStyles.body.copyWith(fontSize: 14)),
              ],
            ),
          ),
          Positioned(
            top: desktop ? -4 : 5,
            left: desktop ? 0 : -4,
            child: dot,
          ),
        ],
      );
    }

    return desktop
        ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < schools.length; i++)
                Expanded(child: stop(i)),
            ],
          )
        : Column(
            children: [for (var i = 0; i < schools.length; i++) stop(i)],
          );
  }
}
