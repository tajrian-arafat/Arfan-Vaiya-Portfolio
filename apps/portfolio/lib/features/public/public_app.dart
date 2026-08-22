import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio/core/theme/app_theme.dart';
import 'package:portfolio/features/public/providers/page_provider.dart';
import 'package:portfolio/features/public/public_home_page.dart';

class PublicApp extends ConsumerWidget {
  const PublicApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pageAsync = ref.watch(activePublicPageProvider);

    final theme = pageAsync.maybeWhen(
      data: (page) {
        final themeData = page['theme'] as Map<String, dynamic>? ?? {};
        return AppTheme.fromApiTheme(themeData);
      },
      orElse: () => AppTheme.fromApiTheme({}),
    );

    final title = pageAsync.maybeWhen(
      data: (page) {
        final seo = page['seo'] as Map<String, dynamic>? ?? {};
        return seo['page_title'] as String? ?? 'Portfolio';
      },
      orElse: () => 'Portfolio',
    );

    return MaterialApp(
      title: title,
      theme: theme,
      debugShowCheckedModeBanner: false,
      home: const PublicHomePage(),
    );
  }
}
