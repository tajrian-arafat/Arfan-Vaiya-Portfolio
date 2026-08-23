import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio/core/config/app_config.dart';
import 'package:portfolio/features/admin/providers/admin_providers.dart';
import 'package:portfolio/features/admin/widgets/admin_panels.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> _openPublicSite() async {
  final url = '${AppConfig.apiBaseUrl.replaceAll(RegExp(r'/+$'), '')}/site/';
  final uri = Uri.parse(url);
  if (await canLaunchUrl(uri)) {
    await launchUrl(uri, webOnlyWindowName: '_blank');
  } else {
    await Clipboard.setData(ClipboardData(text: url));
  }
}

class AdminDashboardPage extends ConsumerWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final section = ref.watch(adminSectionProvider);
    final isWide = MediaQuery.sizeOf(context).width > 960;

    return Scaffold(
      appBar: AppBar(
        title: Text(isWide ? 'Dr. Arfanullah Raihan — Admin' : 'Admin'),
        actions: [
          if (isWide) ...[
            TextButton.icon(
              onPressed: () => _openPublicSite(),
              icon: const Icon(Icons.open_in_new, size: 18),
              label: const Text('View Site'),
            ),
            const _PreviewButton(),
            const SizedBox(width: 8),
            const _PublishButton(),
          ] else ...[
            const _PublishButton(),
            PopupMenuButton<String>(
              onSelected: (value) async {
                if (value == 'site') await _openPublicSite();
                if (value == 'logout') {
                  await ref.read(loginProvider.notifier).logout();
                  if (context.mounted) Navigator.of(context).pushReplacementNamed('/login');
                }
              },
              itemBuilder: (context) => const [
                PopupMenuItem(value: 'site', child: Text('View Site')),
                PopupMenuItem(value: 'logout', child: Text('Logout')),
              ],
            ),
          ],
          if (isWide)
            IconButton(
              icon: const Icon(Icons.logout),
              tooltip: 'Logout',
              onPressed: () async {
                await ref.read(loginProvider.notifier).logout();
                if (context.mounted) Navigator.of(context).pushReplacementNamed('/login');
              },
            ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: isWide ? null : _AdminDrawer(selected: section),
      body: Row(
        children: [
          if (isWide)
            SizedBox(
              width: 260,
              child: _AdminSidebar(selected: section),
            ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: section == AdminSection.dashboard
                  ? const _DashboardPanel()
                  : section == AdminSection.seo
                      ? const _SeoPanel()
                      : buildAdminPanel(section),
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminSidebar extends ConsumerWidget {
  const _AdminSidebar({required this.selected});

  final AdminSection selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Material(
      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.04),
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 12),
        children: AdminSection.values.map((s) {
          return ListTile(
            leading: Icon(adminSectionIcon(s)),
            title: Text(adminSectionLabel(s), style: const TextStyle(fontSize: 14)),
            selected: selected == s,
            onTap: () => ref.read(adminSectionProvider.notifier).state = s,
          );
        }).toList(),
      ),
    );
  }
}

class _AdminDrawer extends ConsumerWidget {
  const _AdminDrawer({required this.selected});

  final AdminSection selected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const DrawerHeader(
            decoration: BoxDecoration(color: Color(0xFF0D3B66)),
            child: Text('Eye Care Admin', style: TextStyle(color: Colors.white, fontSize: 20)),
          ),
          ...AdminSection.values.map((s) {
            return ListTile(
              leading: Icon(adminSectionIcon(s)),
              title: Text(adminSectionLabel(s)),
              selected: selected == s,
              onTap: () {
                ref.read(adminSectionProvider.notifier).state = s;
                Navigator.pop(context);
              },
            );
          }),
        ],
      ),
    );
  }
}

class _DashboardPanel extends ConsumerWidget {
  const _DashboardPanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(dashboardProvider);
    final pageAsync = ref.watch(adminPageProvider);

