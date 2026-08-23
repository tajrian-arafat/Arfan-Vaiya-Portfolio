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
        const SizedBox(height: 8),
        Text(
          'Toggle visibility, edit headings, then open Manage Content to edit that section\'s data.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 16),
        ..._sections.map((s) => _SectionEditorCard(section: s, onChanged: _load)),
      ],
    );
  }
}

class _SectionEditorCard extends ConsumerStatefulWidget {
  const _SectionEditorCard({required this.section, required this.onChanged});

  final Map<String, dynamic> section;
  final Future<void> Function() onChanged;

  @override
  ConsumerState<_SectionEditorCard> createState() => _SectionEditorCardState();
}

class _SectionEditorCardState extends ConsumerState<_SectionEditorCard> {
  late final TextEditingController _title;
  late final TextEditingController _subtitle;
  bool _expanded = false;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: widget.section['title']?.toString() ?? '');
    _subtitle = TextEditingController(text: widget.section['subtitle']?.toString() ?? '');
  }

  @override
  void dispose() {
    _title.dispose();
    _subtitle.dispose();
    super.dispose();
  }

  Future<void> _saveMeta() async {
    await ref.read(adminApiClientProvider).updateSection(widget.section['id'] as int, {
      'title': _title.text.trim(),
      'subtitle': _subtitle.text.trim().isEmpty ? null : _subtitle.text.trim(),
    });
    await widget.onChanged();
    ref.invalidate(adminPageProvider);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Section headings saved')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final key = widget.section['key'] as String? ?? '';
    final manage = adminSectionForPageKey(key);

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Column(
        children: [
          SwitchListTile(
            title: Text('${widget.section['title']} ($key)'),
            subtitle: Text(widget.section['subtitle']?.toString() ?? 'No subtitle'),
            value: widget.section['visible'] as bool? ?? true,
            onChanged: (v) async {
              await ref.read(adminApiClientProvider).updateSection(widget.section['id'] as int, {'visible': v});
              await widget.onChanged();
              ref.invalidate(adminPageProvider);
            },
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Row(
              children: [
                TextButton.icon(
                  onPressed: () => setState(() => _expanded = !_expanded),
                  icon: Icon(_expanded ? Icons.expand_less : Icons.edit_outlined, size: 18),
                  label: Text(_expanded ? 'Hide editor' : 'Edit headings'),
                ),
                if (manage != null) ...[
                  const SizedBox(width: 8),
                  FilledButton.tonalIcon(
                    onPressed: () => ref.read(adminSectionProvider.notifier).state = manage,
                    icon: const Icon(Icons.open_in_new, size: 18),
                    label: Text('Manage ${adminSectionLabel(manage)}'),
                  ),
                ],
              ],
            ),
          ),
          if (_expanded)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                children: [
                  TextField(controller: _title, decoration: const InputDecoration(labelText: 'Section Title')),
                  const SizedBox(height: 10),
                  TextField(controller: _subtitle, decoration: const InputDecoration(labelText: 'Section Subtitle')),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerRight,
                    child: ElevatedButton(onPressed: _saveMeta, child: const Text('Save Headings')),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class ThemePalettePanel extends ConsumerStatefulWidget {
  const ThemePalettePanel({super.key});

  @override
  ConsumerState<ThemePalettePanel> createState() => _ThemePalettePanelState();
}

class _ThemePaletteOption {
  const _ThemePaletteOption(this.name, this.primary, this.accent, this.background);

  final String name;
  final String primary;
  final String accent;
  final String background;
}

class _ThemePalettePanelState extends ConsumerState<ThemePalettePanel> {
  static const _palettes = [
    _ThemePaletteOption('Medical Blue', '#0D3B66', '#00B4D8', '#F0F8FF'),
    _ThemePaletteOption('Navy & Gold', '#0B2F69', '#C9A227', '#FAF8F5'),
    _ThemePaletteOption('Teal Clinic', '#0F4C5C', '#1DB9AA', '#F4FBFA'),
    _ThemePaletteOption('Deep Indigo', '#1B1B4B', '#7B68EE', '#F5F5FF'),
    _ThemePaletteOption('Forest Care', '#1B4332', '#52B788', '#F6FBF8'),
    _ThemePaletteOption('Warm Professional', '#5C3D2E', '#E09F3E', '#FFF8F0'),
    _ThemePaletteOption('Ocean Breeze', '#1565C0', '#26C6DA', '#E3F2FD'),
    _ThemePaletteOption('Royal Plum', '#4A1942', '#C77DFF', '#F8F0FC'),
    _ThemePaletteOption('Slate & Coral', '#2C3E50', '#E07A5F', '#F7F4F1'),
    _ThemePaletteOption('Ivory Emerald', '#1F4E3D', '#3DDC97', '#F3FFF8'),
    _ThemePaletteOption('Midnight Cyan', '#0A1628', '#22D3EE', '#F0FDFF'),
    _ThemePaletteOption('Sandstone', '#6D4C41', '#FFB74D', '#FFF8F1'),
    _ThemePaletteOption('Charcoal Amber', '#212121', '#F4A261', '#FAFAF7'),
    _ThemePaletteOption('Arctic Mint', '#134E4A', '#5EEAD4', '#F0FDFA'),
    _ThemePaletteOption('Rose Clinic', '#6D2E4B', '#F472B6', '#FFF1F5'),
    _ThemePaletteOption('Sky Professional', '#1E3A5F', '#60A5FA', '#F8FAFC'),
  ];

  String? _selected;
  bool _loaded = false;

  Future<void> _apply(_ThemePaletteOption palette) async {
    setState(() => _selected = palette.name);
    await ref.read(adminApiClientProvider).updateSettings('theme', {
      'primary_color': palette.primary,
      'accent_color': palette.accent,
      'background_color': palette.background,
    });
    ref.invalidate(adminPageProvider);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Applied "${palette.name}" theme')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final pageAsync = ref.watch(adminPageProvider);
    return pageAsync.when(
      loading: () => const CircularProgressIndicator(),
      error: (e, _) => Text('$e'),
      data: (page) {
        final theme = page['theme'] as Map<String, dynamic>? ?? {};
        if (!_loaded) {
          final currentPrimary = theme['primary_color'] as String? ?? '';
          for (final p in _palettes) {
            if (p.primary.toUpperCase() == currentPrimary.toUpperCase()) {
              _selected = p.name;
              break;
            }
          }
          _loaded = true;
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Theme Palette', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 8),
            Text('Pick a color palette — changes apply to the public site after you publish.', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 20),
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: _palettes.map((palette) {
                final selected = _selected == palette.name;
                return MouseRegion(
                  cursor: SystemMouseCursors.click,
                  child: InkWell(
                    onTap: () => _apply(palette),
                    borderRadius: BorderRadius.circular(14),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 200,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: selected ? Theme.of(context).colorScheme.primary : Colors.black12,
                          width: selected ? 2.5 : 1,
                        ),
                        color: Colors.white,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              _Swatch(color: palette.primary),
                              const SizedBox(width: 6),
                              _Swatch(color: palette.accent),
                              const SizedBox(width: 6),
                              _Swatch(color: palette.background),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(palette.name, style: Theme.of(context).textTheme.titleSmall),
                          if (selected)
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text('Active', style: TextStyle(color: Theme.of(context).colorScheme.secondary, fontSize: 12)),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        );
      },
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.color});

  final String color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: Color(int.parse(color.replaceAll('#', 'FF'), radix: 16)),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Colors.black12),
      ),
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
    AdminSection.theme => const ThemePalettePanel(),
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
