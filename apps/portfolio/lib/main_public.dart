import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio/features/public/providers/page_provider.dart';
import 'package:portfolio/features/public/public_app.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:portfolio/features/admin/providers/admin_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
      ],
      child: const _PublicAppBootstrap(),
    ),
  );
}

class _PublicAppBootstrap extends ConsumerWidget {
  const _PublicAppBootstrap();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final previewToken = Uri.base.queryParameters['preview_token'];
    if (previewToken != null && previewToken.isNotEmpty) {
      ref.read(previewTokenProvider.notifier).state = previewToken;
    }
    return const PublicApp();
  }
}
