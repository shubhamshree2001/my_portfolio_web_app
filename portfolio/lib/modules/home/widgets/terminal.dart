import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:my_portfolio_web_app/data/network/utils/helper/urls.dart';
import 'package:my_portfolio_web_app/data/theme/app_colors.dart';
import 'package:my_portfolio_web_app/data/theme/app_theme.dart';
import 'package:my_portfolio_web_app/data/values/strings_constants.dart';
import 'package:my_portfolio_web_app/data/values/textstyles.dart';
import 'package:my_portfolio_web_app/modules/home/bloc/home_cubit.dart';

enum _LineKind { command, output, error }

/// A small working shell for exploring the portfolio.
class Terminal extends StatefulWidget {
  /// Page sections reachable with `goto`, keyed by their nav label.
  final Map<String, VoidCallback> sections;

  /// How long to wait before typing the first command.
  final Duration introDelay;

  const Terminal({
    super.key,
    required this.sections,
    this.introDelay = Duration.zero,
  });

  @override
  State<Terminal> createState() => _TerminalState();
}

class _TerminalState extends State<Terminal>
    with SingleTickerProviderStateMixin {
  static const _intro = 'whoami';
  static const _hire = 'sudo hire shubham';
  static const _suggestions = [
    'help',
    'projects',
    'articles',
    'talk',
    _hire,
  ];
  TextStyle get _text => context.textStyles.meta.copyWith(fontSize: 13.5);

  final _input = TextEditingController();
  final _scroll = ScrollController();
  late final _focus = FocusNode(onKeyEvent: _onKey);
  static const _introTyping = Duration(milliseconds: 900);
  late final _typing = AnimationController(
    vsync: this,
    duration: widget.introDelay + _introTyping,
  );

  final _lines = <({String text, _LineKind kind})>[];
  final _history = <String>[];
  int _historyIndex = 0;

  @override
  void initState() {
    super.initState();
    _typing.addListener(() {
      final elapsed = _typing.duration! * _typing.value - widget.introDelay;
      if (elapsed.isNegative) return;
      final count = (elapsed.inMilliseconds /
              _introTyping.inMilliseconds *
              _intro.length)
          .round();
      _input.text = _intro.substring(0, count);
    });
    _typing.addStatusListener((status) {
      if (status == AnimationStatus.completed) _run(_intro);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        _run(_intro);
      } else {
        _typing.forward();
      }
    });
  }

  @override
  void dispose() {
    _typing.dispose();
    _input.dispose();
    _scroll.dispose();
    _focus.dispose();
    super.dispose();
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent || _history.isEmpty) return KeyEventResult.ignored;
    final step = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowUp => -1,
      LogicalKeyboardKey.arrowDown => 1,
      _ => 0,
    };
    if (step == 0) return KeyEventResult.ignored;
    _historyIndex = (_historyIndex + step).clamp(0, _history.length);
    final text =
        _historyIndex == _history.length ? '' : _history[_historyIndex];
    _input.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    return KeyEventResult.handled;
  }

  void _run(String raw) {
    _typing.stop();
    _input.clear();
    final command = raw.trim();
    if (command.isEmpty) return;
    _history.add(command);
    _historyIndex = _history.length;
    setState(() {
      _lines.add((text: command, kind: _LineKind.command));
      _execute(command.toLowerCase().split(RegExp(r'\s+')));
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) _scroll.jumpTo(_scroll.position.maxScrollExtent);
    });
  }

  void _print(String text) => _lines.add((text: text, kind: _LineKind.output));
  void _fail(String text) => _lines.add((text: text, kind: _LineKind.error));

  void _execute(List<String> words) {
    final cubit = context.read<HomeCubit>();
    final argument = words.length > 1 ? words[1] : null;
    switch (words.first) {
      case 'help' || 'ls':
        _print('whoami       who I am\n'
            'work         where I have worked\n'
            'projects     what I have built\n'
            'open <n>     open a project\'s code\n'
            'articles     what I have written\n'
            'read <n>     open an article\n'
            'talk         watch my Fluttercon talk\n'
            'skills       tools I use\n'
            'goto <name>  jump to a section\n'
            'resume       open my resume\n'
            'github       open my GitHub\n'
            'clear        clear the screen');
      case 'whoami' || 'about':
        _print('${Strings.name}, ${Strings.introRole.toLowerCase()}\n'
            '${Strings.introSpecialied}. ${Strings.location}.\n'
            'Speaker at Fluttercon India 2026.\n'
            'Type help to look around.');
      case 'work':
        _print([
          for (final job in cubit.experienceItems)
            '${job['companyName']}\n  ${job['role']} ${job['duration']}',
        ].join('\n'));
      case 'projects':
        _print([
          for (final (index, project) in cubit.projectItems.indexed)
            '${index + 1}  ${project['title']}',
          'Type open 1 to see the code.',
        ].join('\n'));
      case 'open':
        final number = int.tryParse(argument ?? '') ?? 0;
        if (number < 1 || number > cubit.projectItems.length) {
          _fail('Usage: open <1-${cubit.projectItems.length}>');
        } else {
          final project = cubit.projectItems[number - 1];
          _print('Opening ${project['title']}…');
          cubit.openWebUrls(project['projectUrl']!);
        }
      case 'articles' || 'blog':
        _print([
          for (final (index, article) in cubit.articleItems.indexed)
            '${index + 1}  ${article['shortTitle']}',
          'Type read 1 to open one.',
        ].join('\n'));
      case 'read':
        final number = int.tryParse(argument ?? '') ?? 0;
        if (number < 1 || number > cubit.articleItems.length) {
          _fail('Usage: read <1-${cubit.articleItems.length}>');
        } else {
          final article = cubit.articleItems[number - 1];
          _print('Opening ${article['shortTitle']}…');
          cubit.openWebUrls(article['url'] as String);
        }
      case 'talk':
        _print('Opening ${Strings.talkTitle}…');
        cubit.openWebUrls(URLs.talkLink);
      case 'skills':
        _print([
          for (final group in cubit.skillGroups.entries)
            '${group.key}\n  ${group.value.keys.join(', ')}',
        ].join('\n'));
      case 'goto' || 'cd':
        final section = widget.sections.entries
            .where((entry) => entry.key.toLowerCase() == argument)
            .firstOrNull;
        if (section == null) {
          _fail('Usage: goto '
              '<${widget.sections.keys.join('|').toLowerCase()}>');
        } else {
          _print('Going to ${section.key}…');
          _jump(section.value);
        }
      case 'contact':
        _print(Strings.emaiId);
        _jump(widget.sections[Strings.contact]);
      case 'resume':
        _print('Opening resume…');
        cubit.openWebUrls(URLs.resumeLink);
      case 'github':
        _print('Opening GitHub…');
        cubit.openWebUrls(URLs.githubLink);
      case 'clear':
        _lines.clear();
      case 'sudo' when argument == 'hire':
        _print('Permission granted. Opening the contact form…');
        _jump(widget.sections[Strings.contact]);
      default:
        _fail('command not found: ${words.first}\nType help for the list.');
    }
  }

  void _jump(VoidCallback? go) {
    _focus.unfocus();
    WidgetsBinding.instance.addPostFrameCallback((_) => go?.call());
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GestureDetector(
          onTap: _focus.requestFocus,
          child: AnimatedBuilder(
            animation: _focus,
            builder: (context, child) => Container(
              height: 340,
              decoration: BoxDecoration(
                color: context.colors.surface,
                borderRadius: AppTheme.radius,
                border: Border.all(
                  color: _focus.hasFocus ? context.colors.accent : context.colors.border,
                ),
              ),
              child: child,
            ),
            child: SingleChildScrollView(
              controller: _scroll,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final line in _lines) _buildLine(line),
                  Row(
                    children: [
                      Text(r'$ ',
                          style: _text.copyWith(color: context.colors.accent)),
                      Expanded(
                        child: Semantics(
                          label: 'Terminal command',
                          child: TextField(
                            controller: _input,
                            focusNode: _focus,
                            style: _text.copyWith(color: context.colors.text),
                            cursorColor: context.colors.accent,
                            cursorWidth: 8,
                            autocorrect: false,
                            enableSuggestions: false,
                            onTap: _typing.stop,
                            onSubmitted: (value) {
                              _run(value);
                              if (_focus.hasFocus) _focus.requestFocus();
                            },
                            onEditingComplete: () {},
                            decoration: InputDecoration(
                              isDense: true,
                              filled: false,
                              hintText: 'type a command',
                              hintStyle: _text,
                              contentPadding:
                                  const EdgeInsets.symmetric(vertical: 6),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final command in _suggestions)
              OutlinedButton(
                onPressed: () => _run(command),
                style: OutlinedButton.styleFrom(
                  backgroundColor: context.colors.background,
                  side: BorderSide(color: context.colors.border),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  minimumSize: Size.zero,
                  textStyle: _text,
                ),
                child: Text(command),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildLine(({String text, _LineKind kind}) line) {
    final isCommand = line.kind == _LineKind.command;
    return Padding(
      padding: EdgeInsets.only(bottom: isCommand ? 4 : 14),
      child: Text.rich(
        TextSpan(children: [
          if (isCommand)
            TextSpan(
                text: r'$ ', style: TextStyle(color: context.colors.accent)),
          TextSpan(text: line.text),
        ]),
        style: _text.copyWith(
          color: switch (line.kind) {
            _LineKind.command => context.colors.text,
            _LineKind.output => context.colors.textMuted,
            _LineKind.error => context.colors.error,
          },
        ),
      ),
    );
  }
}
