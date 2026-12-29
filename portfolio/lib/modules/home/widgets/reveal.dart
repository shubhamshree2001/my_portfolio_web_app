import 'package:flutter/material.dart';

/// Fades and lifts its child into place the first time it scrolls into view.
class Reveal extends StatefulWidget {
  final Widget child;

  /// Wait before animating, for staggering neighbours.
  final Duration delay;

  const Reveal({super.key, required this.child, this.delay = Duration.zero});

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  static const _duration = Duration(milliseconds: 650);

  late final _controller = AnimationController(
    vsync: this,
    duration: widget.delay + _duration,
  );
  late final _curve = CurvedAnimation(
    parent: _controller,
    curve: Interval(
      widget.delay.inMicroseconds / (widget.delay + _duration).inMicroseconds,
      1,
      curve: Curves.easeOutCubic,
    ),
  );
  ScrollPosition? _position;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    MediaQuery.sizeOf(context); // Re-check when the window is resized.
    if (MediaQuery.disableAnimationsOf(context)) _controller.value = 1;
    _position?.removeListener(_check);
    _position = Scrollable.maybeOf(context)?.position;
    if (_controller.isDismissed) {
      _position?.addListener(_check);
      WidgetsBinding.instance.addPostFrameCallback((_) => _check());
    }
  }

  void _check() {
    if (!mounted || !_controller.isDismissed) return;
    final position = _position;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    if (position != null) {
      final viewport = Scrollable.of(context).context.findRenderObject();
      final top = box.localToGlobal(Offset.zero, ancestor: viewport).dy;
      final atEnd = position.pixels >= position.maxScrollExtent;
      if (top > position.viewportDimension * 0.92 && !atEnd) return;
      position.removeListener(_check);
    }
    _controller.forward();
  }

  @override
  void dispose() {
    _position?.removeListener(_check);
    _curve.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _curve,
      alwaysIncludeSemantics: true,
      child: AnimatedBuilder(
        animation: _curve,
        builder: (context, child) => Transform.translate(
          offset: Offset(0, 28 * (1 - _curve.value)),
          child: child,
        ),
        child: widget.child,
      ),
    );
  }
}
