import 'package:flutter/material.dart';
import 'package:portfolio/core/config/app_config.dart';
import 'package:url_launcher/url_launcher.dart';

class SiteNavigation extends StatelessWidget {
  const SiteNavigation({
    super.key,
    required this.site,
    required this.navigation,
    required this.contact,
    required this.onNavigate,
  });

  final Map<String, dynamic> site;
  final List<Map<String, dynamic>> navigation;
  final Map<String, dynamic> contact;
  final void Function(String target) onNavigate;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isMobile = width < 900;

    return SliverAppBar(
      pinned: true,
      floating: false,
      elevation: 0,
      scrolledUnderElevation: 1,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor.withValues(alpha: 0.96),
      title: Row(
        children: [
          if (site['logo']?['url'] != null)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(
                  _mediaUrl(site['logo']['url'] as String),
                  width: 36,
                  height: 36,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          Expanded(
            child: Text(
              site['site_name'] as String? ?? 'Portfolio',
              style: Theme.of(context).textTheme.titleLarge,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      actions: [
        if (!isMobile) ...[
          ...navigation.map((item) {
            return TextButton(
              onPressed: () => onNavigate(item['target'] as String? ?? ''),
              child: Text(item['label'] as String? ?? ''),
            );
          }),
          if (contact['phone'] != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: OutlinedButton.icon(
                onPressed: () => _launch('tel:${contact['phone']}'),
                icon: const Icon(Icons.phone, size: 18),
                label: Text(contact['phone'] as String),
              ),
            ),
        ],
        Padding(
          padding: const EdgeInsets.only(right: 8),
          child: TextButton.icon(
            onPressed: () => _launch(AppConfig.resolveAdminUiUrl()),
            icon: const Icon(Icons.admin_panel_settings_outlined, size: 18),
            label: Text(isMobile ? 'Admin' : 'Admin Login'),
          ),
        ),
        if (isMobile)
          IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () => _openMobileMenu(context),
          ),
        const SizedBox(width: 4),
      ],
    );
  }

  String _mediaUrl(String url) => url.startsWith('http') ? url : '${AppConfig.apiBaseUrl}$url';

  Future<void> _launch(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, webOnlyWindowName: url.contains('/admin-ui/') ? '_blank' : null);
    }
  }

  void _openMobileMenu(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Menu', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 16),
                ...navigation.map((item) {
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(item['label'] as String? ?? ''),
                    onTap: () {
                      Navigator.pop(context);
                      onNavigate(item['target'] as String? ?? '');
                    },
                  );
                }),
                if (contact['phone'] != null)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.phone),
                    title: Text(contact['phone'] as String),
                    onTap: () {
                      Navigator.pop(context);
                      _launch('tel:${contact['phone']}');
                    },
                  ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    onNavigate('contact_form');
                  },
                  child: const Text('Book Consultation'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

double sectionHorizontalPadding(BuildContext context) {
  final width = MediaQuery.sizeOf(context).width;
  if (width > 1200) return 64;
  if (width > 900) return 48;
  if (width > 600) return 32;
  return 20;
}
