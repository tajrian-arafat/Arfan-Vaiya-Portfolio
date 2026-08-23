import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio/features/public/providers/page_provider.dart';
import 'package:portfolio/features/public/widgets/section_navigator.dart';
import 'package:portfolio/features/public/widgets/site_navigation.dart';
import 'package:portfolio/features/public/widgets/section_widgets.dart';

class PublicHomePage extends ConsumerStatefulWidget {
  const PublicHomePage({super.key});

  @override
  ConsumerState<PublicHomePage> createState() => _PublicHomePageState();
}

class _PublicHomePageState extends ConsumerState<PublicHomePage> {
  final _scrollController = ScrollController();
  final _sectionKeys = <String, GlobalKey>{};

  GlobalKey _keyFor(String sectionKey) =>
      _sectionKeys.putIfAbsent(sectionKey, GlobalKey.new);

  void _scrollToSection(String target) {
    final normalized = normalizeSectionTarget(target);
    final key = _sectionKeys[normalized];
    final context = key?.currentContext;
    if (context != null) {
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 650),
        curve: Curves.easeInOutCubic,
        alignment: 0.06,
      );
      return;
    }
    // Fallback: scroll toward bottom for contact if key missing
    if (normalized == 'contact_form' && _scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 650),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pageAsync = ref.watch(activePublicPageProvider);

    return pageAsync.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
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
                Text(error.toString(), textAlign: TextAlign.center),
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
      data: (page) => SectionNavigator(
        scrollTo: _scrollToSection,
        child: _PublicPageContent(
          page: page,
          scrollController: _scrollController,
          keyFor: _keyFor,
          onNavigate: _scrollToSection,
        ),
      ),
    );
  }
}

class _PublicPageContent extends StatelessWidget {
  const _PublicPageContent({
    required this.page,
    required this.scrollController,
    required this.keyFor,
    required this.onNavigate,
  });

  final Map<String, dynamic> page;
  final ScrollController scrollController;
  final GlobalKey Function(String) keyFor;
  final void Function(String) onNavigate;

  @override
  Widget build(BuildContext context) {
    final sections = (page['sections'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    final navigation = (page['navigation'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    final demoActive = page['demo_content_active'] as bool? ?? false;
    final site = page['site'] as Map<String, dynamic>? ?? {};
    final contact = page['contact'] as Map<String, dynamic>? ?? {};

    return Scaffold(
      body: CustomScrollView(
        controller: scrollController,
        slivers: [
          if (demoActive) const SliverToBoxAdapter(child: DemoBanner()),
          SiteNavigation(
            site: site,
            navigation: navigation,
            contact: contact,
            onNavigate: onNavigate,
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                if (index < sections.length) {
                  final section = sections[index];
                  final sectionKey = section['key'] as String? ?? '';
                  return KeyedSubtree(
                    key: keyFor(sectionKey),
                    child: buildSectionWidget(
                      key: sectionKey,
                      page: page,
                      section: section,
                      onNavigate: onNavigate,
                    ),
                  );
                }
                return SiteFooter(page: page, onNavigate: onNavigate);
              },
              childCount: sections.length + 1,
            ),
          ),
        ],
      ),
    );
  }
}
