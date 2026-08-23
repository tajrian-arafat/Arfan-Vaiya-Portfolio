import 'package:flutter/material.dart';
import 'package:portfolio/core/config/app_config.dart';
import 'package:portfolio/features/public/widgets/section_navigator.dart';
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

  void _navigate(String target) => onNavigate(normalizeSectionTarget(target));

  Future<void> _launch(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, webOnlyWindowName: '_blank');
    }
  }

  void _leaveReview() {
    final reviewUrl = contact['review_url'] as String?;
    if (reviewUrl != null && reviewUrl.isNotEmpty) {
      _launch(reviewUrl);
      return;
    }
    _navigate('testimonials');
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isMobile = width < 900;
    final theme = Theme.of(context);

    return SliverAppBar(
      pinned: true,
      floating: false,
      elevation: 0,
      scrolledUnderElevation: 2,
      backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.97),
      foregroundColor: Colors.white,
      title: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: () => _navigate('hero'),
          child: Row(
            children: [
              Icon(Icons.visibility, color: theme.colorScheme.secondary, size: 26),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  site['site_name'] as String? ?? 'Portfolio',
                  style: theme.textTheme.titleLarge?.copyWith(color: Colors.white, fontSize: 17),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        if (!isMobile) ...[
          ...navigation.map((item) {
            return MouseRegion(
              cursor: SystemMouseCursors.click,
              child: TextButton(
                onPressed: () => _navigate(item['target'] as String? ?? ''),
                child: Text(
                  item['label'] as String? ?? '',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
                ),
              ),
            );
          }),
        ],
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: OutlinedButton.icon(
            onPressed: _leaveReview,
            icon: const Icon(Icons.rate_review_outlined, size: 18),
            label: Text(isMobile ? 'Review' : 'Leave Review'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: const BorderSide(color: Colors.white54),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: ElevatedButton(
            onPressed: () => _navigate('contact_form'),
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.colorScheme.secondary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            ),
            child: const Text('Appointment'),
          ),
        ),
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: TextButton.icon(
            onPressed: () => _launch(AppConfig.resolveAdminUiUrl()),
            icon: const Icon(Icons.admin_panel_settings_outlined, size: 18, color: Colors.white70),
            label: Text(isMobile ? 'Admin' : 'Admin Login', style: const TextStyle(color: Colors.white70)),
          ),
        ),
        if (isMobile)
          IconButton(
            icon: const Icon(Icons.menu, color: Colors.white),
            onPressed: () => _openMobileMenu(context, theme),
          ),
        const SizedBox(width: 4),
      ],
    );
  }

  void _openMobileMenu(BuildContext context, ThemeData theme) {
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
                      _navigate(item['target'] as String? ?? '');
                    },
                  );
                }),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    _leaveReview();
                  },
                  icon: const Icon(Icons.rate_review_outlined),
                  label: const Text('Leave Review'),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _navigate('contact_form');
                  },
                  child: const Text('Appointment'),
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
