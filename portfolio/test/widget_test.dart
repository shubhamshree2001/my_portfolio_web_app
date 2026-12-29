import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_portfolio_web_app/data/network/utils/helper/urls.dart';
import 'package:my_portfolio_web_app/data/theme/app_colors.dart';
import 'package:my_portfolio_web_app/data/theme/theme_cubit.dart';
import 'package:my_portfolio_web_app/data/values/strings_constants.dart';
import 'package:my_portfolio_web_app/main.dart';
import 'package:my_portfolio_web_app/modules/home/bloc/home_cubit.dart';
import 'package:my_portfolio_web_app/modules/home/widgets/reveal.dart';
import 'package:my_portfolio_web_app/modules/home/widgets/terminal.dart';
import 'package:my_portfolio_web_app/modules/home/widgets/typed_greeting.dart';

/// Loads the real fonts so layout is measured with production metrics.
Future<void> _loadFonts() async {
  const fonts = {
    'Fraunces': ['Fraunces-Regular'],
    'Inter': ['Inter-Regular', 'Inter-Medium'],
    'JetBrainsMono': ['JetBrainsMono-Regular'],
  };
  for (final font in fonts.entries) {
    final loader = FontLoader(font.key);
    for (final file in font.value) {
      loader.addFont(rootBundle.load('assets/fonts/$file.ttf'));
    }
    await loader.load();
  }
}

