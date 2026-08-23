import 'package:flutter/material.dart';

/// Wraps the public site with a subtle cursor follower and consistent hover affordances.
class InteractiveSiteShell extends StatefulWidget {
  const InteractiveSiteShell({super.key, required this.child});

  final Widget child;

  @override
  State<InteractiveSiteShell> createState() => _InteractiveSiteShellState();
}

class _InteractiveSiteShellState extends State<InteractiveSiteShell> {
  Offset? _pointer;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onHover: (event) => setState(() => _pointer = event.localPosition),
      onExit: (_) => setState(() => _pointer = null),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          widget.child,
          if (_pointer != null)
            IgnorePointer(
              child: AnimatedPositioned(
                duration: const Duration(milliseconds: 90),
                curve: Curves.easeOut,
                left: _pointer!.dx - 14,
                top: _pointer!.dy - 14,
                child: Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Theme.of(context).colorScheme.secondary.withValues(alpha: 0.55),
                      width: 2,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Adds pointer cursor and optional hover lift to tappable controls.
class InteractiveTapTarget extends StatefulWidget {
  const InteractiveTapTarget({
    super.key,
    required this.child,
    required this.onTap,
    this.hoverLift = false,
    this.borderRadius = 12,
  });

  final Widget child;
  final VoidCallback onTap;
  final bool hoverLift;
  final double borderRadius;

  @override
  State<InteractiveTapTarget> createState() => _InteractiveTapTargetState();
}

class _InteractiveTapTargetState extends State<InteractiveTapTarget> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          transform: widget.hoverLift && _hovered
              ? (Matrix4.identity()..setTranslationRaw(0, -3, 0))
              : Matrix4.identity(),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.borderRadius),
            boxShadow: widget.hoverLift && _hovered
                ? [
                    BoxShadow(
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ]
                : null,
          ),
          child: widget.child,
        ),
      ),
    );
  }
}

/// Card-style hover lift for non-button content blocks.
class HoverLiftCard extends StatefulWidget {
  const HoverLiftCard({
    super.key,
    required this.child,
    this.onTap,
    this.padding = EdgeInsets.zero,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;

  @override
  State<HoverLiftCard> createState() => _HoverLiftCardState();
}

class _HoverLiftCardState extends State<HoverLiftCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MouseRegion(
      cursor: widget.onTap != null ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: widget.padding,
          transform: _hovered ? (Matrix4.identity()..setTranslationRaw(0, -4, 0)) : Matrix4.identity(),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: _hovered
                ? [
                    BoxShadow(
                      color: theme.colorScheme.primary.withValues(alpha: 0.14),
                      blurRadius: 22,
                      offset: const Offset(0, 10),
                    ),
                  ]
                : [],
          ),
          child: widget.child,
        ),
      ),
    );
  }
}
