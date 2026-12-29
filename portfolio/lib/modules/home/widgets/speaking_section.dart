import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_portfolio_web_app/config/app_config.dart';
import 'package:my_portfolio_web_app/data/network/utils/helper/urls.dart';
import 'package:my_portfolio_web_app/data/theme/app_colors.dart';
import 'package:my_portfolio_web_app/data/theme/app_theme.dart';
import 'package:my_portfolio_web_app/data/values/app_images.dart';
import 'package:my_portfolio_web_app/data/values/strings_constants.dart';
import 'package:my_portfolio_web_app/data/values/textstyles.dart';
import 'package:my_portfolio_web_app/modules/home/bloc/home_cubit.dart';
import 'package:my_portfolio_web_app/modules/home/widgets/isolate_demo.dart';
import 'package:my_portfolio_web_app/modules/home/widgets/section.dart';
import 'package:my_portfolio_web_app/modules/home/widgets/tags.dart';
import 'package:my_portfolio_web_app/modules/home/widgets/tilt.dart';

class SpeakingSection extends StatelessWidget {
  const SpeakingSection({super.key});

  @override
  Widget build(BuildContext context) {
    void watch() => context.read<HomeCubit>().openWebUrls(URLs.talkLink);

    final thumbnail = Tilt(
      borderRadius: AppTheme.radius,
      child: _TalkThumbnail(onOpen: watch),
    );
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(Strings.talkEvent, style: context.textStyles.meta),
        const SizedBox(height: 16),
        Text(Strings.talkTitle,
            style: context.textStyles.title.copyWith(fontSize: 28)),
        const SizedBox(height: 16),
        Text(Strings.talkSummary, style: context.textStyles.body),
        const SizedBox(height: 20),
        const Tags(Strings.talkTopics),
        const SizedBox(height: 28),
        FilledButton.icon(
          onPressed: watch,
          iconAlignment: IconAlignment.end,
          icon: const Icon(Icons.north_east, size: 17),
          label: const Text(Strings.watchTalk),
        ),
      ],
    );

    return Section(
      heading: Strings.speaking,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (AppConfig.isDesktop(context))
            Row(
              children: [
                Expanded(flex: 6, child: thumbnail),
                const SizedBox(width: 64),
                Expanded(flex: 5, child: details),
              ],
            )
          else ...[
            thumbnail,
            const SizedBox(height: 32),
            details,
          ],
          const SizedBox(height: 64),
          const IsolateDemo(),
        ],
      ),
    );
  }
}

class _TalkThumbnail extends StatefulWidget {
  final VoidCallback onOpen;

  const _TalkThumbnail({required this.onOpen});

  @override
  State<_TalkThumbnail> createState() => _TalkThumbnailState();
}

class _TalkThumbnailState extends State<_TalkThumbnail> {
  bool _active = false;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '${Strings.watchTalk}: ${Strings.talkTitle}',
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: Material(
          color: context.colors.surface,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Ink.image(
                image: const AssetImage(AppImages.talkThumbnail),
                fit: BoxFit.cover,
                // The photo is portrait; this keeps the speaker head to toe.
                alignment: const Alignment(0, -0.08),
                child: InkWell(
                  onTap: widget.onOpen,
                  onHover: (value) => setState(() => _active = value),
                  onFocusChange: (value) => setState(() => _active = value),
                ),
              ),
              IgnorePointer(
                // Bottom right, clear of the speaker and the slide.
                child: Align(
                  alignment: const Alignment(0.92, 0.84),
                  child: AnimatedScale(
                    scale: _active ? 1.15 : 1,
                    duration: const Duration(milliseconds: 180),
                    child: Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        color: context.colors.background,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.play_arrow,
                        size: 34,
                        color: _active ? context.colors.accent : context.colors.text,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
