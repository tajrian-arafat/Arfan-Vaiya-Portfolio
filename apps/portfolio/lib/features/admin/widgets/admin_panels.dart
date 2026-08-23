import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio/core/config/app_config.dart';
import 'package:portfolio/features/admin/providers/admin_providers.dart';

class AdminField {
  const AdminField(this.key, this.label, {this.multiline = false, this.type = AdminFieldType.text});

  final String key;
  final String label;
  final bool multiline;
  final AdminFieldType type;
}

enum AdminFieldType { text, number, boolType, imageId }

/// Generic list/create/edit/delete panel for admin resources.
class AdminResourcePanel extends ConsumerStatefulWidget {
  const AdminResourcePanel({
    super.key,
    required this.title,
    required this.resourcePath,
    required this.fields,
    required this.titleField,
    this.subtitleBuilder,
  });

  final String title;
  final String resourcePath;
  final List<AdminField> fields;
  final String titleField;
  final String Function(Map<String, dynamic> item)? subtitleBuilder;

  @override
  ConsumerState<AdminResourcePanel> createState() => _AdminResourcePanelState();
}

class _AdminResourcePanelState extends ConsumerState<AdminResourcePanel> {
  List<Map<String, dynamic>> _items = [];
  bool _loading = true;
  String? _error;
  int? _editingId;
  final _controllers = <String, TextEditingController>{};
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    for (final field in widget.fields) {
      _controllers[field.key] = TextEditingController();
    }
    _load();
  }

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final client = ref.read(adminApiClientProvider);
      final rows = await client.listResource(widget.resourcePath);
      setState(() {
        _items = rows.cast<Map<String, dynamic>>();
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  void _startCreate() {
    setState(() {
      _editingId = -1;
      for (final c in _controllers.values) {
        c.clear();
      }
    });
  }

  void _startEdit(Map<String, dynamic> item) {
    setState(() {
      _editingId = item['id'] as int?;
      for (final field in widget.fields) {
        final value = item[field.key];
        _controllers[field.key]?.text = value?.toString() ?? '';
      }
    });
  }

  Future<void> _save() async {
    final client = ref.read(adminApiClientProvider);
    final payload = <String, dynamic>{'status': 'published'};
    for (final field in widget.fields) {
      final raw = _controllers[field.key]?.text.trim() ?? '';
      if (raw.isEmpty) continue;
      payload[field.key] = switch (field.type) {
        AdminFieldType.number => int.tryParse(raw) ?? double.tryParse(raw) ?? raw,
        AdminFieldType.boolType => raw.toLowerCase() == 'true',
        _ => raw,
      };
    }
    try {
      if (_editingId == -1) {
        await client.createResource(widget.resourcePath, payload);
      } else if (_editingId != null) {
        await client.updateResource(widget.resourcePath, _editingId!, payload);
      }
      setState(() => _editingId = null);
      await _load();
      ref.invalidate(adminPageProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved')));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  Future<void> _delete(int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete item?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          ElevatedButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirmed != true) return;
    await ref.read(adminApiClientProvider).deleteResource(widget.resourcePath, id);
    await _load();
    ref.invalidate(adminPageProvider);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(widget.title, style: Theme.of(context).textTheme.headlineMedium),
            ElevatedButton.icon(onPressed: _startCreate, icon: const Icon(Icons.add), label: const Text('Add New')),
          ],
        ),
        const SizedBox(height: 20),
        if (_editingId != null) _buildForm(),
        if (_editingId != null) const SizedBox(height: 20),
        if (_loading) const Center(child: CircularProgressIndicator()),
        if (_error != null) Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
        if (!_loading && _error == null)
          ..._items.map((item) {
            return Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                title: Text(item[widget.titleField]?.toString() ?? 'Item ${item['id']}'),
                subtitle: Text(widget.subtitleBuilder?.call(item) ?? item['status']?.toString() ?? ''),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(icon: const Icon(Icons.edit), onPressed: () => _startEdit(item)),
                    IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => _delete(item['id'] as int)),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }

  Widget _buildForm() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              ...widget.fields.map((field) {
                if (field.type == AdminFieldType.imageId) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: MediaIdPickerField(
                      label: field.label,
                      controller: _controllers[field.key]!,
                    ),
                  );
                }
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TextFormField(
                    controller: _controllers[field.key],
                    decoration: InputDecoration(labelText: field.label),
                    maxLines: field.multiline ? 4 : 1,
                    keyboardType: field.type == AdminFieldType.number ? TextInputType.number : TextInputType.text,
                  ),
                );
              }),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(onPressed: () => setState(() => _editingId = null), child: const Text('Cancel')),
                  const SizedBox(width: 8),
                  ElevatedButton(onPressed: _save, child: Text(_editingId == -1 ? 'Create' : 'Update')),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MediaIdPickerField extends ConsumerWidget {
  const MediaIdPickerField({super.key, required this.label, required this.controller});

  final String label;
  final TextEditingController controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      children: [
        Expanded(
          child: TextFormField(
            controller: controller,
            decoration: InputDecoration(labelText: '$label (media ID)'),
            keyboardType: TextInputType.number,
          ),
        ),
        const SizedBox(width: 8),
        OutlinedButton(
          onPressed: () async {
            final result = await FilePicker.platform.pickFiles(type: FileType.image, withData: true);
            if (result == null || result.files.isEmpty) return;
            final file = result.files.first;
            if (file.bytes == null) return;
            try {
              final asset = await ref.read(adminApiClientProvider).uploadMediaBytes(
                    file.bytes!,
                    file.name,
                    altText: label,
                  );
              controller.text = '${asset['id']}';
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Image uploaded')));
              }
            } catch (e) {
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Upload failed: $e')));
              }
            }
          },
          child: const Text('Upload'),
        ),
      ],
    );
  }
}

