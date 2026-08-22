import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio/core/theme/app_theme.dart';
import 'package:portfolio/features/admin/admin_dashboard_page.dart';
import 'package:portfolio/features/admin/admin_login_page.dart';
import 'package:portfolio/features/admin/providers/admin_providers.dart';

class AdminApp extends ConsumerWidget {
  const AdminApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);
    final theme = AppTheme.fromApiTheme({});

    return MaterialApp(
      title: 'Portfolio Admin',
      theme: theme,
      debugShowCheckedModeBanner: false,
      routes: {
        '/login': (_) => const AdminLoginPage(),
        '/dashboard': (_) => const AdminDashboardPage(),
      },
      home: authState == AuthState.authenticated
          ? const AdminDashboardPage()
          : const AdminLoginPage(),
    );
  }
}
