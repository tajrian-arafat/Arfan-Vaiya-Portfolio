import 'package:flutter/material.dart';

class AppDecorations {
  static const double maxContentWidth = 1200;
  static const double sectionPaddingY = 88;
  static const double sectionPaddingYCompact = 64;

  static BoxShadow cardShadow(Color primary) => BoxShadow(
        color: primary.withValues(alpha: 0.08),
        blurRadius: 32,
        offset: const Offset(0, 12),
      );

  static BoxDecoration heroGradient(Color primary, Color background) => BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            primary.withValues(alpha: 0.06),
            background,
            background,
          ],
          stops: const [0, 0.45, 1],
        ),
      );

  static Widget goldDivider(BuildContext context) {
    final accent = Theme.of(context).colorScheme.secondary;
    return Container(
      width: 56,
      height: 3,
      margin: const EdgeInsets.only(top: 16, bottom: 8),
      decoration: BoxDecoration(
        color: accent,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.eyebrow,
    this.center = false,
  });

  final String title;
  final String? subtitle;
  final String? eyebrow;
  final bool center;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final align = center ? CrossAxisAlignment.center : CrossAxisAlignment.start;

    return Column(
      crossAxisAlignment: align,
      children: [
        if (eyebrow != null && eyebrow!.isNotEmpty)
          Text(
            eyebrow!.toUpperCase(),
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.secondary,
              letterSpacing: 2,
              fontSize: 11,
            ),
            textAlign: center ? TextAlign.center : TextAlign.start,
          ),
        if (eyebrow != null) const SizedBox(height: 8),
        Text(
          title,
          style: theme.textTheme.headlineMedium,
          textAlign: center ? TextAlign.center : TextAlign.start,
        ),
        AppDecorations.goldDivider(context),
        if (subtitle != null && subtitle!.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            subtitle!,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
              height: 1.6,
            ),
            textAlign: center ? TextAlign.center : TextAlign.start,
          ),
        ],
      ],
    );
  }
}

class FadeInSection extends StatefulWidget {
  const FadeInSection({super.key, required this.child});

  final Widget child;

  @override
  State<FadeInSection> createState() => _FadeInSectionState();
}

class _FadeInSectionState extends State<FadeInSection> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _opacity = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0, 0.04), end: Offset.zero).animate(_opacity);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(position: _slide, child: widget.child),
    );
  }
}
