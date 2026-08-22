import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:portfolio/features/public/providers/page_provider.dart';
import 'package:url_launcher/url_launcher.dart';

class SectionShell extends StatelessWidget {
  const SectionShell({
    super.key,
    required this.id,
    required this.title,
    this.subtitle,
    required this.child,
    this.backgroundColor,
  });

  final String id;
  final String title;
  final String? subtitle;
  final Widget child;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      key: Key('section-$id'),
      width: double.infinity,
      color: backgroundColor,
      padding: EdgeInsets.symmetric(
        horizontal: sectionHorizontalPadding(context),
        vertical: 72,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (title.isNotEmpty) ...[
                Text(title, style: theme.textTheme.headlineMedium),
                if (subtitle != null && subtitle!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    subtitle!,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                ],
                const SizedBox(height: 40),
              ],
              child,
            ],
          ),
        ),
      ),
    );
  }

}

double sectionHorizontalPadding(BuildContext context) {
  final width = MediaQuery.sizeOf(context).width;
  if (width > 900) return 48;
  if (width > 600) return 32;
  return 20;
}

class HeroSection extends StatelessWidget {
  const HeroSection({super.key, required this.page});

  final Map<String, dynamic> page;

  @override
  Widget build(BuildContext context) {
    final profile = page['profile'] as Map<String, dynamic>? ?? {};
    final theme = Theme.of(context);
    final isWide = MediaQuery.sizeOf(context).width > 900;
    final heroImage = profile['hero_image'] as Map<String, dynamic>?;
    final photo = profile['profile_photo'] as Map<String, dynamic>?;
    final imageUrl = heroImage?['url'] as String? ?? photo?['url'] as String?;

    return Container(
      key: const Key('section-hero'),
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            theme.colorScheme.primary.withValues(alpha: 0.04),
            theme.scaffoldBackgroundColor,
          ],
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        sectionHorizontalPadding(context),
        isWide ? 120 : 80,
        sectionHorizontalPadding(context),
        72,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Flex(
            direction: isWide ? Axis.horizontal : Axis.vertical,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                flex: isWide ? 6 : 0,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (profile['hero_badge_text'] != null)
                      _Badge(text: profile['hero_badge_text'] as String),
                    if (profile['hero_secondary_badge'] != null) ...[
                      const SizedBox(height: 8),
                      _Badge(
                        text: profile['hero_secondary_badge'] as String,
                        outlined: true,
                      ),
                    ],
                    const SizedBox(height: 24),
                    Text(
                      profile['headline'] as String? ?? profile['display_name'] as String? ?? '',
                      style: theme.textTheme.displaySmall?.copyWith(height: 1.2),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      profile['professional_title'] as String? ?? '',
                      style: theme.textTheme.titleLarge?.copyWith(
                        color: theme.colorScheme.secondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    if (profile['tagline'] != null) ...[
                      const SizedBox(height: 16),
                      Text(
                        profile['tagline'] as String,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.75),
                        ),
                      ),
                    ],
                    const SizedBox(height: 32),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        ElevatedButton(
                          onPressed: () => _scrollToSection(context, 'contact_form'),
                          child: const Text('Get in Touch'),
                        ),
                        if (profile['cv'] != null)
                          OutlinedButton(
                            onPressed: () => _launchUrl((profile['cv'] as Map)['url'] as String?),
                            child: const Text('Download CV'),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              if (isWide) const SizedBox(width: 48),
              if (imageUrl != null)
                Expanded(
                  flex: isWide ? 5 : 0,
                  child: Padding(
                    padding: EdgeInsets.only(top: isWide ? 0 : 40),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: AspectRatio(
                        aspectRatio: 4 / 5,
                        child: Image.network(
                          imageUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => _placeholderImage(theme),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _placeholderImage(ThemeData theme) {
    return Container(
      color: theme.colorScheme.primary.withValues(alpha: 0.08),
      child: Icon(Icons.person, size: 80, color: theme.colorScheme.primary.withValues(alpha: 0.3)),
    );
  }

  void _scrollToSection(BuildContext context, String id) {
    Scrollable.ensureVisible(
      context,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
    final key = GlobalObjectKey('section-$id');
    final target = key.currentContext;
    if (target != null) {
      Scrollable.ensureVisible(target, duration: const Duration(milliseconds: 500));
    }
  }

  Future<void> _launchUrl(String? url) async {
    if (url == null) return;
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }
}

class AboutSection extends StatelessWidget {
  const AboutSection({super.key, required this.page, required this.section});

  final Map<String, dynamic> page;
  final Map<String, dynamic> section;

  @override
  Widget build(BuildContext context) {
    final profile = page['profile'] as Map<String, dynamic>? ?? {};
    final specs = (profile['specializations'] as List<dynamic>? ?? []).cast<String>();
    final isWide = MediaQuery.sizeOf(context).width > 800;
    final photo = profile['profile_photo'] as Map<String, dynamic>?;

    return SectionShell(
      id: 'about',
      title: section['title'] as String? ?? 'About',
      subtitle: section['subtitle'] as String?,
      child: Flex(
        direction: isWide ? Axis.horizontal : Axis.vertical,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (photo?['url'] != null)
            Flexible(
              flex: 2,
              child: Padding(
                padding: EdgeInsets.only(right: isWide ? 48 : 0, bottom: isWide ? 0 : 32),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    photo!['url'] as String,
                    fit: BoxFit.cover,
                    height: isWide ? 360 : 240,
                    width: double.infinity,
                  ),
                ),
              ),
            ),
          Flexible(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile['display_name'] as String? ?? '',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                if (profile['registration_number'] != null)
                  Text(
                    'Reg. ${profile['registration_number']}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.secondary,
                        ),
                  ),
                const SizedBox(height: 20),
                if (profile['short_bio'] != null)
                  Text(profile['short_bio'] as String, style: Theme.of(context).textTheme.bodyLarge),
                if (profile['long_bio'] != null) ...[
                  const SizedBox(height: 16),
                  Text(profile['long_bio'] as String, style: Theme.of(context).textTheme.bodyMedium),
                ],
                if (specs.isNotEmpty) ...[
                  const SizedBox(height: 28),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: specs.map((s) => Chip(label: Text(s))).toList(),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class StatisticsSection extends StatelessWidget {
  const StatisticsSection({super.key, required this.page, required this.section});

  final Map<String, dynamic> page;
  final Map<String, dynamic> section;

  @override
  Widget build(BuildContext context) {
    final stats = (page['statistics'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    final theme = Theme.of(context);
    final columns = MediaQuery.sizeOf(context).width > 900
        ? 4
        : MediaQuery.sizeOf(context).width > 600
            ? 2
            : 1;

    return SectionShell(
      id: 'statistics',
      title: section['title'] as String? ?? 'Highlights',
      subtitle: section['subtitle'] as String?,
      backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.03),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          crossAxisSpacing: 24,
          mainAxisSpacing: 24,
          childAspectRatio: columns == 1 ? 3 : 1.6,
        ),
        itemCount: stats.length,
        itemBuilder: (context, index) {
          final stat = stats[index];
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    stat['value'] as String? ?? '',
                    style: theme.textTheme.headlineMedium?.copyWith(color: theme.colorScheme.secondary),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    stat['label'] as String? ?? '',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class ServicesSection extends StatelessWidget {
  const ServicesSection({super.key, required this.page, required this.section});

  final Map<String, dynamic> page;
  final Map<String, dynamic> section;

  @override
  Widget build(BuildContext context) {
    final services = (page['services'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    final columns = MediaQuery.sizeOf(context).width > 900
        ? 3
        : MediaQuery.sizeOf(context).width > 600
            ? 2
            : 1;

    return SectionShell(
      id: 'services',
      title: section['title'] as String? ?? 'Services',
      subtitle: section['subtitle'] as String?,
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          crossAxisSpacing: 24,
          mainAxisSpacing: 24,
          childAspectRatio: columns == 1 ? 1.4 : 0.85,
        ),
        itemCount: services.length,
        itemBuilder: (context, index) => _ServiceCard(service: services[index]),
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({required this.service});

  final Map<String, dynamic> service;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final image = service['image'] as Map<String, dynamic>?;
    final featured = service['featured'] as bool? ?? false;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (image?['url'] != null)
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Image.network(image!['url'] as String, fit: BoxFit.cover),
            )
          else
            Container(
              height: 8,
              color: featured ? theme.colorScheme.secondary : theme.colorScheme.primary,
            ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (featured)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      'Featured',
                      style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.secondary),
                    ),
                  ),
                Text(service['title'] as String? ?? '', style: theme.textTheme.titleLarge),
                if (service['subtitle'] != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    service['subtitle'] as String,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ],
                if (service['description'] != null) ...[
                  const SizedBox(height: 12),
                  Text(service['description'] as String, style: theme.textTheme.bodyMedium),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class QualificationsSection extends StatelessWidget {
  const QualificationsSection({super.key, required this.page, required this.section});

  final Map<String, dynamic> page;
  final Map<String, dynamic> section;

  @override
  Widget build(BuildContext context) {
    final items = (page['qualifications'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    final theme = Theme.of(context);

    return SectionShell(
      id: 'qualifications',
      title: section['title'] as String? ?? 'Qualifications',
      subtitle: section['subtitle'] as String?,
      backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.03),
      child: Column(
        children: items.map((q) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: theme.colorScheme.secondary.withValues(alpha: 0.15),
                  child: Icon(Icons.school, color: theme.colorScheme.secondary),
                ),
                title: Text(q['title'] as String? ?? '', style: theme.textTheme.titleMedium),
                subtitle: Text('${q['institution'] ?? ''} · ${q['year'] ?? ''}'),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class ExperienceSection extends StatelessWidget {
  const ExperienceSection({super.key, required this.page, required this.section});

  final Map<String, dynamic> page;
  final Map<String, dynamic> section;

  @override
  Widget build(BuildContext context) {
    final items = (page['experience'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    final theme = Theme.of(context);

    return SectionShell(
      id: 'experience',
      title: section['title'] as String? ?? 'Experience',
      subtitle: section['subtitle'] as String?,
      child: Column(
        children: items.map((e) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: e['current'] == true ? theme.colorScheme.secondary : theme.colorScheme.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    Container(width: 2, height: 60, color: theme.dividerColor),
                  ],
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(e['role'] as String? ?? '', style: theme.textTheme.titleLarge),
                          ),
                          if (e['current'] == true)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.secondary.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text('Current', style: theme.textTheme.labelSmall),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${e['organization'] ?? ''} · ${e['period'] ?? ''}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                        ),
                      ),
                      if (e['description'] != null) ...[
                        const SizedBox(height: 8),
                        Text(e['description'] as String, style: theme.textTheme.bodyMedium),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class TestimonialsSection extends StatelessWidget {
  const TestimonialsSection({super.key, required this.page, required this.section});

  final Map<String, dynamic> page;
  final Map<String, dynamic> section;

  @override
  Widget build(BuildContext context) {
    final items = (page['testimonials'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    final columns = MediaQuery.sizeOf(context).width > 800 ? 2 : 1;

    return SectionShell(
      id: 'testimonials',
      title: section['title'] as String? ?? 'Testimonials',
      subtitle: section['subtitle'] as String?,
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          crossAxisSpacing: 24,
          mainAxisSpacing: 24,
          childAspectRatio: columns == 1 ? 1.8 : 1.2,
        ),
        itemCount: items.length,
        itemBuilder: (context, index) => _TestimonialCard(testimonial: items[index]),
      ),
    );
  }
}

class _TestimonialCard extends StatelessWidget {
  const _TestimonialCard({required this.testimonial});

  final Map<String, dynamic> testimonial;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rating = testimonial['rating'] as int? ?? 5;
    final photo = testimonial['photo'] as Map<String, dynamic>?;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: List.generate(
                5,
                (i) => Icon(
                  i < rating ? Icons.star : Icons.star_border,
                  size: 18,
                  color: theme.colorScheme.secondary,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Text(
                '"${testimonial['quote'] ?? ''}"',
                style: theme.textTheme.bodyLarge?.copyWith(fontStyle: FontStyle.italic),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                if (photo?['url'] != null)
                  CircleAvatar(
                    backgroundImage: NetworkImage(photo!['url'] as String),
                    radius: 20,
                  )
                else
                  CircleAvatar(
                    backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.1),
                    child: Text((testimonial['author_name'] as String? ?? '?')[0]),
                  ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(testimonial['author_name'] as String? ?? '', style: theme.textTheme.titleSmall),
                    Text(
                      testimonial['author_role'] as String? ?? '',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class VideosSection extends StatelessWidget {
  const VideosSection({super.key, required this.page, required this.section});

  final Map<String, dynamic> page;
  final Map<String, dynamic> section;

  @override
  Widget build(BuildContext context) {
    final videos = (page['videos'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    final columns = MediaQuery.sizeOf(context).width > 900 ? 2 : 1;

    return SectionShell(
      id: 'media_videos',
      title: section['title'] as String? ?? 'Media',
      subtitle: section['subtitle'] as String?,
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          crossAxisSpacing: 24,
          mainAxisSpacing: 24,
          childAspectRatio: 16 / 10,
        ),
        itemCount: videos.length,
        itemBuilder: (context, index) {
          final video = videos[index];
          return Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => _openVideo(video['embed_url'] as String?),
                    child: Container(
                      width: double.infinity,
                      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.08),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.play_circle_outline, size: 64, color: Theme.of(context).colorScheme.primary),
                          const SizedBox(height: 8),
                          Text(video['title'] as String? ?? '', style: Theme.of(context).textTheme.titleSmall),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _openVideo(String? url) async {
    if (url == null) return;
    final uri = Uri.parse(url.replaceAll('/embed/', '/watch?v='));
    if (await canLaunchUrl(uri)) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

class LocationsSection extends StatelessWidget {
  const LocationsSection({super.key, required this.page, required this.section});

  final Map<String, dynamic> page;
  final Map<String, dynamic> section;

  @override
  Widget build(BuildContext context) {
    final locations = (page['locations'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    final isWide = MediaQuery.sizeOf(context).width > 800;

    return SectionShell(
      id: 'locations',
      title: section['title'] as String? ?? 'Locations',
      subtitle: section['subtitle'] as String?,
      child: Column(
        children: locations.map((loc) {
          final hours = (loc['hours'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
          return Padding(
            padding: const EdgeInsets.only(bottom: 32),
            child: Flex(
              direction: isWide ? Axis.horizontal : Axis.vertical,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 3,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(loc['name'] as String? ?? '', style: Theme.of(context).textTheme.titleLarge),
                              if (loc['is_primary'] == true) ...[
                                const SizedBox(width: 8),
                                _Badge(text: 'Primary', outlined: true),
                              ],
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.location_on, size: 20, color: Theme.of(context).colorScheme.primary),
                              const SizedBox(width: 8),
                              Expanded(child: Text(loc['address'] as String? ?? '')),
                            ],
                          ),
                          if (loc['phone'] != null) ...[
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(Icons.phone, size: 20, color: Theme.of(context).colorScheme.primary),
                                const SizedBox(width: 8),
                                Text(loc['phone'] as String),
                              ],
                            ),
                          ],
                          if (hours.isNotEmpty) ...[
                            const SizedBox(height: 16),
                            Text('Hours', style: Theme.of(context).textTheme.titleSmall),
                            const SizedBox(height: 8),
                            ...hours.map(
                              (h) => Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(h['days'] as String? ?? ''),
                                    Text(h['hours'] as String? ?? ''),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                if (isWide) const SizedBox(width: 24),
                if (loc['map_embed_url'] != null)
                  Expanded(
                    flex: 4,
                    child: Padding(
                      padding: EdgeInsets.only(top: isWide ? 0 : 16),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: AspectRatio(
                          aspectRatio: 16 / 10,
                          child: Container(
                            color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.05),
                            child: Center(
                              child: OutlinedButton.icon(
                                onPressed: () => _openMap(loc['map_embed_url'] as String),
                                icon: const Icon(Icons.map),
                                label: const Text('View on Map'),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Future<void> _openMap(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

class ContactStripSection extends StatelessWidget {
  const ContactStripSection({super.key, required this.page, required this.section});

  final Map<String, dynamic> page;
  final Map<String, dynamic> section;

  @override
  Widget build(BuildContext context) {
    final contact = page['contact'] as Map<String, dynamic>? ?? {};
    final theme = Theme.of(context);

    return Container(
      key: const Key('section-contact_strip'),
      width: double.infinity,
      color: theme.colorScheme.primary,
      padding: EdgeInsets.symmetric(
        horizontal: sectionHorizontalPadding(context),
        vertical: 32,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Wrap(
            alignment: WrapAlignment.spaceAround,
            spacing: 24,
            runSpacing: 16,
            children: [
              if (contact['phone'] != null)
                _ContactChip(
                  icon: Icons.phone,
                  label: contact['phone'] as String,
                  onTap: () => _launch('tel:${contact['phone']}'),
                  light: true,
                ),
              if (contact['email'] != null)
                _ContactChip(
                  icon: Icons.email,
                  label: contact['email'] as String,
                  onTap: () => _launch('mailto:${contact['email']}'),
                  light: true,
                ),
              if (contact['whatsapp'] != null)
                _ContactChip(
                  icon: Icons.chat,
                  label: 'WhatsApp',
                  onTap: () => _launch('https://wa.me/${(contact['whatsapp'] as String).replaceAll(RegExp(r'[^0-9]'), '')}'),
                  light: true,
                ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _launch(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }
}

class CtaBannerSection extends StatelessWidget {
  const CtaBannerSection({super.key, required this.page, required this.section});

  final Map<String, dynamic> page;
  final Map<String, dynamic> section;

  @override
  Widget build(BuildContext context) {
    final cta = page['cta'] as Map<String, dynamic>? ?? {};
    final badges = (cta['trust_badges'] as List<dynamic>? ?? []).cast<String>();
    final theme = Theme.of(context);

    return Container(
      key: const Key('section-cta_banner'),
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: sectionHorizontalPadding(context),
        vertical: 72,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [theme.colorScheme.primary, theme.colorScheme.primary.withValues(alpha: 0.85)],
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Column(
            children: [
              Text(
                cta['headline'] as String? ?? section['title'] as String? ?? '',
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineMedium?.copyWith(color: Colors.white),
              ),
              if (cta['description'] != null) ...[
                const SizedBox(height: 16),
                Text(
                  cta['description'] as String,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(color: Colors.white.withValues(alpha: 0.9)),
                ),
              ],
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.secondary,
                  foregroundColor: Colors.white,
                ),
                child: Text(cta['primary_label'] as String? ?? 'Get in Touch'),
              ),
              if (badges.isNotEmpty) ...[
                const SizedBox(height: 32),
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: badges
                      .map(
                        (b) => Text(
                          '✓ $b',
                          style: theme.textTheme.bodySmall?.copyWith(color: Colors.white.withValues(alpha: 0.85)),
                        ),
                      )
                      .toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class ContactFormSection extends ConsumerStatefulWidget {
  const ContactFormSection({super.key, required this.page, required this.section});

  final Map<String, dynamic> page;
  final Map<String, dynamic> section;

  @override
  ConsumerState<ContactFormSection> createState() => _ContactFormSectionState();
}

class _ContactFormSectionState extends ConsumerState<ContactFormSection> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _messageController = TextEditingController();
  bool _submitting = false;
  String? _successMessage;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final contact = widget.page['contact'] as Map<String, dynamic>? ?? {};
    final formEnabled = contact['form_enabled'] as bool? ?? true;
    final isWide = MediaQuery.sizeOf(context).width > 800;

    return SectionShell(
      id: 'contact_form',
      title: widget.section['title'] as String? ?? 'Contact',
      subtitle: widget.section['subtitle'] as String?,
      child: isWide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildInfo(contact)),
                const SizedBox(width: 48),
                Expanded(child: formEnabled ? _buildForm(contact) : const SizedBox.shrink()),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfo(contact),
                const SizedBox(height: 32),
                if (formEnabled) _buildForm(contact),
              ],
            ),
    );
  }

  Widget _buildInfo(Map<String, dynamic> contact) {
    final socials = (widget.page['social_links'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Let\'s connect', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 16),
        if (contact['email'] != null) _infoRow(Icons.email, contact['email'] as String),
        if (contact['phone'] != null) _infoRow(Icons.phone, contact['phone'] as String),
        if (socials.isNotEmpty) ...[
          const SizedBox(height: 24),
          Wrap(
            spacing: 12,
            children: socials.map((s) {
              return ActionChip(
                label: Text(s['label'] as String? ?? s['platform'] as String? ?? ''),
                onPressed: () => _launchUrl(s['url'] as String?),
              );
            }).toList(),
          ),
        ],
      ],
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 12),
          Text(text, style: Theme.of(context).textTheme.bodyLarge),
        ],
      ),
    );
  }

  Widget _buildForm(Map<String, dynamic> contact) {
    if (_successMessage != null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            children: [
              Icon(Icons.check_circle, size: 48, color: Theme.of(context).colorScheme.secondary),
              const SizedBox(height: 16),
              Text(_successMessage!, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge),
            ],
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: (v) => v == null || v.length < 2 ? 'Enter your name' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email'),
                keyboardType: TextInputType.emailAddress,
                validator: (v) => v == null || !v.contains('@') ? 'Enter a valid email' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(labelText: 'Phone (optional)'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _messageController,
                decoration: const InputDecoration(labelText: 'Message'),
                maxLines: 5,
                validator: (v) => v == null || v.length < 10 ? 'Message must be at least 10 characters' : null,
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 12),
                Text(_errorMessage!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submitting ? null : _submit,
                  child: _submitting
                      ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Send Message'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _submitting = true;
      _errorMessage = null;
    });
    try {
      final client = ref.read(apiClientProvider);
      await client.submitContact({
        'name': _nameController.text.trim(),
        'email': _emailController.text.trim(),
        'phone': _phoneController.text.trim().isEmpty ? null : _phoneController.text.trim(),
        'message': _messageController.text.trim(),
      });
      final contact = widget.page['contact'] as Map<String, dynamic>? ?? {};
      setState(() {
        _successMessage = contact['form_success_message'] as String? ?? 'Thank you for your message.';
        _submitting = false;
      });
    } catch (_) {
      setState(() {
        _errorMessage = 'Failed to send message. Please try again.';
        _submitting = false;
      });
    }
  }

  Future<void> _launchUrl(String? url) async {
    if (url == null) return;
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) await launchUrl(uri);
  }
}

class DemoBanner extends StatelessWidget {
  const DemoBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFFFF3CD),
      child: SafeArea(
        bottom: false,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.info_outline, size: 18, color: Colors.brown.shade800),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'DEMO / PLACEHOLDER CONTENT — Replace all content via the admin panel.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.brown.shade800, fontSize: 13, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SiteFooter extends StatelessWidget {
  const SiteFooter({super.key, required this.page});

  final Map<String, dynamic> page;

  @override
  Widget build(BuildContext context) {
    final footer = page['footer'] as Map<String, dynamic>? ?? {};
    final site = page['site'] as Map<String, dynamic>? ?? {};
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      color: theme.colorScheme.primary.withValues(alpha: 0.05),
      padding: EdgeInsets.symmetric(
        horizontal: sectionHorizontalPadding(context),
        vertical: 48,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            children: [
              Text(
                site['site_name'] as String? ?? 'Portfolio',
                style: theme.textTheme.titleLarge,
              ),
              if (footer['about_text'] != null) ...[
                const SizedBox(height: 12),
                Text(
                  footer['about_text'] as String,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
              ],
              const SizedBox(height: 24),
              Divider(color: theme.dividerColor),
              const SizedBox(height: 16),
              Text(
                footer['copyright_text'] as String? ?? '© ${DateTime.now().year} All rights reserved.',
                style: theme.textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.text, this.outlined = false});

  final String text;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: outlined ? Colors.transparent : theme.colorScheme.secondary.withValues(alpha: 0.15),
        border: outlined ? Border.all(color: theme.colorScheme.secondary) : null,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: theme.textTheme.labelLarge?.copyWith(
          color: outlined ? theme.colorScheme.secondary : theme.colorScheme.primary,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _ContactChip extends StatelessWidget {
  const _ContactChip({
    required this.icon,
    required this.label,
    required this.onTap,
    this.light = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool light;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: light ? Colors.white : Theme.of(context).colorScheme.primary, size: 20),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                color: light ? Colors.white : Theme.of(context).colorScheme.onSurface,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget buildSectionWidget({
  required String key,
  required Map<String, dynamic> page,
  required Map<String, dynamic> section,
}) {
  return switch (key) {
    'hero' => HeroSection(page: page),
    'about' => AboutSection(page: page, section: section),
    'statistics' => StatisticsSection(page: page, section: section),
    'services' => ServicesSection(page: page, section: section),
    'qualifications' => QualificationsSection(page: page, section: section),
    'experience' => ExperienceSection(page: page, section: section),
    'testimonials' => TestimonialsSection(page: page, section: section),
    'media_videos' => VideosSection(page: page, section: section),
    'videos' => VideosSection(page: page, section: section),
    'locations' => LocationsSection(page: page, section: section),
    'contact_strip' => ContactStripSection(page: page, section: section),
    'cta_banner' => CtaBannerSection(page: page, section: section),
    'contact_form' => ContactFormSection(page: page, section: section),
    _ => SectionShell(
        id: key,
        title: section['title'] as String? ?? key,
        subtitle: section['subtitle'] as String?,
        child: const SizedBox.shrink(),
      ),
  };
}
