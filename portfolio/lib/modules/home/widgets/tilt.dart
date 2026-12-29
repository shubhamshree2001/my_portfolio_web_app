import 'package:flutter/material.dart';
import 'package:my_portfolio_web_app/data/theme/app_colors.dart';

/// Tilts its child toward the cursor in 3D with a soft light that follows it.
class Tilt extends StatefulWidget {
  final Widget child;

  /// Rounds the corners of the child and the light on it.
  final BorderRadius borderRadius;

  const Tilt({
    super.key,
    required this.child,
    this.borderRadius = BorderRadius.zero,
  });

  @override
  State<Tilt> createState() => _TiltState();
}

class _TiltState extends State<Tilt> {
  /// Cursor position within the card, from -1 to 1 on each axis.
  Offset _cursor = Offset.zero;
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final content = widget.borderRadius == BorderRadius.zero
        ? widget.child
        : ClipRRect(borderRadius: widget.borderRadius, child: widget.child);
    if (MediaQuery.disableAnimationsOf(context)) return content;
    return MouseRegion(
      onHover: (event) {
        final size = context.size;
        if (size == null || size.isEmpty) return;
        setState(() {
          _hovered = true;
          _cursor = Offset(
            (event.localPosition.dx / size.width * 2 - 1).clamp(-1.0, 1.0),
            (event.localPosition.dy / size.height * 2 - 1).clamp(-1.0, 1.0),
          );
        });
      },
      onExit: (_) => setState(() {
        _hovered = false;
        _cursor = Offset.zero;
      }),
      child: TweenAnimationBuilder<Offset>(
        tween: Tween(end: _cursor),
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        builder: (context, cursor, child) => Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0009)
            ..rotateX(-cursor.dy * 0.09)
            ..rotateY(cursor.dx * 0.09),
          child: Stack(
            fit: StackFit.passthrough,
            children: [
              child!,
              Positioned.fill(
                child: IgnorePointer(
                  child: AnimatedOpacity(
                    opacity: _hovered ? 1 : 0,
                    duration: const Duration(milliseconds: 200),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: widget.borderRadius,
                        gradient: RadialGradient(
                          center: Alignment(cursor.dx, cursor.dy),
                          radius: 0.9,
                          colors: [
                            context.colors.accent.withValues(alpha: 0.18),
                            context.colors.accent.withValues(alpha: 0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        child: content,
      ),
    );
  }
}
