import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio/core/config/app_config.dart';
import 'package:portfolio/features/admin/providers/admin_providers.dart';

class AdminDashboardPage extends ConsumerWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final section = ref.watch(adminSectionProvider);
    final isWide = MediaQuery.sizeOf(context).width > 900;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Portfolio Admin'),
        actions: [
          TextButton.icon(
            onPressed: () {
              final url = AppConfig.apiBaseUrl.replaceAll(RegExp(r'/+$'), '');
              // ignore: deprecated_member_use
              Clipboard.setData(ClipboardData(text: '$url/site/'));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Public site URL copied — open /site/ on your backend host')),
              );
            },
            icon: const Icon(Icons.open_in_new, size: 18),
            label: const Text('View Site'),
          ),
          _PreviewButton(),
          const SizedBox(width: 8),
          _PublishButton(),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: () async {
              await ref.read(loginProvider.notifier).logout();
              if (context.mounted) {
                Navigator.of(context).pushReplacementNamed('/login');
              }
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: isWide ? null : _AdminDrawer(selected: section),
      body: Row(
        children: [
          if (isWide) _AdminSidebar(selected: section),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: switch (section) {
                AdminSection.dashboard => const _DashboardPanel(),
                AdminSection.profile => const _ProfilePanel(),
                AdminSection.services => const _ServicesPanel(),
                AdminSection.seo => const _SeoPanel(),
              },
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
    return NavigationRail(
      selectedIndex: selected.index,
      extended: MediaQuery.sizeOf(context).width > 1100,
      onDestinationSelected: (index) {
        ref.read(adminSectionProvider.notifier).state = AdminSection.values[index];
      },
      labelType: NavigationRailLabelType.all,
      destinations: const [
        NavigationRailDestination(icon: Icon(Icons.dashboard), label: Text('Dashboard')),
        NavigationRailDestination(icon: Icon(Icons.person), label: Text('Profile')),
        NavigationRailDestination(icon: Icon(Icons.work), label: Text('Services')),
        NavigationRailDestination(icon: Icon(Icons.search), label: Text('SEO')),
      ],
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
            decoration: BoxDecoration(color: Color(0xFF0B2F69)),
            child: Text('Portfolio Admin', style: TextStyle(color: Colors.white, fontSize: 20)),
          ),
          ...AdminSection.values.map((s) {
            return ListTile(
              leading: Icon(_iconForSection(s)),
              title: Text(_labelForSection(s)),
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

IconData _iconForSection(AdminSection s) => switch (s) {
      AdminSection.dashboard => Icons.dashboard,
      AdminSection.profile => Icons.person,
      AdminSection.services => Icons.work,
      AdminSection.seo => Icons.search,
    };

String _labelForSection(AdminSection s) => switch (s) {
      AdminSection.dashboard => 'Dashboard',
      AdminSection.profile => 'Profile',
      AdminSection.services => 'Services',
      AdminSection.seo => 'SEO',
    };

class _DashboardPanel extends ConsumerWidget {
  const _DashboardPanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(dashboardProvider);
    final pageAsync = ref.watch(adminPageProvider);

    return statsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Text('Error: $e'),
      data: (stats) {
        final demoActive = stats['demo_content_active'] as bool? ?? false;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Dashboard', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 24),
            if (demoActive)
              Card(
                color: const Color(0xFFFFF3CD),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.brown.shade800),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Demo content is active. Replace placeholder content and publish when ready.',
                          style: TextStyle(color: Colors.brown.shade800),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            if (demoActive) const SizedBox(height: 16),
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                _StatCard(
                  label: 'Published Services',
                  value: '${stats['published_services'] ?? 0}',
                  icon: Icons.work,
                ),
                _StatCard(
                  label: 'Draft Services',
                  value: '${stats['draft_services'] ?? 0}',
                  icon: Icons.edit_note,
                ),
                _StatCard(
                  label: 'Testimonials',
                  value: '${stats['published_testimonials'] ?? 0}',
                  icon: Icons.format_quote,
                ),
                _StatCard(
                  label: 'New Inquiries',
                  value: '${stats['inquiries_new'] ?? 0}',
                  icon: Icons.mail,
                ),
                _StatCard(
                  label: 'Visible Sections',
                  value: '${stats['sections_visible'] ?? 0}',
                  icon: Icons.view_module,
                ),
                _StatCard(
                  label: 'Media Assets',
                  value: '${stats['media_count'] ?? 0}',
                  icon: Icons.image,
                ),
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
                        Text('Site Overview', style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 16),
                        _OverviewRow('Name', profile['display_name'] as String? ?? '—'),
                        _OverviewRow('Title', profile['professional_title'] as String? ?? '—'),
                        _OverviewRow('Headline', profile['headline'] as String? ?? '—'),
                        _OverviewRow(
                          'Profile Complete',
                          stats['profile_complete'] == true ? 'Yes' : 'No',
                        ),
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
      width: 180,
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
          SizedBox(width: 140, child: Text(label, style: Theme.of(context).textTheme.bodySmall)),
          Expanded(child: Text(value, style: Theme.of(context).textTheme.bodyMedium)),
        ],
      ),
    );
  }
}

class _ProfilePanel extends ConsumerStatefulWidget {
  const _ProfilePanel();

  @override
  ConsumerState<_ProfilePanel> createState() => _ProfilePanelState();
}

class _ProfilePanelState extends ConsumerState<_ProfilePanel> {
  final _displayName = TextEditingController();
  final _title = TextEditingController();
  final _headline = TextEditingController();
  final _tagline = TextEditingController();
  final _shortBio = TextEditingController();
  final _longBio = TextEditingController();
  bool _initialized = false;

  @override
  void dispose() {
    _displayName.dispose();
    _title.dispose();
    _headline.dispose();
    _tagline.dispose();
    _shortBio.dispose();
    _longBio.dispose();
    super.dispose();
  }

  void _loadProfile(Map<String, dynamic> profile) {
    if (_initialized) return;
    _displayName.text = profile['display_name'] as String? ?? '';
    _title.text = profile['professional_title'] as String? ?? '';
    _headline.text = profile['headline'] as String? ?? '';
    _tagline.text = profile['tagline'] as String? ?? '';
    _shortBio.text = profile['short_bio'] as String? ?? '';
    _longBio.text = profile['long_bio'] as String? ?? '';
    _initialized = true;
  }

  @override
  Widget build(BuildContext context) {
    final pageAsync = ref.watch(adminPageProvider);
    final saveState = ref.watch(profileSaveProvider);

    ref.listen(profileSaveProvider, (prev, next) {
      if (next.hasValue && !next.isLoading) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile saved successfully')),
        );
      }
    });

    return pageAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Text('Error: $e'),
      data: (page) {
        final profile = page['profile'] as Map<String, dynamic>? ?? {};
        _loadProfile(profile);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Profile Editor', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    TextField(controller: _displayName, decoration: const InputDecoration(labelText: 'Display Name')),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _title,
                      decoration: const InputDecoration(labelText: 'Professional Title'),
                    ),
                    const SizedBox(height: 16),
                    TextField(controller: _headline, decoration: const InputDecoration(labelText: 'Headline')),
                    const SizedBox(height: 16),
                    TextField(controller: _tagline, decoration: const InputDecoration(labelText: 'Tagline')),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _shortBio,
                      decoration: const InputDecoration(labelText: 'Short Bio'),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _longBio,
                      decoration: const InputDecoration(labelText: 'Long Bio'),
                      maxLines: 5,
                    ),
                    const SizedBox(height: 24),
                    Align(
                      alignment: Alignment.centerRight,
                      child: ElevatedButton(
                        onPressed: saveState.isLoading ? null : _save,
                        child: saveState.isLoading
                            ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                            : const Text('Save Profile'),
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

  Future<void> _save() async {
    await ref.read(profileSaveProvider.notifier).save({
      'display_name': _displayName.text.trim(),
      'professional_title': _title.text.trim(),
      'headline': _headline.text.trim(),
      'tagline': _tagline.text.trim(),
      'short_bio': _shortBio.text.trim(),
      'long_bio': _longBio.text.trim(),
    });
  }
}

class _ServicesPanel extends ConsumerStatefulWidget {
  const _ServicesPanel();

  @override
  ConsumerState<_ServicesPanel> createState() => _ServicesPanelState();
}

class _ServicesPanelState extends ConsumerState<_ServicesPanel> {
  final _title = TextEditingController();
  final _subtitle = TextEditingController();
  final _description = TextEditingController();
  bool _showAddForm = false;

  @override
  void dispose() {
    _title.dispose();
    _subtitle.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final servicesAsync = ref.watch(servicesListProvider);
    final createState = ref.watch(serviceCreateProvider);

    ref.listen(serviceCreateProvider, (prev, next) {
      if (next.hasValue && !next.isLoading) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Service created')),
        );
        setState(() {
          _showAddForm = false;
          _title.clear();
          _subtitle.clear();
          _description.clear();
        });
      }
    });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Services', style: Theme.of(context).textTheme.headlineMedium),
            ElevatedButton.icon(
              onPressed: () => setState(() => _showAddForm = !_showAddForm),
              icon: Icon(_showAddForm ? Icons.close : Icons.add),
              label: Text(_showAddForm ? 'Cancel' : 'Add Service'),
            ),
          ],
        ),
        const SizedBox(height: 24),
        if (_showAddForm)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  TextField(controller: _title, decoration: const InputDecoration(labelText: 'Title')),
                  const SizedBox(height: 16),
                  TextField(controller: _subtitle, decoration: const InputDecoration(labelText: 'Subtitle')),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _description,
                    decoration: const InputDecoration(labelText: 'Description'),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 16),
                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton(
                      onPressed: createState.isLoading ? null : _createService,
                      child: createState.isLoading
                          ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Text('Create Service'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (_showAddForm) const SizedBox(height: 24),
        servicesAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Text('Error: $e'),
          data: (services) {
            if (services.isEmpty) {
              return const Card(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(child: Text('No services yet. Add your first service.')),
                ),
              );
            }
            return Column(
              children: services.map((s) {
                final service = s as Map<String, dynamic>;
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    title: Text(service['title'] as String? ?? ''),
                    subtitle: Text(service['subtitle'] as String? ?? service['description'] as String? ?? ''),
                    trailing: Chip(
                      label: Text(
                        service['status'] as String? ?? 'draft',
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Future<void> _createService() async {
    if (_title.text.trim().isEmpty) return;
    await ref.read(serviceCreateProvider.notifier).create({
      'title': _title.text.trim(),
      'subtitle': _subtitle.text.trim().isEmpty ? null : _subtitle.text.trim(),
      'description': _description.text.trim().isEmpty ? null : _description.text.trim(),
      'status': 'draft',
    });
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

  void _loadSeo(Map<String, dynamic> seo) {
    if (_initialized) return;
    _pageTitle.text = seo['page_title'] as String? ?? '';
    _metaDescription.text = seo['meta_description'] as String? ?? '';
    _keywords.text = seo['keywords'] as String? ?? '';
    _canonicalUrl.text = seo['canonical_url'] as String? ?? '';
    _initialized = true;
  }

  @override
  Widget build(BuildContext context) {
    final pageAsync = ref.watch(adminPageProvider);
    final saveState = ref.watch(seoSaveProvider);

    ref.listen(seoSaveProvider, (prev, next) {
      if (next.hasValue && !next.isLoading) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('SEO settings saved')),
        );
      }
    });

    return pageAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Text('Error: $e'),
      data: (page) {
        final seo = page['seo'] as Map<String, dynamic>? ?? {};
        _loadSeo(seo);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('SEO Settings', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    TextField(
                      controller: _pageTitle,
                      decoration: const InputDecoration(labelText: 'Page Title'),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _metaDescription,
                      decoration: const InputDecoration(labelText: 'Meta Description'),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _keywords,
                      decoration: const InputDecoration(labelText: 'Keywords'),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _canonicalUrl,
                      decoration: const InputDecoration(labelText: 'Canonical URL'),
                    ),
                    const SizedBox(height: 24),
                    Align(
                      alignment: Alignment.centerRight,
                      child: ElevatedButton(
                        onPressed: saveState.isLoading ? null : _save,
                        child: saveState.isLoading
                            ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                            : const Text('Save SEO'),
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

  Future<void> _save() async {
    await ref.read(seoSaveProvider.notifier).save({
      'page_title': _pageTitle.text.trim(),
      'meta_description': _metaDescription.text.trim(),
      'keywords': _keywords.text.trim().isEmpty ? null : _keywords.text.trim(),
      'canonical_url': _canonicalUrl.text.trim().isEmpty ? null : _canonicalUrl.text.trim(),
    });
  }
}

class _PreviewButton extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final previewState = ref.watch(previewProvider);

    return OutlinedButton.icon(
      onPressed: previewState.isLoading
          ? null
          : () async {
              try {
                final token = await ref.read(previewProvider.notifier).fetchPreviewToken();
                final url = '${AppConfig.apiBaseUrl.replaceAll(':8000', ':8080')}?preview_token=$token';
                await Clipboard.setData(ClipboardData(text: url));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Preview URL copied: $url')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Preview failed: $e')),
                  );
                }
              }
            },
      icon: const Icon(Icons.visibility, size: 18),
      label: const Text('Preview'),
    );
  }
}

class _PublishButton extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final publishState = ref.watch(publishProvider);

    return ElevatedButton.icon(
      onPressed: publishState.isLoading
          ? null
          : () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Publish All'),
                  content: const Text('Publish all draft content to the live site?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                    ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Publish')),
                  ],
                ),
              );
              if (confirmed != true) return;
              try {
                final count = await ref.read(publishProvider.notifier).publishAll();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Published $count item(s)')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Publish failed: $e')),
                  );
                }
              }
            },
      icon: publishState.isLoading
          ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
          : const Icon(Icons.publish, size: 18),
      label: const Text('Publish'),
    );
  }
}
