import 'package:flutter/material.dart';

/// Subtle lift + scale on hover. Transform only — no overlay layers.
class HoverLift extends StatefulWidget {
  const HoverLift({
    super.key,
    required this.child,
    this.lift = 4,
    this.scale = 1.015,
    this.enabled = true,
  });

  final Widget child;
  final double lift;
  final double scale;
  final bool enabled;

  @override
  State<HoverLift> createState() => _HoverLiftState();
}

class _HoverLiftState extends State<HoverLift> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: AnimatedScale(
        scale: _hovered ? widget.scale : 1,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          transform: _hovered
              ? (Matrix4.identity()..setTranslationRaw(0, -widget.lift, 0))
              : Matrix4.identity(),
          child: widget.child,
        ),
      ),
    );
  }
}

/// Nav link with underline hover — no full-page side effects.
class NavLinkButton extends StatefulWidget {
  const NavLinkButton({
    super.key,
    required this.label,
    required this.onTap,
    this.dark = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool dark;

  @override
  State<NavLinkButton> createState() => _NavLinkButtonState();
}

class _NavLinkButtonState extends State<NavLinkButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final idle = widget.dark ? const Color(0xFF2D3748) : Colors.white.withValues(alpha: 0.92);
    final active = widget.dark ? Theme.of(context).colorScheme.secondary : Colors.white;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: TextButton(
        onPressed: widget.onTap,
        style: TextButton.styleFrom(
          foregroundColor: active,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.label,
              style: TextStyle(
                color: _hovered ? active : idle,
                fontWeight: _hovered ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              margin: const EdgeInsets.only(top: 4),
              height: 2,
              width: _hovered ? 22 : 0,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.secondary,
                borderRadius: BorderRadius.circular(1),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
