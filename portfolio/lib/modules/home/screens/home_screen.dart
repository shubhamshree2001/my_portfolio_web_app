import 'package:flutter/material.dart';
import 'package:my_portfolio_web_app/data/theme/app_colors.dart';
import 'package:my_portfolio_web_app/data/values/strings_constants.dart';
import 'package:my_portfolio_web_app/modules/home/widgets/about_section.dart';
import 'package:my_portfolio_web_app/modules/home/widgets/contact_section.dart';
import 'package:my_portfolio_web_app/modules/home/widgets/hero_section.dart';
import 'package:my_portfolio_web_app/modules/home/widgets/projects_section.dart';
import 'package:my_portfolio_web_app/modules/home/widgets/site_footer.dart';
import 'package:my_portfolio_web_app/modules/home/widgets/skills_section.dart';
import 'package:my_portfolio_web_app/modules/home/widgets/speaking_section.dart';
import 'package:my_portfolio_web_app/modules/home/widgets/top_nav.dart';
import 'package:my_portfolio_web_app/modules/home/widgets/work_section.dart';
import 'package:my_portfolio_web_app/modules/home/widgets/writing_section.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _top = GlobalKey();
  final _viewport = GlobalKey();
  final _sections = {
    Strings.work: GlobalKey(),
    Strings.skills: GlobalKey(),
    Strings.speaking: GlobalKey(),
    Strings.writing: GlobalKey(),
    Strings.projects: GlobalKey(),
    Strings.about: GlobalKey(),
    Strings.contact: GlobalKey(),
  };
  late final Map<String, VoidCallback> _links = {
    for (final section in _sections.entries)
      section.key: () => _scrollTo(section.value),
  };
  final _scroll = ScrollController();
  final _active = ValueNotifier<String?>(null);

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_updateActive);
  }

  @override
  void dispose() {
    _scroll.dispose();
    _active.dispose();
    super.dispose();
  }

  void _updateActive() {
    final viewport = _viewport.currentContext?.findRenderObject() as RenderBox?;
    if (viewport == null) return;
    String? active;
    for (final section in _sections.entries) {
      final box = section.value.currentContext?.findRenderObject() as RenderBox?;
      if (box == null) continue;
      final top = box.localToGlobal(Offset.zero, ancestor: viewport).dy;
      if (top <= viewport.size.height * 0.4) active = section.key;
    }
    _active.value = active;
  }

  void _scrollTo(GlobalKey key) {
    final target = key.currentContext;
    if (target == null) return;
    Scrollable.ensureVisible(
      target,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ValueListenableBuilder(
              valueListenable: _active,
              builder: (context, active, _) => TopNav(
                onHome: () => _scrollTo(_top),
                links: _links,
                active: active,
              ),
            ),
            Expanded(
              child: Stack(
                key: _viewport,
                fit: StackFit.expand,
                children: [
                  SingleChildScrollView(
                    controller: _scroll,
                    child: Column(
                      children: [
                        HeroSection(key: _top, sections: _links),
                        WorkSection(key: _sections[Strings.work]),
                        SkillsSection(key: _sections[Strings.skills]),
                        SpeakingSection(key: _sections[Strings.speaking]),
                        WritingSection(key: _sections[Strings.writing]),
                        ProjectsSection(key: _sections[Strings.projects]),
                        AboutSection(key: _sections[Strings.about]),
                        ContactSection(key: _sections[Strings.contact]),
                        const SiteFooter(),
                      ],
                    ),
                  ),
                  Align(
                    alignment: Alignment.topLeft,
                    child: _ScrollProgress(controller: _scroll),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScrollProgress extends StatelessWidget {
  final ScrollController controller;

  const _ScrollProgress({required this.controller});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        var progress = 0.0;
        if (controller.hasClients &&
            controller.position.hasContentDimensions &&
            controller.position.maxScrollExtent > 0) {
          progress = (controller.offset / controller.position.maxScrollExtent)
              .clamp(0.0, 1.0);
        }
        return FractionallySizedBox(
          widthFactor: progress,
          child: Container(height: 2, color: context.colors.accent),
        );
      },
    );
  }
}
