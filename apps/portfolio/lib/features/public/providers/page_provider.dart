import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio/core/api/api_client.dart';

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());

final publicPageProvider = FutureProvider.family<Map<String, dynamic>, String?>(
  (ref, previewToken) async {
    final client = ref.watch(apiClientProvider);
    return client.getPublicPage(previewToken: previewToken);
  },
);

final previewTokenProvider = StateProvider<String?>((ref) => null);

final activePublicPageProvider = FutureProvider<Map<String, dynamic>>((ref) {
  final previewToken = ref.watch(previewTokenProvider);
  return ref.watch(publicPageProvider(previewToken).future);
});
