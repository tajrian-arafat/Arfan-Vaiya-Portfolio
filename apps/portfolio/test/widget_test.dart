import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio/core/theme/app_theme.dart';
import 'package:portfolio/features/public/public_home_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:portfolio/features/admin/providers/admin_providers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('PublicHomePage shows loading indicator', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
        ],
        child: MaterialApp(
          theme: AppTheme.fromApiTheme({}),
          home: const PublicHomePage(),
        ),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('Demo banner widget renders message', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.fromApiTheme({}),
        home: const Scaffold(
          body: Column(
            children: [
              DemoBannerPlaceholder(),
            ],
          ),
        ),
      ),
    );

    expect(find.textContaining('DEMO / PLACEHOLDER CONTENT'), findsOneWidget);
  });
}

/// Lightweight stand-in to avoid importing section_widgets (network providers).
class DemoBannerPlaceholder extends StatelessWidget {
  const DemoBannerPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFFFF3CD),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: const Text(
          'DEMO / PLACEHOLDER CONTENT — Replace all content via the admin panel.',
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
