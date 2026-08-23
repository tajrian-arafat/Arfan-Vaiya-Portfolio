import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio/features/public/providers/page_provider.dart';
import 'package:portfolio/features/public/widgets/interactive_effects.dart';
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
  bool _showScrollTop = false;

  GlobalKey _keyFor(String sectionKey) =>
      _sectionKeys.putIfAbsent(sectionKey, GlobalKey.new);

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final show = _scrollController.offset > 420;
    if (show != _showScrollTop) setState(() => _showScrollTop = show);
  }

  void _scrollToTop() {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeInOutCubic,
    );
  }

  void _scrollToSection(String target, {int attempt = 0}) {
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

    if (attempt < 8) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToSection(target, attempt: attempt + 1);
      });
      return;
    }

    if (_scrollController.hasClients) {
      final extent = _scrollController.position.maxScrollExtent;
      final offset = normalized == 'hero'
          ? 0.0
          : normalized == 'contact_form'
              ? extent
              : extent * 0.5;
      _scrollController.animateTo(
        offset,
        duration: const Duration(milliseconds: 650),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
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
        child: InteractiveSiteShell(
          child: _PublicPageContent(
            page: page,
            scrollController: _scrollController,
            keyFor: _keyFor,
            onNavigate: _scrollToSection,
            showScrollTop: _showScrollTop,
            onScrollToTop: _scrollToTop,
          ),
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
    required this.showScrollTop,
    required this.onScrollToTop,
  });

  final Map<String, dynamic> page;
  final ScrollController scrollController;
  final GlobalKey Function(String) keyFor;
  final void Function(String) onNavigate;
  final bool showScrollTop;
  final VoidCallback onScrollToTop;

  @override
  Widget build(BuildContext context) {
    final sections = (page['sections'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    final navigation = (page['navigation'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    final demoActive = page['demo_content_active'] as bool? ?? false;
    final site = page['site'] as Map<String, dynamic>? ?? {};
    final contact = page['contact'] as Map<String, dynamic>? ?? {};
    final theme = Theme.of(context);

    final sectionWidgets = sections.map((section) {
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
    }).toList();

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
            delegate: SliverChildListDelegate([
              ...sectionWidgets,
              SiteFooter(page: page, onNavigate: onNavigate),
            ]),
          ),
        ],
      ),
      floatingActionButton: AnimatedScale(
        scale: showScrollTop ? 1 : 0,
        duration: const Duration(milliseconds: 200),
        child: AnimatedOpacity(
          opacity: showScrollTop ? 1 : 0,
          duration: const Duration(milliseconds: 200),
          child: FloatingActionButton(
            onPressed: onScrollToTop,
            tooltip: 'Scroll to top',
            backgroundColor: theme.colorScheme.secondary,
            foregroundColor: Colors.white,
            child: const Icon(Icons.keyboard_arrow_up_rounded, size: 30),
          ),
        ),
      ),
    );
  }
}