class MediaLibraryPanel extends ConsumerStatefulWidget {
  const MediaLibraryPanel({super.key});

  @override
  ConsumerState<MediaLibraryPanel> createState() => _MediaLibraryPanelState();
}

class _MediaLibraryPanelState extends ConsumerState<MediaLibraryPanel> {
  List<Map<String, dynamic>> _media = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final rows = await ref.read(adminApiClientProvider).listMedia();
    setState(() {
      _media = rows.cast<Map<String, dynamic>>();
      _loading = false;
    });
  }

  Future<void> _upload() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.image, withData: true);
    if (result == null || result.files.isEmpty) return;
    final file = result.files.first;
    if (file.bytes == null) return;
    await ref.read(adminApiClientProvider).uploadMediaBytes(file.bytes!, file.name, altText: file.name);
    await _load();
    ref.invalidate(adminPageProvider);
  }

  String _url(Map<String, dynamic> item) {
    final url = item['url'];
    if (url is Map && url['url'] != null) return '${AppConfig.apiBaseUrl}${url['url']}';
    if (url is String) return url.startsWith('http') ? url : '${AppConfig.apiBaseUrl}$url';
    return '';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Media Library', style: Theme.of(context).textTheme.headlineMedium),
            ElevatedButton.icon(onPressed: _upload, icon: const Icon(Icons.upload), label: const Text('Upload Image')),
          ],
        ),
        const SizedBox(height: 20),
        if (_loading) const CircularProgressIndicator(),
        if (!_loading)
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: _media.map((item) {
              final imageUrl = _url(item);
              return SizedBox(
                width: 180,
                child: Card(
                  child: Column(
                    children: [
                      if (imageUrl.isNotEmpty)
                        Image.network(imageUrl, height: 120, width: double.infinity, fit: BoxFit.cover)
                      else
                        const SizedBox(height: 120, child: Icon(Icons.image, size: 48)),
                      Padding(
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          children: [
                            Text('ID: ${item['id']}', style: Theme.of(context).textTheme.labelLarge),
                            Text(item['original_name']?.toString() ?? '', maxLines: 1, overflow: TextOverflow.ellipsis),
                            IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () async {
                                await ref.read(adminApiClientProvider).deleteMedia(item['id'] as int);
                                await _load();
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
      ],
    );
  }
}

class SectionsPanel extends ConsumerStatefulWidget {
  const SectionsPanel({super.key});

  @override
  ConsumerState<SectionsPanel> createState() => _SectionsPanelState();
}

class _SectionsPanelState extends ConsumerState<SectionsPanel> {
  List<Map<String, dynamic>> _sections = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final rows = await ref.read(adminApiClientProvider).listSections();
      setState(() {
        _sections = rows.cast<Map<String, dynamic>>();
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Page Sections', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 16),
          Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          const SizedBox(height: 12),
          ElevatedButton(onPressed: _load, child: const Text('Retry')),
        ],
      );
    }
    if (_sections.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Page Sections', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 16),
          const Text('No sections found. Reseed demo content from the backend CLI.'),
          const SizedBox(height: 12),
          ElevatedButton(onPressed: _load, child: const Text('Refresh')),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Page Sections', style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 16),
        ..._sections.map((s) {
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: SwitchListTile(
              title: Text('${s['title']} (${s['key']})'),
              subtitle: Text(s['subtitle']?.toString() ?? ''),
              value: s['visible'] as bool? ?? true,
              onChanged: (v) async {
                await ref.read(adminApiClientProvider).updateSection(s['id'] as int, {'visible': v});
                await _load();
                ref.invalidate(adminPageProvider);
              },
            ),
          );
        }),
      ],
    );
  }
}

class SingletonSettingsPanel extends ConsumerStatefulWidget {
  const SingletonSettingsPanel({
    super.key,
    required this.title,
    required this.settingsPath,
    required this.fields,
    required this.dataSelector,
  });

  final String title;
  final String settingsPath;
  final List<AdminField> fields;
  final Map<String, dynamic> Function(Map<String, dynamic> page) dataSelector;

  @override
  ConsumerState<SingletonSettingsPanel> createState() => _SingletonSettingsPanelState();
}

class _SingletonSettingsPanelState extends ConsumerState<SingletonSettingsPanel> {
  final _controllers = <String, TextEditingController>{};
  bool _loaded = false;

  @override
  void dispose() {
    for (final c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pageAsync = ref.watch(adminPageProvider);
    return pageAsync.when(
      loading: () => const CircularProgressIndicator(),
      error: (e, _) => Text('$e'),
      data: (page) {
        if (!_loaded) {
          for (final field in widget.fields) {
            _controllers[field.key] = TextEditingController();
          }
          final data = widget.dataSelector(page);
          for (final field in widget.fields) {
            _controllers[field.key]?.text = data[field.key]?.toString() ?? '';
          }
          _loaded = true;
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.title, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    ...widget.fields.map(
                      (f) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: TextField(
                          controller: _controllers[f.key],
                          decoration: InputDecoration(labelText: f.label),
                          maxLines: f.multiline ? 3 : 1,
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: ElevatedButton(
                        onPressed: () async {
                          final payload = <String, dynamic>{};
                          for (final f in widget.fields) {
                            final v = _controllers[f.key]?.text.trim();
                            if (v != null && v.isNotEmpty) payload[f.key] = v;
                          }
                          await ref.read(adminApiClientProvider).updateSettings(widget.settingsPath, payload);
                          ref.invalidate(adminPageProvider);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved')));
                          }
                        },
                        child: const Text('Save'),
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

class InquiriesPanel extends ConsumerWidget {
  const InquiriesPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return FutureBuilder<List<dynamic>>(
      future: ref.read(adminApiClientProvider).listInquiries(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const CircularProgressIndicator();
        }
        final items = snapshot.data?.cast<Map<String, dynamic>>() ?? [];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Contact Inquiries', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 16),
            if (items.isEmpty) const Text('No inquiries yet.'),
            ...items.map(
              (i) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  title: Text(i['name']?.toString() ?? 'Unknown'),
                  subtitle: Text('${i['email']}\n${i['message']}'),
                  isThreeLine: true,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class EnhancedProfilePanel extends ConsumerStatefulWidget {
  const EnhancedProfilePanel({super.key});

  @override
  ConsumerState<EnhancedProfilePanel> createState() => _EnhancedProfilePanelState();
}

class _EnhancedProfilePanelState extends ConsumerState<EnhancedProfilePanel> {
  final _displayName = TextEditingController();
  final _title = TextEditingController();
  final _headline = TextEditingController();
  final _tagline = TextEditingController();
  final _shortBio = TextEditingController();
  final _longBio = TextEditingController();
  final _badge1 = TextEditingController();
  final _badge2 = TextEditingController();
  final _reg = TextEditingController();
  final _photoId = TextEditingController();
  final _heroId = TextEditingController();
  bool _loaded = false;

  @override
  void dispose() {
    for (final c in [_displayName, _title, _headline, _tagline, _shortBio, _longBio, _badge1, _badge2, _reg, _photoId, _heroId]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pageAsync = ref.watch(adminPageProvider);
    return pageAsync.when(
      loading: () => const CircularProgressIndicator(),
      error: (e, _) => Text('$e'),
      data: (page) {
        final profile = page['profile'] as Map<String, dynamic>? ?? {};
        if (!_loaded) {
          _displayName.text = profile['display_name'] as String? ?? '';
          _title.text = profile['professional_title'] as String? ?? '';
          _headline.text = profile['headline'] as String? ?? '';
          _tagline.text = profile['tagline'] as String? ?? '';
          _shortBio.text = profile['short_bio'] as String? ?? '';
          _longBio.text = profile['long_bio'] as String? ?? '';
          _badge1.text = profile['hero_badge_text'] as String? ?? '';
          _badge2.text = profile['hero_secondary_badge'] as String? ?? '';
          _reg.text = profile['registration_number'] as String? ?? '';
          _photoId.text = '${profile['profile_photo']?['id'] ?? ''}';
          _heroId.text = '${profile['hero_image']?['id'] ?? ''}';
          _loaded = true;
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Profile & Hero', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    TextField(controller: _displayName, decoration: const InputDecoration(labelText: 'Display Name')),
                    const SizedBox(height: 12),
                    TextField(controller: _title, decoration: const InputDecoration(labelText: 'Professional Title')),
                    const SizedBox(height: 12),
                    TextField(controller: _headline, decoration: const InputDecoration(labelText: 'Headline')),
                    const SizedBox(height: 12),
                    TextField(controller: _tagline, decoration: const InputDecoration(labelText: 'Tagline')),
                    const SizedBox(height: 12),
                    TextField(controller: _shortBio, decoration: const InputDecoration(labelText: 'Short Bio'), maxLines: 3),
                    const SizedBox(height: 12),
                    TextField(controller: _longBio, decoration: const InputDecoration(labelText: 'Long Bio'), maxLines: 5),
                    const SizedBox(height: 12),
                    TextField(controller: _badge1, decoration: const InputDecoration(labelText: 'Hero Badge')),
                    const SizedBox(height: 12),
                    TextField(controller: _badge2, decoration: const InputDecoration(labelText: 'Secondary Badge')),
                    const SizedBox(height: 12),
                    TextField(controller: _reg, decoration: const InputDecoration(labelText: 'Registration Number')),
                    const SizedBox(height: 12),
                    MediaIdPickerField(label: 'Profile Photo', controller: _photoId),
                    const SizedBox(height: 12),
                    MediaIdPickerField(label: 'Hero Image', controller: _heroId),
                    const SizedBox(height: 16),
                    Align(
                      alignment: Alignment.centerRight,
                      child: ElevatedButton(
                        onPressed: () async {
                          await ref.read(profileSaveProvider.notifier).save({
                            'display_name': _displayName.text.trim(),
                            'professional_title': _title.text.trim(),
                            'headline': _headline.text.trim(),
                            'tagline': _tagline.text.trim(),
                            'short_bio': _shortBio.text.trim(),
                            'long_bio': _longBio.text.trim(),
                            'hero_badge_text': _badge1.text.trim(),
                            'hero_secondary_badge': _badge2.text.trim(),
                            'registration_number': _reg.text.trim(),
                            if (_photoId.text.trim().isNotEmpty) 'profile_photo_id': int.tryParse(_photoId.text.trim()),
                            if (_heroId.text.trim().isNotEmpty) 'hero_image_id': int.tryParse(_heroId.text.trim()),
                          });
                        },
                        child: const Text('Save Profile'),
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

Widget buildAdminPanel(AdminSection section) {
  return switch (section) {
    AdminSection.dashboard => const SizedBox.shrink(),
    AdminSection.profile => const EnhancedProfilePanel(),
    AdminSection.media => const MediaLibraryPanel(),
    AdminSection.sections => const SectionsPanel(),
    AdminSection.statistics => AdminResourcePanel(
        title: 'Statistics',
        resourcePath: 'statistics',
        titleField: 'label',
        fields: const [
          AdminField('value', 'Value'),
          AdminField('label', 'Label'),
          AdminField('icon', 'Icon'),
        ],
      ),
    AdminSection.services => AdminResourcePanel(
        title: 'Services',
        resourcePath: 'services',
        titleField: 'title',
        fields: const [
          AdminField('title', 'Title'),
          AdminField('subtitle', 'Subtitle'),
          AdminField('description', 'Description', multiline: true),
          AdminField('image_id', 'Image', type: AdminFieldType.imageId),
        ],
      ),
    AdminSection.qualifications => AdminResourcePanel(
        title: 'Qualifications',
        resourcePath: 'qualifications',
        titleField: 'title',
        fields: const [
          AdminField('title', 'Degree / Title'),
          AdminField('institution', 'Institution'),
          AdminField('year', 'Year'),
        ],
      ),
    AdminSection.experience => AdminResourcePanel(
        title: 'Experience',
        resourcePath: 'experience',
        titleField: 'role',
        fields: const [
          AdminField('role', 'Role'),
          AdminField('organization', 'Organization'),
          AdminField('period', 'Period'),
          AdminField('description', 'Description', multiline: true),
        ],
      ),
    AdminSection.testimonials => AdminResourcePanel(
        title: 'Testimonials',
        resourcePath: 'testimonials',
        titleField: 'author_name',
        fields: const [
          AdminField('quote', 'Quote', multiline: true),
          AdminField('author_name', 'Author Name'),
          AdminField('author_role', 'Author Role'),
          AdminField('rating', 'Rating (1-5)', type: AdminFieldType.number),
          AdminField('photo_id', 'Photo', type: AdminFieldType.imageId),
        ],
      ),
    AdminSection.videos => AdminResourcePanel(
        title: 'Videos',
        resourcePath: 'videos',
        titleField: 'title',
        fields: const [
          AdminField('title', 'Title'),
          AdminField('platform', 'Platform (youtube)'),
          AdminField('embed_url', 'Embed URL'),
        ],
      ),
    AdminSection.gallery => AdminResourcePanel(
        title: 'Gallery',
        resourcePath: 'gallery',
        titleField: 'caption',
        fields: const [
          AdminField('caption', 'Caption'),
          AdminField('image_id', 'Image', type: AdminFieldType.imageId),
        ],
      ),
    AdminSection.organizations => AdminResourcePanel(
        title: 'Organizations',
        resourcePath: 'organizations',
        titleField: 'name',
        fields: const [
          AdminField('name', 'Name'),
          AdminField('role', 'Role'),
          AdminField('url', 'Website URL'),
        ],
      ),
    AdminSection.locations => AdminResourcePanel(
        title: 'Consultation Locations',
        resourcePath: 'locations',
        titleField: 'name',
        subtitleBuilder: (item) =>
            '${item['consultation_days'] ?? 'No days set'} • ${item['address'] ?? ''}',
        fields: const [
          AdminField('name', 'Clinic / Chamber Name'),
          AdminField('address', 'Full Address', multiline: true),
          AdminField('consultation_days', 'Consultation Days (e.g. Monday, Wednesday)'),
          AdminField('phone', 'Phone'),
          AdminField('map_embed_url', 'Google Maps Embed URL'),
          AdminField('map_url', 'Google Maps Link (opens in app/browser)'),
        ],
      ),
    AdminSection.navigation => AdminResourcePanel(
        title: 'Navigation',
        resourcePath: 'navigation',
        titleField: 'label',
        fields: const [
          AdminField('label', 'Label'),
          AdminField('target', 'Section Key (e.g. contact_form)'),
        ],
      ),
    AdminSection.contact => SingletonSettingsPanel(
        title: 'Contact Settings',
        settingsPath: 'contact-settings',
        dataSelector: (p) => p['contact'] as Map<String, dynamic>? ?? {},
        fields: const [
          AdminField('phone', 'Phone'),
          AdminField('email', 'Email'),
          AdminField('whatsapp', 'WhatsApp'),
          AdminField('review_url', 'Patient Review URL (Google Maps / review page)'),
          AdminField('form_success_message', 'Form Success Message'),
        ],
      ),
    AdminSection.theme => SingletonSettingsPanel(
        title: 'Theme Colors',
        settingsPath: 'theme',
        dataSelector: (p) => p['theme'] as Map<String, dynamic>? ?? {},
        fields: const [
          AdminField('primary_color', 'Primary Color (#hex)'),
          AdminField('accent_color', 'Accent Color (#hex)'),
          AdminField('background_color', 'Background Color (#hex)'),
        ],
      ),
    AdminSection.cta => SingletonSettingsPanel(
        title: 'CTA Banner',
        settingsPath: 'cta-settings',
        dataSelector: (p) => p['cta'] as Map<String, dynamic>? ?? {},
        fields: const [
          AdminField('headline', 'Headline'),
          AdminField('description', 'Description', multiline: true),
          AdminField('primary_label', 'Button Label'),
          AdminField('primary_action', 'Button Target (contact_form)'),
        ],
      ),
    AdminSection.footer => SingletonSettingsPanel(
        title: 'Footer',
        settingsPath: 'footer-settings',
        dataSelector: (p) => p['footer'] as Map<String, dynamic>? ?? {},
        fields: const [
          AdminField('about_text', 'About Text', multiline: true),
          AdminField('copyright_text', 'Copyright'),
        ],
      ),
    AdminSection.seo => const SizedBox.shrink(),
    AdminSection.inquiries => const InquiriesPanel(),
    AdminSection.social => AdminResourcePanel(
        title: 'Social Links',
        resourcePath: 'social-links',
        titleField: 'label',
        fields: const [
          AdminField('platform', 'Platform'),
          AdminField('label', 'Label'),
          AdminField('url', 'URL'),
        ],
      ),
  };
}
