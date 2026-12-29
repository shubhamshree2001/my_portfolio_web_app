import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:my_portfolio_web_app/config/app_config.dart';
import 'package:my_portfolio_web_app/data/theme/app_colors.dart';
import 'package:my_portfolio_web_app/data/theme/app_theme.dart';
import 'package:my_portfolio_web_app/data/values/strings_constants.dart';
import 'package:my_portfolio_web_app/data/values/textstyles.dart';

/// The talk's core idea as a small simulation: the same heavy task run on the
/// UI isolate (frames stop) or on a separate one (frames keep coming).
///
/// It is drawn, not measured; Dart isolates aren't available on the web.
class IsolateDemo extends StatefulWidget {
  const IsolateDemo({super.key});

  @override
  State<IsolateDemo> createState() => _IsolateDemoState();
}

class _IsolateDemoState extends State<IsolateDemo>
    with SingleTickerProviderStateMixin {
  // Starts finished so the diagram already reads before anyone clicks.
  late final _run = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3600),
    value: 1,
  );
  bool _onUiIsolate = true;

  void _start({required bool onUiIsolate}) {
    setState(() => _onUiIsolate = onUiIsolate);
    if (MediaQuery.disableAnimationsOf(context)) {
      _run.value = 1;
    } else {
      _run.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _run.dispose();
    super.dispose();
  }

  Widget _choice(String label, {required bool onUiIsolate}) {
    final selected = _onUiIsolate == onUiIsolate;
    return OutlinedButton(
      onPressed: () => _start(onUiIsolate: onUiIsolate),
      style: OutlinedButton.styleFrom(
        foregroundColor: selected ? context.colors.accent : context.colors.text,
        side: BorderSide(
            color: selected ? context.colors.accent : context.colors.borderStrong),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        textStyle: context.textStyles.meta.copyWith(fontSize: 13.5),
      ),
      child: Text(label),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mobile = AppConfig.isMobile(context);
    return Container(
      padding: EdgeInsets.all(mobile ? 20 : 32),
      decoration: BoxDecoration(
        color: context.colors.surface,
        border: Border.all(color: context.colors.border),
        borderRadius: AppTheme.radius,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(Strings.demoTitle, style: context.textStyles.title),
          const SizedBox(height: 8),
          Text(Strings.demoIntro, style: context.textStyles.body),
          const SizedBox(height: 20),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _choice(Strings.demoOnUi, onUiIsolate: true),
              _choice(Strings.demoOnWorker, onUiIsolate: false),
            ],
          ),
          const SizedBox(height: 28),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 132,
                  child: CustomPaint(
                    painter: _TimelinePainter(_run, onUiIsolate: _onUiIsolate, colors: context.colors),
                  ),
                ),
              ),
              SizedBox(width: mobile ? 16 : 40),
              CustomPaint(
                size: Size.square(mobile ? 40 : 64),
                painter: _SpinnerPainter(_run, onUiIsolate: _onUiIsolate, colors: context.colors),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Semantics(
            liveRegion: true,
            child: Text(
              _onUiIsolate ? Strings.demoUiResult : Strings.demoWorkerResult,
              style: context.textStyles.body.copyWith(color: context.colors.text),
            ),
          ),
        ],
      ),
    );
  }
}

/// The task's start and end as fractions of the timeline.
const _taskStart = 0.25;
const _taskEnd = 0.7;

class _TimelinePainter extends CustomPainter {
  static const _frames = 48;
  static const _laneHeight = 32.0;

  final Animation<double> run;
  final bool onUiIsolate;
  final AppColors colors;

  _TimelinePainter(this.run, {required this.onUiIsolate, required this.colors})
      : super(repaint: run);

  void _label(Canvas canvas, String text, Offset at) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: AppTextStyles(colors).meta),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, at);
    painter.dispose();
  }

  @override
  void paint(Canvas canvas, Size size) {
    const uiTop = 22.0;
    const workerTop = uiTop + _laneHeight + 34;
    _label(canvas, Strings.demoUiLane, Offset.zero);
    _label(canvas, Strings.demoWorkerLane,
        const Offset(0, uiTop + _laneHeight + 12));

    final track = Paint()..color = colors.background;
    for (final top in [uiTop, workerTop]) {
      canvas.drawRRect(
          AppTheme.radius
              .toRRect(Rect.fromLTWH(0, top, size.width, _laneHeight)),
          track);
    }

    final now = run.value;
    final step = size.width / _frames;
    final frame = Paint()..color = colors.accent;
    for (var i = 0; i < _frames; i++) {
      final at = i / _frames;
      if (at > now) break;
      if (onUiIsolate && at >= _taskStart && at < _taskEnd) continue;
      canvas.drawRect(
          Rect.fromLTWH(i * step, uiTop + 6, step * 0.55, _laneHeight - 12),
          frame);
    }

    if (now > _taskStart) {
      final left = _taskStart * size.width;
      final right = math.min(now, _taskEnd) * size.width;
      canvas.drawRect(
        Rect.fromLTRB(left, (onUiIsolate ? uiTop : workerTop) + 6, right,
            (onUiIsolate ? uiTop : workerTop) + _laneHeight - 6),
        Paint()..color = onUiIsolate ? colors.error : colors.success,
      );
    }
    if (now < 1) {
      canvas.drawRect(
        Rect.fromLTRB(now * size.width, uiTop, now * size.width + 1,
            workerTop + _laneHeight),
        Paint()..color = colors.text,
      );
    }
  }

  @override
  bool shouldRepaint(_TimelinePainter old) =>
      old.onUiIsolate != onUiIsolate || old.colors != colors;
}

/// Stands in for the app's UI: it freezes whenever the UI isolate is busy.
class _SpinnerPainter extends CustomPainter {
  final Animation<double> run;
  final bool onUiIsolate;
  final AppColors colors;

  _SpinnerPainter(this.run, {required this.onUiIsolate, required this.colors})
      : super(repaint: run);

  @override
  void paint(Canvas canvas, Size size) {
    final now = run.value;
    final frozen = onUiIsolate && now >= _taskStart && now < _taskEnd;
    // Blocked time doesn't advance the animation.
    final shown = !onUiIsolate || now < _taskStart
        ? now
        : frozen
            ? _taskStart
            : now - (_taskEnd - _taskStart);
    final rect = (Offset.zero & size).deflate(3);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5;
    canvas.drawOval(rect, stroke..color = colors.border);
    canvas.drawArc(rect, shown * 9 * math.pi, math.pi * 0.6, false,
        stroke..color = frozen ? colors.error : colors.accent);
  }

  @override
  bool shouldRepaint(_SpinnerPainter old) =>
      old.onUiIsolate != onUiIsolate || old.colors != colors;
}