Future<void> _pumpAt(WidgetTester tester, double width,
    {ThemeCubit? theme}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = Size(width, 900);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MyPortfolio(themeCubit: theme ?? ThemeCubit()));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(_loadFonts);

  for (final width in [320.0, 390.0, 719.0, 720.0, 1023.0, 1024.0, 1440.0]) {
    testWidgets('lays out without overflow at ${width.toInt()}px',
        (tester) async {
      await _pumpAt(tester, width);
      expect(tester.takeException(), isNull);
      expect(find.text(Strings.workExp), findsOneWidget);
    });
  }

  testWidgets('mobile menu scrolls to the contact form', (tester) async {
    await _pumpAt(tester, 390);
    await tester.tap(find.byTooltip('Open menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, Strings.contact));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Open menu'), findsOneWidget);
    expect(find.text(Strings.contactUsHeading).hitTestable(), findsOneWidget);
  });

  testWidgets('types the greeting, then the name, without moving the page',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(1440, 900);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MyPortfolio(themeCubit: ThemeCubit()));
    // The part of each line still waiting to be typed.
    String waiting(int line) {
      final text = tester.widget<Text>(find
          .descendant(
              of: find.byType(TypedGreeting), matching: find.byType(Text))
          .at(line));
      return ((text.textSpan! as TextSpan).children!.last as TextSpan).text!;
    }

    await tester.pump(const Duration(milliseconds: 100));
    expect(waiting(0), Strings.heroGreeting);
    final height = tester.getSize(find.byType(TypedGreeting)).height;
    await tester.pump(const Duration(milliseconds: 1200));
    expect(waiting(0), isEmpty);
    expect(waiting(1), isNotEmpty);
    await tester.pumpAndSettle();
    expect(waiting(1), isEmpty);
    expect(tester.getSize(find.byType(TypedGreeting)).height, height);
  });

  testWidgets('the avatar leads back to the top', (tester) async {
    await _pumpAt(tester, 1440);
    await tester.tap(find.widgetWithText(TextButton, Strings.contact));
    await tester.pumpAndSettle();
    expect(find.text(Strings.hi).hitTestable(), findsNothing);
    await tester.tap(find.byTooltip(Strings.backToTop));
    await tester.pumpAndSettle();
    expect(find.text(Strings.hi).hitTestable(), findsOneWidget);
  });

  testWidgets('contact form validates and keeps the message on failure',
      (tester) async {
    await _pumpAt(tester, 1440);
    final submit = find.widgetWithText(FilledButton, Strings.sendMessage);
    await tester.ensureVisible(submit);
    await tester.pumpAndSettle();
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text(Strings.emailRequired), findsOneWidget);
    expect(find.text(Strings.messageRequired), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(1), 'a@example.com');
    await tester.enterText(find.byType(TextFormField).at(2), 'Hello there');
    await tester.ensureVisible(submit);
    await tester.pumpAndSettle();
    // Firebase isn't initialised in tests, so saving fails.
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text(Strings.sendFailure), findsOneWidget);
    expect(find.text('Hello there'), findsOneWidget);
  });

  testWidgets('terminal runs commands and reports mistakes', (tester) async {
    await _pumpAt(tester, 1440);
    expect(find.textContaining('Type help to look around'), findsOneWidget);

    final input = find.descendant(
        of: find.byType(Terminal), matching: find.byType(TextField));
    Future<void> run(String command) async {
      await tester.enterText(input, command);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
    }

    await run('projects');
    expect(find.textContaining('1  ${Strings.expenseApp}'), findsOneWidget);
    await run('nope');
    expect(find.textContaining('command not found: nope'), findsOneWidget);
    await run('open 9');
    expect(find.textContaining('Usage: open <1-3>'), findsOneWidget);

    await tester.tap(input);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    expect(tester.widget<TextField>(input).controller!.text, 'nope');

    await run('clear');
    expect(find.textContaining('command not found'), findsNothing);
    await run('goto contact');
    expect(find.text(Strings.contactUsHeading).hitTestable(), findsOneWidget);
  });

  testWidgets('shows everything at once when motion is reduced',
      (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await _pumpAt(tester, 1440);
    final reveals = tester.widgetList<FadeTransition>(find.descendant(
        of: find.byType(Reveal), matching: find.byType(FadeTransition)));
    expect(reveals, isNotEmpty);
    expect(reveals.every((fade) => fade.opacity.value == 1), isTrue);
  });

  testWidgets('isolate demo explains each choice', (tester) async {
    await _pumpAt(tester, 1440);
    expect(find.text(Strings.demoUiResult), findsOneWidget);
    final worker = find.widgetWithText(OutlinedButton, Strings.demoOnWorker);
    await tester.ensureVisible(worker);
    await tester.pumpAndSettle();
    // The section slides up as it fades in, so settle the position again.
    await tester.ensureVisible(worker);
    await tester.pumpAndSettle();
    await tester.tap(worker);
    await tester.pump(const Duration(seconds: 1));
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpAndSettle();
    expect(find.text(Strings.demoWorkerResult), findsOneWidget);
  });

  testWidgets('terminal lists articles', (tester) async {
    await _pumpAt(tester, 390);
    final chip = find.widgetWithText(OutlinedButton, 'articles');
    await tester.ensureVisible(chip);
    await tester.pumpAndSettle();
    await tester.tap(chip);
    await tester.pumpAndSettle();
    expect(find.textContaining('1  Android home screen widgets'),
        findsOneWidget);
  });

  testWidgets('picking a skill shows where it was used', (tester) async {
    await _pumpAt(tester, 1440);
    final skill = find.widgetWithText(InkWell, 'GetX');
    await tester.ensureVisible(skill);
    await tester.pumpAndSettle();
    await tester.ensureVisible(skill);
    await tester.pumpAndSettle();
    await tester.tap(skill);
    await tester.pumpAndSettle();
    expect(find.text('MindPeers App'), findsNWidgets(1));
    expect(find.text('GetX'), findsNWidgets(3)); // Tag, chip and panel.
  });

  Color pageColor(WidgetTester tester) =>
      tester.element(find.text(Strings.workExp)).colors.background;

  testWidgets('follows the device until a mode is picked', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    final picked = <bool>[];
    await _pumpAt(tester, 1024, theme: ThemeCubit(onPicked: picked.add));
    expect(pageColor(tester), AppColors.dark.background);

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    await tester.pumpAndSettle();
    expect(pageColor(tester), AppColors.light.background);
    expect(picked, isEmpty);

    await tester.tap(find.byTooltip(Strings.useDarkMode));
    await tester.pumpAndSettle();
    expect(pageColor(tester), AppColors.dark.background);
    expect(picked, [true]);
  });

  testWidgets('a saved mode wins over the device', (tester) async {
    // Test devices are light by default.
    await _pumpAt(tester, 320, theme: ThemeCubit(savedDark: true));
    expect(pageColor(tester), AppColors.dark.background);
    expect(find.byTooltip(Strings.useLightMode), findsOneWidget);
  });

  test('text is readable in both modes', () {
    double contrast(Color a, Color b) {
      final light = [a.computeLuminance(), b.computeLuminance()]..sort();
      return (light[1] + 0.05) / (light[0] + 0.05);
    }

    for (final c in [AppColors.dark, AppColors.light]) {
      for (final behind in [c.background, c.surface]) {
        for (final text in [c.text, c.textMuted, c.accent, c.success, c.error]) {
          expect(contrast(text, behind), greaterThanOrEqualTo(4.5));
        }
        final tag = Color.alphaBlend(c.accent.withValues(alpha: 0.1), behind);
        expect(contrast(c.accent, tag), greaterThanOrEqualTo(4.5));
      }
      expect(contrast(c.onAccent, c.accent), greaterThanOrEqualTo(4.5));
    }
  });

  testWidgets('every brand icon exists', (tester) async {
    final icons = [
      for (final group in HomeCubit().skillGroups.values)
        ...group.values.nonNulls,
      for (final social in URLs.socials.values) social.icon,
    ];
    expect(icons, hasLength(26));
    for (final icon in icons) {
      expect((await rootBundle.load(icon)).lengthInBytes, greaterThan(0));
    }
  });

  test('every skill used in a product is listed in the skills section', () {
    final cubit = HomeCubit();
    final listed = {
      for (final group in cubit.skillGroups.values) ...group.keys,
    };
    for (final job in cubit.experienceItems) {
      for (final app in job['apps'] as List<Map<String, dynamic>>) {
        expect(listed, containsAll(app['skills'] as List<String>));
      }
    }
  });
}