    return statsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Could not load dashboard', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            Text('$e'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () async {
                await ref.read(loginProvider.notifier).logout();
                if (context.mounted) {
                  Navigator.of(context).pushNamedAndRemoveUntil('/login', (_) => false);
                }
              },
              child: const Text('Sign in again'),
            ),
          ],
        ),
      ),
      data: (stats) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Dashboard', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text(
              'Edit every image, text, and section from the sidebar. Click Publish when ready.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                _StatCard(label: 'Services', value: '${stats['published_services'] ?? 0}', icon: Icons.medical_services),
                _StatCard(label: 'Testimonials', value: '${stats['published_testimonials'] ?? 0}', icon: Icons.format_quote),
                _StatCard(label: 'Inquiries', value: '${stats['inquiries_new'] ?? 0}', icon: Icons.mail),
                _StatCard(label: 'Media', value: '${stats['media_count'] ?? 0}', icon: Icons.image),
                _StatCard(label: 'Sections', value: '${stats['sections_visible'] ?? 0}', icon: Icons.view_module),
              ],
            ),
            const SizedBox(height: 32),
            pageAsync.when(
              loading: () => const SizedBox.shrink(),
              error: (_, _) => const SizedBox.shrink(),
              data: (page) {
                final profile = page['profile'] as Map<String, dynamic>? ?? {};
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Live Site Overview', style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 12),
                        _OverviewRow('Doctor', profile['display_name'] as String? ?? '—'),
                        _OverviewRow('Title', profile['professional_title'] as String? ?? '—'),
                        _OverviewRow('Headline', profile['headline'] as String? ?? '—'),
                      ],
                    ),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value, required this.icon});

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 160,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 12),
              Text(value, style: Theme.of(context).textTheme.headlineMedium),
              Text(label, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

class _OverviewRow extends StatelessWidget {
  const _OverviewRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(width: 120, child: Text(label, style: Theme.of(context).textTheme.bodySmall)),
          Expanded(child: Text(value, style: Theme.of(context).textTheme.bodyMedium)),
        ],
      ),
    );
  }
}

class _SeoPanel extends ConsumerStatefulWidget {
  const _SeoPanel();

  @override
  ConsumerState<_SeoPanel> createState() => _SeoPanelState();
}

class _SeoPanelState extends ConsumerState<_SeoPanel> {
  final _pageTitle = TextEditingController();
  final _metaDescription = TextEditingController();
  final _keywords = TextEditingController();
  final _canonicalUrl = TextEditingController();
  bool _initialized = false;

  @override
  void dispose() {
    _pageTitle.dispose();
    _metaDescription.dispose();
    _keywords.dispose();
    _canonicalUrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pageAsync = ref.watch(adminPageProvider);
    final saveState = ref.watch(seoSaveProvider);

    return pageAsync.when(
      loading: () => const CircularProgressIndicator(),
      error: (e, _) => Text('$e'),
      data: (page) {
        final seo = page['seo'] as Map<String, dynamic>? ?? {};
        if (!_initialized) {
          _pageTitle.text = seo['page_title'] as String? ?? '';
          _metaDescription.text = seo['meta_description'] as String? ?? '';
          _keywords.text = seo['keywords'] as String? ?? '';
          _canonicalUrl.text = seo['canonical_url'] as String? ?? '';
          _initialized = true;
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('SEO Settings', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    TextField(controller: _pageTitle, decoration: const InputDecoration(labelText: 'Page Title')),
                    const SizedBox(height: 12),
                    TextField(controller: _metaDescription, decoration: const InputDecoration(labelText: 'Meta Description'), maxLines: 3),
                    const SizedBox(height: 12),
                    TextField(controller: _keywords, decoration: const InputDecoration(labelText: 'Keywords')),
                    const SizedBox(height: 12),
                    TextField(controller: _canonicalUrl, decoration: const InputDecoration(labelText: 'Canonical URL')),
                    const SizedBox(height: 20),
                    Align(
                      alignment: Alignment.centerRight,
                      child: ElevatedButton(
                        onPressed: saveState.isLoading
                            ? null
                            : () => ref.read(seoSaveProvider.notifier).save({
                                  'page_title': _pageTitle.text.trim(),
                                  'meta_description': _metaDescription.text.trim(),
                                  'keywords': _keywords.text.trim(),
                                  'canonical_url': _canonicalUrl.text.trim(),
                                }),
                        child: const Text('Save SEO'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _PreviewButton extends ConsumerWidget {
  const _PreviewButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return OutlinedButton.icon(
      onPressed: () async {
        try {
          final token = await ref.read(previewProvider.notifier).fetchPreviewToken();
          final url = '${AppConfig.apiBaseUrl.replaceAll(RegExp(r'/+$'), '')}/site/?preview_token=$token';
          await Clipboard.setData(ClipboardData(text: url));
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Preview URL copied')));
          }
        } catch (e) {
          if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$e')));
        }
      },
      icon: const Icon(Icons.visibility, size: 18),
      label: const Text('Preview'),
    );
  }
}

class _PublishButton extends ConsumerWidget {
  const _PublishButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final publishState = ref.watch(publishProvider);
    return ElevatedButton.icon(
      onPressed: publishState.isLoading
          ? null
          : () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Publish all changes?'),
                  content: const Text('This makes all draft content live on the public website.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                    ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Publish')),
                  ],
                ),
              );
              if (ok != true) return;
              final count = await ref.read(publishProvider.notifier).publishAll();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Published $count item(s)')));
              }
            },
      icon: const Icon(Icons.publish, size: 18),
      label: const Text('Publish'),
    );
  }
}
