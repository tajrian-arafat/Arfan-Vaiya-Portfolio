import 'package:flutter/material.dart';

/// Provides reliable section scrolling across the public site.
class SectionNavigator extends InheritedWidget {
  const SectionNavigator({
    super.key,
    required this.scrollTo,
    required super.child,
  });

  final void Function(String target) scrollTo;

  static SectionNavigator? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<SectionNavigator>();
  }

  static void go(BuildContext context, String target) {
    maybeOf(context)?.scrollTo(target);
  }

  @override
  bool updateShouldNotify(SectionNavigator oldWidget) => scrollTo != oldWidget.scrollTo;
}

/// Normalizes section keys used by CMS settings and navigation targets.
String normalizeSectionTarget(String target) {
  final key = target.trim();
  return switch (key.toLowerCase()) {
    'home' => 'hero',
    'contact' => 'contact_form',
    'media' => 'media_videos',
    'videos' => 'media_videos',
    'review' => 'testimonials',
    'reviews' => 'testimonials',
    _ => key,
  };
}
