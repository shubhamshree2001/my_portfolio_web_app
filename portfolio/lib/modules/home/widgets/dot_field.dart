import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:my_portfolio_web_app/data/theme/app_colors.dart';

/// A dot grid behind [child] that bends around the cursor and ripples on
/// click. Only ticks while something is moving.
class DotField extends StatefulWidget {
  final Widget child;

  const DotField({super.key, required this.child});

  @override
  State<DotField> createState() => _DotFieldState();
}

class _DotFieldState extends State<DotField>
    with SingleTickerProviderStateMixin {
  final _model = _FieldModel();
  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;
  bool _still = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = MediaQuery.disableAnimationsOf(context);
  }

  void _wake() {
    if (_still || _ticker.isActive) return;
    _last = Duration.zero;
    _ticker.start();
  }

  void _tick(Duration elapsed) {
    final dt = (elapsed - _last).inMicroseconds / 1e6;
    _last = elapsed;
    if (!_model.advance(dt)) _ticker.stop();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onHover: (event) {
        _model.pointTo(event.localPosition);
        _wake();
      },
      onExit: (_) {
        _model.release();
        _wake();
      },
      child: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (event) {
          if (_still) return;
          _model.ripple(event.localPosition);
          _wake();
        },
        child: Stack(
          children: [
            Positioned.fill(
              child: RepaintBoundary(
                child: CustomPaint(painter: _DotPainter(_model, context.colors)),
              ),
            ),
            widget.child,
          ],
        ),
      ),
    );
  }
}

class _FieldModel extends ChangeNotifier {
  static const rippleSeconds = 1.3;

  Offset? cursor;
  Offset _target = Offset.zero;
  double strength = 0;
  double _targetStrength = 0;
  final ripples = <({Offset origin, double age})>[];

  void pointTo(Offset position) {
    cursor ??= position;
    _target = position;
    _targetStrength = 1;
  }

  void release() => _targetStrength = 0;

  void ripple(Offset origin) {
    if (ripples.length >= 4) ripples.removeAt(0);
    ripples.add((origin: origin, age: 0));
  }

  /// Moves the field forward and returns whether it is still in motion.
  bool advance(double dt) {
    final ease = 1 - math.exp(-dt * 10);
    final current = cursor;
    if (current != null) cursor = Offset.lerp(current, _target, ease);
    strength += (_targetStrength - strength) * ease;
    for (var i = ripples.length - 1; i >= 0; i--) {
      final age = ripples[i].age + dt;
      if (age > rippleSeconds) {
        ripples.removeAt(i);
      } else {
        ripples[i] = (origin: ripples[i].origin, age: age);
      }
    }
    notifyListeners();
    return ripples.isNotEmpty ||
        (strength - _targetStrength).abs() > 0.004 ||
        (cursor != null && (cursor! - _target).distance > 0.4);
  }
}

class _DotPainter extends CustomPainter {
  static const _gap = 28.0;
  static const _reach = 170.0;

  final _FieldModel model;
  final AppColors colors;

  _DotPainter(this.model, this.colors) : super(repaint: model);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    final idle = <Offset>[];
    final paint = Paint();
    final cursor = model.cursor;
    for (var y = _gap / 2; y < size.height; y += _gap) {
      for (var x = _gap / 2; x < size.width; x += _gap) {
        final dot = Offset(x, y);
        var push = Offset.zero;
        var glow = 0.0;
        if (cursor != null && model.strength > 0.01) {
          final delta = dot - cursor;
          final distance = delta.distance;
          if (distance < _reach && distance > 0) {
            final pull = 1 - distance / _reach;
            glow = pull * model.strength;
            push += delta / distance * (14 * pull * model.strength);
          }
        }
        for (final ripple in model.ripples) {
          final delta = dot - ripple.origin;
          final distance = delta.distance;
          final offRing = (distance - ripple.age * 520).abs();
          if (offRing < 60 && distance > 0) {
            final wave = (1 - offRing / 60) *
                (1 - ripple.age / _FieldModel.rippleSeconds);
            glow = math.max(glow, wave);
            push += delta / distance * (12 * wave);
          }
        }
        if (glow < 0.02) {
          idle.add(dot);
        } else {
          paint.color = Color.lerp(colors.dot, colors.accent, glow)!;
          canvas.drawCircle(dot + push, 1 + glow * 1.6, paint);
        }
      }
    }
    canvas.drawPoints(
      ui.PointMode.points,
      idle,
      Paint()
        ..color = colors.dot
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_DotPainter oldDelegate) =>
      oldDelegate.model != model || oldDelegate.colors != colors;
}
