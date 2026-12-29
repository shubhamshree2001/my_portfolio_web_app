import 'package:flutter/material.dart';
import 'package:my_portfolio_web_app/data/theme/app_colors.dart';

/// Types [greeting] and then [name] once, on landing. The full text is laid
/// out from the start, so nothing below it moves.
class TypedGreeting extends StatefulWidget {
  final String greeting;
  final TextStyle greetingStyle;
  final String name;
  final TextStyle nameStyle;
  final double gap;

  const TypedGreeting({
    super.key,
    required this.greeting,
    required this.greetingStyle,
    required this.name,
    required this.nameStyle,
    required this.gap,
  });

  /// Waits for the loading screen in web/index.html to fade.
  static const _start = 550;
  static const _perLetter = 70;
  static const _pause = 250;
  static const _afterglow = 1200;

  /// When the last letter lands, counted from the first frame.
  static Duration typingTime(String greeting, String name) => Duration(
      milliseconds:
          _start + (greeting.length + name.length) * _perLetter + _pause);

  @override
  State<TypedGreeting> createState() => _TypedGreetingState();
}

class _TypedGreetingState extends State<TypedGreeting>
    with SingleTickerProviderStateMixin {
  late final int _typed =
      TypedGreeting.typingTime(widget.greeting, widget.name).inMilliseconds;
  late final int _total = _typed + TypedGreeting._afterglow;
  late final _clock = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: _total),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _clock.value = 1;
    } else if (_clock.isDismissed) {
      _clock.forward();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _clock,
      builder: (context, _) {
        final now = _clock.value * _total;
        int lettersSince(int start, int length) =>
            ((now - start) / TypedGreeting._perLetter).floor().clamp(0, length);

        final nameStart = TypedGreeting._start +
            widget.greeting.length * TypedGreeting._perLetter +
            TypedGreeting._pause;
        final onName = now >= nameStart;
        // Solid while typing, then two blinks before it goes.
        final caret = !_clock.isCompleted &&
            (now < _typed || ((now - _typed) ~/ 300).isOdd);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _TypedLine(
              text: widget.greeting,
              style: widget.greetingStyle,
              shown: lettersSince(TypedGreeting._start, widget.greeting.length),
              caret: caret && !onName,
            ),
            SizedBox(height: widget.gap),
            _TypedLine(
              text: widget.name,
              style: widget.nameStyle,
              shown: lettersSince(nameStart, widget.name.length),
              caret: caret && onName,
            ),
          ],
        );
      },
    );
  }
}

class _TypedLine extends StatelessWidget {
  final String text;
  final TextStyle style;
  final int shown;
  final bool caret;

  const _TypedLine({
    required this.text,
    required this.style,
    required this.shown,
    required this.caret,
  });

  @override
  Widget build(BuildContext context) {
    final span = TextSpan(
      style: style,
      children: [
        TextSpan(text: text.substring(0, shown)),
        TextSpan(
          text: text.substring(shown),
          style: const TextStyle(color: Colors.transparent),
        ),
      ],
    );
    return CustomPaint(
      foregroundPainter: caret
          ? _CaretPainter(span, shown, context.colors.accent,
              MediaQuery.textScalerOf(context))
          : null,
      child: Text.rich(span),
    );
  }
}

class _CaretPainter extends CustomPainter {
  final TextSpan span;
  final int offset;
  final Color color;
  final TextScaler scaler;

  _CaretPainter(this.span, this.offset, this.color, this.scaler);

  @override
  void paint(Canvas canvas, Size size) {
    final painter = TextPainter(
      text: span,
      textScaler: scaler,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: size.width + 1);
    final at = painter.getOffsetForCaret(
        TextPosition(offset: offset), Rect.zero);
    final line = painter.preferredLineHeight;
    painter.dispose();
    canvas.drawRect(
      Rect.fromLTWH(at.dx + 2, at.dy + line * 0.12, 3, line * 0.76),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_CaretPainter old) =>
      old.offset != offset || old.color != color || old.span != span;
}
