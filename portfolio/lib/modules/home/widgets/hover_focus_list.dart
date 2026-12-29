import 'package:flutter/material.dart';

/// Divided rows where hovering one dims the others.
class HoverFocusList extends StatefulWidget {
  final List<Widget> children;

  const HoverFocusList({super.key, required this.children});

  @override
  State<HoverFocusList> createState() => _HoverFocusListState();
}

class _HoverFocusListState extends State<HoverFocusList> {
  int? _hovered;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, child) in widget.children.indexed) ...[
          const Divider(),
          MouseRegion(
            onEnter: (_) => setState(() => _hovered = index),
            onExit: (_) => setState(() {
              if (_hovered == index) _hovered = null;
            }),
            child: AnimatedOpacity(
              opacity: _hovered == null || _hovered == index ? 1 : 0.4,
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 200),
              child: child,
            ),
          ),
        ],
      ],
    );
  }
}
