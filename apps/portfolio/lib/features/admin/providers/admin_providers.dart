import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio/core/api/api_client.dart';
import 'package:portfolio/features/public/providers/page_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _tokenKey = 'admin_access_token';
const _refreshKey = 'admin_refresh_token';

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

  String? get refreshToken => _prefs.getString(_refreshKey);

  Future<void> setSession({required String accessToken, String? refreshToken}) async {
    state = accessToken;
    await _prefs.setString(_tokenKey, accessToken);
    if (refreshToken != null) {
      await _prefs.setString(_refreshKey, refreshToken);
    }
  }

  Future<void> setToken(String? token) async {
    state = token;
    if (token == null) {
      await _prefs.remove(_tokenKey);
      await _prefs.remove(_refreshKey);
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

enum AdminSection {
  dashboard,
  profile,
  media,
  sections,
  statistics,
  services,
  qualifications,
  experience,
  testimonials,
  videos,
  gallery,
  organizations,
  locations,
  navigation,
  contact,
  theme,
  cta,
  footer,
  seo,
  inquiries,
  social,
}

String adminSectionLabel(AdminSection section) => switch (section) {
      AdminSection.dashboard => 'Dashboard',
      AdminSection.profile => 'Profile & Hero',
      AdminSection.media => 'Media Library',
      AdminSection.sections => 'Sections',
      AdminSection.statistics => 'Statistics',
      AdminSection.services => 'Services',
      AdminSection.qualifications => 'Qualifications',
      AdminSection.experience => 'Experience',
      AdminSection.testimonials => 'Testimonials',
      AdminSection.videos => 'Videos',
      AdminSection.gallery => 'Gallery',
      AdminSection.organizations => 'Organizations',
      AdminSection.locations => 'Locations',
      AdminSection.navigation => 'Navigation',
      AdminSection.contact => 'Contact',
      AdminSection.theme => 'Theme',
      AdminSection.cta => 'CTA Banner',
      AdminSection.footer => 'Footer',
      AdminSection.seo => 'SEO',
      AdminSection.inquiries => 'Inquiries',
      AdminSection.social => 'Social Links',
    };

IconData adminSectionIcon(AdminSection section) => switch (section) {
      AdminSection.dashboard => Icons.dashboard,
      AdminSection.profile => Icons.person,
      AdminSection.media => Icons.photo_library,
      AdminSection.sections => Icons.view_module,
      AdminSection.statistics => Icons.insights,
      AdminSection.services => Icons.medical_services,
      AdminSection.qualifications => Icons.school,
      AdminSection.experience => Icons.work_history,
      AdminSection.testimonials => Icons.format_quote,
      AdminSection.videos => Icons.play_circle,
      AdminSection.gallery => Icons.collections,
      AdminSection.organizations => Icons.business,
      AdminSection.locations => Icons.location_on,
      AdminSection.navigation => Icons.menu,
      AdminSection.contact => Icons.contact_mail,
      AdminSection.theme => Icons.palette,
      AdminSection.cta => Icons.campaign,
      AdminSection.footer => Icons.vertical_align_bottom,
      AdminSection.seo => Icons.search,
      AdminSection.inquiries => Icons.inbox,
      AdminSection.social => Icons.share,
    };

/// Maps public page section keys to the admin panel that edits their content.
AdminSection? adminSectionForPageKey(String key) => switch (key) {
      'hero' || 'about' => AdminSection.profile,
      'contact_strip' || 'contact_form' => AdminSection.contact,
      'statistics' => AdminSection.statistics,
      'services' => AdminSection.services,
      'qualifications' => AdminSection.qualifications,
      'experience' => AdminSection.experience,
      'organizations' => AdminSection.organizations,
      'media_videos' || 'videos' => AdminSection.videos,
      'gallery' => AdminSection.gallery,
      'testimonials' => AdminSection.testimonials,
      'locations' => AdminSection.locations,
      'cta_banner' => AdminSection.cta,
      _ => null,
    };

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
      await ref.read(authTokenProvider.notifier).setSession(
            accessToken: token,
            refreshToken: result['refresh_token'] as String?,
          );
      _invalidateAll(ref);
    });
  }

  Future<void> logout() async {
    await ref.read(authTokenProvider.notifier).clear();
    _invalidateAll(ref);
  }
}

void _invalidateAll(Ref ref) {
  ref.invalidate(dashboardProvider);
  ref.invalidate(adminPageProvider);
  ref.invalidate(servicesListProvider);
}

Future<T> _withAuthRetry<T>(Ref ref, Future<T> Function(ApiClient client) action) async {
  final client = ref.read(adminApiClientProvider);
  try {
    return await action(client);
  } on ApiException catch (error) {
    if (error.statusCode != 401) rethrow;
    final refresh = ref.read(authTokenProvider.notifier).refreshToken;
    if (refresh == null || refresh.isEmpty) {
      await ref.read(authTokenProvider.notifier).clear();
      rethrow;
    }
    try {
      final next = await ApiClient().refreshAccessToken(refresh);
      await ref.read(authTokenProvider.notifier).setSession(accessToken: next, refreshToken: refresh);
      return await action(ApiClient(token: next));
    } catch (_) {
      await ref.read(authTokenProvider.notifier).clear();
      rethrow;
    }
  }
}

final dashboardProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  return _withAuthRetry(ref, (client) => client.getDashboard());
});

final adminPageProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  return _withAuthRetry(ref, (client) => client.getAdminPage());
});

final servicesListProvider = FutureProvider<List<dynamic>>((ref) async {
  return _withAuthRetry(ref, (client) => client.listServices());
});

final adminSectionProvider = StateProvider<AdminSection>((ref) => AdminSection.dashboard);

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
      _invalidateAll(ref);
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
      _invalidateAll(ref);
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
      _invalidateAll(ref);
    });
  }
}
