import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio/features/public/providers/page_provider.dart';
import 'package:portfolio/features/public/widgets/section_widgets.dart';

class PublicHomePage extends ConsumerStatefulWidget {
  const PublicHomePage({super.key});

  @override
  ConsumerState<PublicHomePage> createState() => _PublicHomePageState();
}

class _PublicHomePageState extends ConsumerState<PublicHomePage> {
  final _sectionKeys = <String, GlobalKey>{};

  GlobalKey _keyFor(String sectionKey) =>
      _sectionKeys.putIfAbsent(sectionKey, GlobalKey.new);

  void _scrollToSection(String target) {
    final key = _sectionKeys[target];
    if (key?.currentContext != null) {
      Scrollable.ensureVisible(
        key!.currentContext!,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final pageAsync = ref.watch(activePublicPageProvider);

    return pageAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.cloud_off, size: 48, color: Theme.of(context).colorScheme.error),
                const SizedBox(height: 16),
                Text('Unable to load portfolio', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                Text(
                  error.toString(),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => ref.invalidate(activePublicPageProvider),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
      ),
      data: (page) => _PublicPageContent(
        page: page,
        keyFor: _keyFor,
        onNavigate: _scrollToSection,
      ),
    );
  }
}

class _PublicPageContent extends StatelessWidget {
  const _PublicPageContent({
    required this.page,
    required this.keyFor,
    required this.onNavigate,
  });

  final Map<String, dynamic> page;
  final GlobalKey Function(String) keyFor;
  final void Function(String) onNavigate;

  @override
  Widget build(BuildContext context) {
    final sections = (page['sections'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    final navigation = (page['navigation'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    final demoActive = page['demo_content_active'] as bool? ?? false;
    final site = page['site'] as Map<String, dynamic>? ?? {};

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          if (demoActive) const SliverToBoxAdapter(child: DemoBanner()),
          SliverAppBar(
            pinned: true,
            floating: true,
            title: Text(site['site_name'] as String? ?? 'Portfolio'),
            actions: [
              if (MediaQuery.sizeOf(context).width > 600)
                ...navigation.map((item) {
                  return TextButton(
                    onPressed: () => onNavigate(item['target'] as String? ?? ''),
                    child: Text(item['label'] as String? ?? ''),
                  );
                }),
              const SizedBox(width: 8),
            ],
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                if (index < sections.length) {
                  final section = sections[index];
                  final sectionKey = section['key'] as String? ?? '';
                  return KeyedSubtree(
                    key: keyFor(sectionKey),
                    child: buildSectionWidget(key: sectionKey, page: page, section: section),
                  );
                }
                return SiteFooter(page: page);
              },
              childCount: sections.length + 1,
            ),
          ),
        ],
      ),
    );
  }
}
