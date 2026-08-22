import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio/core/api/api_client.dart';
import 'package:portfolio/features/public/providers/page_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _tokenKey = 'admin_access_token';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('SharedPreferences must be overridden at startup');
});

final adminApiClientProvider = Provider<ApiClient>((ref) {
  final token = ref.watch(authTokenProvider);
  return ApiClient(token: token);
});

final authTokenProvider = StateNotifierProvider<AuthTokenNotifier, String?>((ref) {
  return AuthTokenNotifier(ref.watch(sharedPreferencesProvider));
});

class AuthTokenNotifier extends StateNotifier<String?> {
  AuthTokenNotifier(this._prefs) : super(_prefs.getString(_tokenKey));

  final SharedPreferences _prefs;

  Future<void> setToken(String? token) async {
    state = token;
    if (token == null) {
      await _prefs.remove(_tokenKey);
    } else {
      await _prefs.setString(_tokenKey, token);
    }
  }

  Future<void> clear() => setToken(null);
}

final authStateProvider = Provider<AuthState>((ref) {
  final token = ref.watch(authTokenProvider);
  return token != null ? AuthState.authenticated : AuthState.unauthenticated;
});

enum AuthState { authenticated, unauthenticated }

final loginProvider = AsyncNotifierProvider<LoginNotifier, void>(LoginNotifier.new);

class LoginNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> login(String email, String password) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final client = ref.read(apiClientProvider);
      final result = await client.login(email, password);
      final token = result['access_token'] as String?;
      if (token == null) throw Exception('No access token returned');
      await ref.read(authTokenProvider.notifier).setToken(token);
      ref.invalidate(dashboardProvider);
      ref.invalidate(adminPageProvider);
      ref.invalidate(servicesListProvider);
    });
  }

  Future<void> logout() async {
    await ref.read(authTokenProvider.notifier).clear();
    ref.invalidate(dashboardProvider);
    ref.invalidate(adminPageProvider);
    ref.invalidate(servicesListProvider);
  }
}

final dashboardProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final client = ref.watch(adminApiClientProvider);
  return client.getDashboard();
});

final adminPageProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final client = ref.watch(adminApiClientProvider);
  return client.getAdminPage();
});

final servicesListProvider = FutureProvider<List<dynamic>>((ref) async {
  final client = ref.watch(adminApiClientProvider);
  return client.listServices();
});

final adminSectionProvider = StateProvider<AdminSection>((ref) => AdminSection.dashboard);

enum AdminSection { dashboard, profile, services, seo }

final publishProvider = AsyncNotifierProvider<PublishNotifier, int?>(PublishNotifier.new);

class PublishNotifier extends AsyncNotifier<int?> {
  @override
  Future<int?> build() async => null;

  Future<int> publishAll() async {
    state = const AsyncLoading();
    late int count;
    state = await AsyncValue.guard(() async {
      final client = ref.read(adminApiClientProvider);
      count = await client.publishAll();
      ref.invalidate(dashboardProvider);
      ref.invalidate(adminPageProvider);
      ref.invalidate(servicesListProvider);
      return count;
    });
    return count;
  }
}

final previewProvider = AsyncNotifierProvider<PreviewNotifier, String?>(PreviewNotifier.new);

class PreviewNotifier extends AsyncNotifier<String?> {
  @override
  Future<String?> build() async => null;

  Future<String> fetchPreviewToken() async {
    state = const AsyncLoading();
    late String token;
    state = await AsyncValue.guard(() async {
      final client = ref.read(adminApiClientProvider);
      token = await client.getPreviewToken();
      return token;
    });
    return token;
  }
}

final profileSaveProvider = AsyncNotifierProvider<ProfileSaveNotifier, void>(ProfileSaveNotifier.new);

class ProfileSaveNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> save(Map<String, dynamic> payload) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final client = ref.read(adminApiClientProvider);
      await client.updateProfile(payload);
      ref.invalidate(adminPageProvider);
      ref.invalidate(dashboardProvider);
    });
  }
}

final seoSaveProvider = AsyncNotifierProvider<SeoSaveNotifier, void>(SeoSaveNotifier.new);

class SeoSaveNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> save(Map<String, dynamic> payload) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final client = ref.read(adminApiClientProvider);
      await client.updateSeo(payload);
      ref.invalidate(adminPageProvider);
    });
  }
}

final serviceCreateProvider = AsyncNotifierProvider<ServiceCreateNotifier, void>(ServiceCreateNotifier.new);

class ServiceCreateNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<void> create(Map<String, dynamic> payload) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final client = ref.read(adminApiClientProvider);
      await client.createService(payload);
      ref.invalidate(servicesListProvider);
      ref.invalidate(dashboardProvider);
    });
  }
}
