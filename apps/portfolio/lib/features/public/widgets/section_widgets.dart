import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:portfolio/core/config/app_config.dart';
import 'package:portfolio/core/theme/app_decorations.dart';
import 'package:portfolio/core/web/iframe_embed.dart';
import 'package:portfolio/core/widgets/branded_image.dart';
import 'package:portfolio/features/public/providers/page_provider.dart';
import 'package:portfolio/features/public/widgets/interactive_effects.dart';
import 'package:portfolio/features/public/widgets/premium_site_header.dart';
import 'package:portfolio/features/public/widgets/section_navigator.dart';
import 'package:url_launcher/url_launcher.dart';

typedef NavigateCallback = void Function(String target);

class SectionShell extends StatelessWidget {
  const SectionShell({
    super.key,
    required this.id,
    required this.title,
    this.subtitle,
    this.eyebrow,
    required this.child,
    this.backgroundColor,
    this.centerHeader = false,
  });

  final String id;
  final String title;
  final String? subtitle;
  final String? eyebrow;
  final Widget child;
  final Color? backgroundColor;
  final bool centerHeader;

  @override
  Widget build(BuildContext context) {
    return FadeInSection(
      child: Container(
        key: Key('section-$id'),
        width: double.infinity,
        color: backgroundColor,
        padding: EdgeInsets.symmetric(
          horizontal: sectionHorizontalPadding(context),
          vertical: AppDecorations.sectionPaddingY,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppDecorations.maxContentWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title.isNotEmpty) ...[
                  SectionHeader(
                    title: title,
                    subtitle: subtitle,
                    eyebrow: eyebrow ?? title,
                    center: centerHeader,
                  ),
                  const SizedBox(height: 40),
                ],
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class HeroSection extends StatelessWidget {
  const HeroSection({super.key, required this.page, this.onNavigate});

  final Map<String, dynamic> page;
  final NavigateCallback? onNavigate;

  void _go(BuildContext context, String target) {
    final normalized = normalizeSectionTarget(target);
    if (onNavigate != null) {
      onNavigate!(normalized);
    } else {
      SectionNavigator.go(context, normalized);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = page['profile'] as Map<String, dynamic>? ?? {};
    final stats = (page['statistics'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    final theme = Theme.of(context);
    final isWide = MediaQuery.sizeOf(context).width > 960;
    final heroImage = profile['hero_image'] as Map<String, dynamic>?;
    final photo = profile['profile_photo'] as Map<String, dynamic>?;
    final imageUrl = heroImage?['url'] as String? ?? photo?['url'] as String?;
    final displayName = profile['display_name'] as String? ?? 'Dr. Arfanullah Raihan';
    final headline = profile['headline'] as String? ?? 'Expert Eye Care for Every Stage of Life';
    final nameStyle = GoogleFonts.playfairDisplay(
      fontSize: isWide ? 44 : 32,
      fontWeight: FontWeight.w600,
      color: theme.colorScheme.primary,
      height: 1.15,
    );

    return Container(
      key: const Key('section-hero'),
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            theme.scaffoldBackgroundColor,
            Colors.white,
            theme.colorScheme.secondary.withValues(alpha: 0.06),
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: isWide ? 40 : -40,
            top: isWide ? 20 : 60,
            child: Opacity(
              opacity: 0.07,
              child: OphthalmologyMark(size: isWide ? 280 : 180),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              sectionHorizontalPadding(context),
              isWide ? 48 : 32,
              sectionHorizontalPadding(context),
              isWide ? 64 : 48,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: AppDecorations.maxContentWidth),
                child: Flex(
                  direction: isWide ? Axis.horizontal : Axis.vertical,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      flex: isWide ? 6 : 0,
                      child: Column(
                        crossAxisAlignment: isWide ? CrossAxisAlignment.start : CrossAxisAlignment.center,
                        children: [
                          if (!isWide) ...[
                            _HeroPortraitFrame(imageUrl: imageUrl, compact: true),
                            const SizedBox(height: 24),
                          ],
                          Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            alignment: isWide ? WrapAlignment.start : WrapAlignment.center,
                            children: [
                              if (profile['hero_badge_text'] != null)
                                _Badge(text: profile['hero_badge_text'] as String, icon: Icons.verified),
                              if (profile['hero_secondary_badge'] != null)
                                _Badge(text: profile['hero_secondary_badge'] as String, outlined: true),
                            ],
                          ),
                          SizedBox(height: isWide ? 20 : 16),
                          Text(
                            displayName,
                            textAlign: isWide ? TextAlign.start : TextAlign.center,
                            style: nameStyle,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            headline,
                            textAlign: isWide ? TextAlign.start : TextAlign.center,
                            style: theme.textTheme.headlineMedium?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w700,
                              height: 1.25,
                            ),
                          ),
                          if (profile['tagline'] != null) ...[
                            const SizedBox(height: 16),
                            Text(
                              profile['tagline'] as String,
                              textAlign: isWide ? TextAlign.start : TextAlign.center,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: theme.colorScheme.onSurface.withValues(alpha: 0.72),
                                height: 1.75,
                              ),
                            ),
                          ],
                          if (stats.isNotEmpty) ...[
                            const SizedBox(height: 28),
                            Wrap(
                              spacing: 12,
                              runSpacing: 12,
                              alignment: isWide ? WrapAlignment.start : WrapAlignment.center,
                              children: stats.take(4).map((s) => _HeroStat(stat: s)).toList(),
                            ),
                          ],
                          const SizedBox(height: 32),
                          Wrap(
                            spacing: 14,
                            runSpacing: 14,
                            alignment: isWide ? WrapAlignment.start : WrapAlignment.center,
                            children: [
                              _HeroPillButton(
                                label: 'Book Appointment',
                                icon: Icons.calendar_month,
                                filled: true,
                                onTap: () => _go(context, 'contact_form'),
                              ),
                              _HeroPillButton(
                                label: 'Our Services',
                                icon: Icons.visibility_outlined,
                                onTap: () => _go(context, 'services'),
                              ),
                              _HeroPillButton(
                                label: 'Leave Review',
                                icon: Icons.rate_review_outlined,
                                onTap: () => _go(context, 'testimonials'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (isWide) ...[
                      const SizedBox(width: 48),
                      Expanded(
                        flex: 5,
                        child: _HeroPortraitFrame(imageUrl: imageUrl),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroPortraitFrame extends StatelessWidget {
  const _HeroPortraitFrame({this.imageUrl, this.compact = false});

  final String? imageUrl;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final w = compact ? 240.0 : 290.0;
    final h = compact ? 300.0 : 360.0;
    final outerW = compact ? 260.0 : 320.0;
    final outerH = compact ? 320.0 : 380.0;

    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: outerW,
          height: outerH,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                theme.colorScheme.secondary.withValues(alpha: 0.25),
                theme.colorScheme.primary.withValues(alpha: 0.08),
              ],
            ),
          ),
        ),
        Container(
          width: w,
          height: h,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: theme.colorScheme.primary.withValues(alpha: 0.18),
                blurRadius: 40,
                offset: const Offset(0, 20),
              ),
            ],
            border: Border.all(color: Colors.white, width: 6),
          ),
          clipBehavior: Clip.antiAlias,
          child: imageUrl != null && imageUrl!.isNotEmpty
              ? BrandedImage(
                  url: imageUrl!,
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                  borderRadius: 14,
                  alt: 'Dr. Arfanullah Raihan, consultant ophthalmologist',
                )
              : ColoredBox(
                  color: theme.colorScheme.primary.withValues(alpha: 0.08),
                  child: Icon(Icons.person, size: compact ? 72 : 96, color: theme.colorScheme.primary.withValues(alpha: 0.35)),
                ),
        ),
        if (!compact)
          Positioned(
            bottom: 24,
            right: 24,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.verified_user, color: theme.colorScheme.secondary, size: 16),
                  const SizedBox(width: 6),
                  Text(
                    'Board Certified',
                    style: theme.textTheme.labelSmall?.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _HeroPillButton extends StatefulWidget {
  const _HeroPillButton({
    required this.label,
    required this.icon,
    required this.onTap,
    this.filled = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final bool filled;

  @override
  State<_HeroPillButton> createState() => _HeroPillButtonState();
}

class _HeroPillButtonState extends State<_HeroPillButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (widget.filled) {
      return ElevatedButton.icon(
        onPressed: widget.onTap,
        icon: Icon(widget.icon, size: 18),
        label: Text(widget.label),
        style: ElevatedButton.styleFrom(
          backgroundColor: theme.colorScheme.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(40)),
        ),
      );
    }

    return OutlinedButton.icon(
      onPressed: widget.onTap,
      icon: Icon(widget.icon, size: 18),
      label: Text(widget.label),
      style: OutlinedButton.styleFrom(
        foregroundColor: theme.colorScheme.primary,
        side: BorderSide(color: theme.colorScheme.primary.withValues(alpha: 0.4)),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(40)),
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.stat, this.light = false});

  final Map<String, dynamic> stat;
  final bool light;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
      decoration: BoxDecoration(
        color: light ? Colors.white.withValues(alpha: 0.12) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: light ? Colors.white24 : theme.colorScheme.primary.withValues(alpha: 0.08)),
      ),
      child: Column(
        children: [
          Text(
            stat['value'] as String? ?? '',
            style: theme.textTheme.headlineSmall?.copyWith(
              color: light ? theme.colorScheme.secondary : theme.colorScheme.secondary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            stat['label'] as String? ?? '',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: light ? Colors.white.withValues(alpha: 0.85) : theme.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
        ],
      ),
    );
  }
}

class AboutSection extends StatelessWidget {
  const AboutSection({super.key, required this.page, required this.section, this.onNavigate});

  final Map<String, dynamic> page;
  final Map<String, dynamic> section;
  final NavigateCallback? onNavigate;

  @override
  Widget build(BuildContext context) {
    final profile = page['profile'] as Map<String, dynamic>? ?? {};
    final locations = (page['locations'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    final primary = locations.cast<Map<String, dynamic>?>().firstWhere(
          (l) => l?['is_primary'] == true,
          orElse: () => locations.isNotEmpty ? locations.first : null,
        );
    final specs = (profile['specializations'] as List<dynamic>? ?? []).cast<String>();
    final isWide = MediaQuery.sizeOf(context).width > 800;
    final photo = profile['profile_photo'] as Map<String, dynamic>?;

    return SectionShell(
      id: 'about',
      title: section['title'] as String? ?? 'About',
      subtitle: section['subtitle'] as String?,
      eyebrow: 'About Me',
      child: Flex(
        direction: isWide ? Axis.horizontal : Axis.vertical,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (photo?['url'] != null)
            Flexible(
              flex: 2,
              child: Padding(
                padding: EdgeInsets.only(right: isWide ? 48 : 0, bottom: isWide ? 0 : 32),
                child: BrandedImage(
                  url: photo!['url'] as String,
                  alt: photo['alt_text'] as String? ?? 'Dr. Arfanullah Raihan',
                  height: isWide ? 420 : 260,
                  width: double.infinity,
                  alignment: Alignment.topCenter,
                ),
              ),
            ),
          Flexible(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(profile['display_name'] as String? ?? '', style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 8),
                if (profile['registration_number'] != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.secondary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Reg. ${profile['registration_number']}',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: Theme.of(context).colorScheme.secondary,
                          ),
                    ),
                  ),
                const SizedBox(height: 20),
                if (profile['short_bio'] != null)
                  Text(profile['short_bio'] as String, style: Theme.of(context).textTheme.bodyLarge),
                if (profile['long_bio'] != null) ...[
                  const SizedBox(height: 16),
                  Text(profile['long_bio'] as String, style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.7)),
                ],
                if (specs.isNotEmpty) ...[
                  const SizedBox(height: 28),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: specs.map((s) => _SpecialtyChip(label: s)).toList(),
                  ),
                ],
                if (primary != null) ...[
                  const SizedBox(height: 32),
                  _InfoCard(
                    icon: Icons.schedule,
                    title: 'Consultation Hours',
                    lines: (primary['hours'] as List<dynamic>? ?? [])
                        .map((h) => '${h['days']}: ${h['hours']}')
                        .cast<String>()
                        .toList(),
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
  const StatisticsSection({super.key, required this.page, required this.section, this.onNavigate});

  final Map<String, dynamic> page;
  final Map<String, dynamic> section;
  final NavigateCallback? onNavigate;

  @override
  Widget build(BuildContext context) {
    final stats = (page['statistics'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    final theme = Theme.of(context);
    final columns = MediaQuery.sizeOf(context).width > 900 ? 4 : MediaQuery.sizeOf(context).width > 600 ? 2 : 1;

    return SectionShell(
      id: 'statistics',
      title: section['title'] as String? ?? 'Highlights',
      subtitle: section['subtitle'] as String?,
      eyebrow: 'Achievements',
      backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.04),
      centerHeader: true,
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          crossAxisSpacing: 24,
          mainAxisSpacing: 24,
          childAspectRatio: columns == 1 ? 2.8 : 1.4,
        ),
        itemCount: stats.length,
        itemBuilder: (context, index) {
          final stat = stats[index];
          return HoverLift(
            child: Card(
            elevation: 0,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Colors.white, theme.colorScheme.primary.withValues(alpha: 0.03)],
                ),
              ),
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(_statIcon(stat['icon'] as String?), color: theme.colorScheme.secondary, size: 28),
                  const SizedBox(height: 12),
                  Text(
                    stat['value'] as String? ?? '',
                    style: theme.textTheme.headlineMedium?.copyWith(color: theme.colorScheme.primary),
                  ),
                  const SizedBox(height: 8),
                  Text(stat['label'] as String? ?? '', textAlign: TextAlign.center, style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
          ),
          );
        },
      ),
    );
  }

  IconData _statIcon(String? icon) => switch (icon) {
        'verified' => Icons.verified,
        'groups' => Icons.groups,
        'favorite' => Icons.favorite,
        'visibility' => Icons.visibility,
        'medical_services' => Icons.medical_services,
        _ => Icons.remove_red_eye_outlined,
      };
}

class ServicesSection extends StatelessWidget {
  const ServicesSection({super.key, required this.page, required this.section, this.onNavigate});

  final Map<String, dynamic> page;
  final Map<String, dynamic> section;
  final NavigateCallback? onNavigate;

  @override
  Widget build(BuildContext context) {
    final services = (page['services'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    final columns = MediaQuery.sizeOf(context).width > 900 ? 3 : MediaQuery.sizeOf(context).width > 600 ? 2 : 1;

    return SectionShell(
      id: 'services',
      title: section['title'] as String? ?? 'Services',
      subtitle: section['subtitle'] as String?,
      eyebrow: 'Our Services',
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          crossAxisSpacing: 28,
          mainAxisSpacing: 28,
          childAspectRatio: columns == 1 ? 1.2 : 0.78,
        ),
        itemCount: services.length,
        itemBuilder: (context, index) => _ServiceCard(service: services[index], onNavigate: onNavigate),
      ),
    );
  }
}

class _ServiceCard extends StatefulWidget {
  const _ServiceCard({required this.service, this.onNavigate});

  final Map<String, dynamic> service;
  final NavigateCallback? onNavigate;

  @override
  State<_ServiceCard> createState() => _ServiceCardState();
}

class _ServiceCardState extends State<_ServiceCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final image = widget.service['image'] as Map<String, dynamic>?;
    final featured = widget.service['featured'] as bool? ?? false;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      cursor: SystemMouseCursors.click,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        transform: Matrix4.identity()..setTranslationRaw(0, _hovered ? -6 : 0, 0),
        child: Card(
          clipBehavior: Clip.antiAlias,
          elevation: _hovered ? 8 : 2,
          shadowColor: theme.colorScheme.primary.withValues(alpha: 0.18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (image?['url'] != null)
                BrandedImage(
                  url: image!['url'] as String,
                  aspectRatio: 16 / 10,
                  borderRadius: 0,
                  alignment: Alignment.topCenter,
                )
              else
                Container(
                  height: 8,
                  color: featured ? theme.colorScheme.secondary : theme.colorScheme.primary,
                ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (featured) _Badge(text: 'Featured', outlined: true),
                    if (featured) const SizedBox(height: 10),
                    Text(widget.service['title'] as String? ?? '', style: theme.textTheme.titleLarge),
                    if (widget.service['subtitle'] != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        widget.service['subtitle'] as String,
                        style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.secondary),
                      ),
                    ],
                    if (widget.service['description'] != null) ...[
                      const SizedBox(height: 12),
                      Text(widget.service['description'] as String, style: theme.textTheme.bodyMedium),
                    ],
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: () => widget.onNavigate?.call('contact_form'),
                      child: const Text('Learn more →'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class QualificationsSection extends StatelessWidget {
  const QualificationsSection({super.key, required this.page, required this.section, this.onNavigate});

  final Map<String, dynamic> page;
  final Map<String, dynamic> section;
  final NavigateCallback? onNavigate;

  @override
  Widget build(BuildContext context) {
    final items = (page['qualifications'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    final theme = Theme.of(context);

    return SectionShell(
      id: 'qualifications',
      title: section['title'] as String? ?? 'Qualifications',
      subtitle: section['subtitle'] as String?,
      eyebrow: 'Credentials',
      backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.04),
      child: Column(
        children: items.map((q) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: HoverLift(
              child: Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.secondary.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.school, color: theme.colorScheme.secondary),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(q['title'] as String? ?? '', style: theme.textTheme.titleMedium),
                          const SizedBox(height: 4),
                          Text('${q['institution'] ?? ''} · ${q['year'] ?? ''}', style: theme.textTheme.bodyMedium),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class OrganizationsSection extends StatelessWidget {
  const OrganizationsSection({super.key, required this.page, required this.section, this.onNavigate});

  final Map<String, dynamic> page;
  final Map<String, dynamic> section;
  final NavigateCallback? onNavigate;

  @override
  Widget build(BuildContext context) {
    final items = (page['organizations'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    final theme = Theme.of(context);
    final teamImage = page['team_image'] as Map<String, dynamic>?;
    final teamUrl = teamImage?['url'] as String?;

    return SectionShell(
      id: 'organizations',
      title: section['title'] as String? ?? 'Hospital Affiliations & Clinical Practice',
      subtitle: section['subtitle'] as String?,
      eyebrow: 'Our Team',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (teamUrl != null && teamUrl.isNotEmpty) ...[
            BrandedImage(
              url: teamUrl,
              alt: teamImage?['alt_text'] as String? ?? 'Hospital clinical rounds',
              aspectRatio: 16 / 9,
              width: double.infinity,
              alignment: Alignment.center,
            ),
            const SizedBox(height: 12),
            Text(
              'Hospital clinical rounds',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
            const SizedBox(height: 28),
          ],
          Wrap(
            spacing: 20,
            runSpacing: 20,
            children: items.map((org) {
              return SizedBox(
                width: MediaQuery.sizeOf(context).width > 600 ? 340 : double.infinity,
                child: Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(20),
                    leading: CircleAvatar(
                      backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.1),
                      child: Text((org['name'] as String? ?? 'O')[0], style: TextStyle(color: theme.colorScheme.primary)),
                    ),
                    title: Text(org['name'] as String? ?? '', style: theme.textTheme.titleMedium),
                    subtitle: Text(org['role'] as String? ?? ''),
                    trailing: org['url'] != null ? const Icon(Icons.open_in_new, size: 18) : null,
                    onTap: org['url'] != null ? () => _launchUrl(org['url'] as String) : null,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class ExperienceSection extends StatelessWidget {
  const ExperienceSection({super.key, required this.page, required this.section, this.onNavigate});

  final Map<String, dynamic> page;
  final Map<String, dynamic> section;
  final NavigateCallback? onNavigate;

  @override
  Widget build(BuildContext context) {
    final items = (page['experience'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    final theme = Theme.of(context);

    return SectionShell(
      id: 'experience',
      title: section['title'] as String? ?? 'Experience',
      subtitle: section['subtitle'] as String?,
      eyebrow: 'Career',
      child: Column(
        children: items.asMap().entries.map((entry) {
          final e = entry.value;
          final isLast = entry.key == items.length - 1;
          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Column(
                    children: [
                      Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: e['current'] == true ? theme.colorScheme.secondary : theme.colorScheme.primary,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                          boxShadow: [AppDecorations.cardShadow(theme.colorScheme.primary)],
                        ),
                      ),
                      if (!isLast) Expanded(child: Container(width: 2, color: theme.dividerColor)),
                    ],
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 28),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(child: Text(e['role'] as String? ?? '', style: theme.textTheme.titleLarge)),
                                  if (e['current'] == true) _Badge(text: 'Current'),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${e['organization'] ?? ''} · ${e['period'] ?? ''}',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                                ),
                              ),
                              if (e['description'] != null) ...[
                                const SizedBox(height: 12),
                                Text(e['description'] as String, style: theme.textTheme.bodyMedium),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

class TestimonialsSection extends StatefulWidget {
  const TestimonialsSection({super.key, required this.page, required this.section, this.onNavigate});

  final Map<String, dynamic> page;
  final Map<String, dynamic> section;
  final NavigateCallback? onNavigate;

  @override
  State<TestimonialsSection> createState() => _TestimonialsSectionState();
}

class _TestimonialsSectionState extends State<TestimonialsSection> {
  final _controller = PageController(viewportFraction: 0.85);
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = (widget.page['testimonials'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    final contact = widget.page['contact'] as Map<String, dynamic>? ?? {};
    final reviewUrl = contact['review_url'] as String?;
    final theme = Theme.of(context);

    return SectionShell(
      id: 'testimonials',
      title: widget.section['title'] as String? ?? 'Testimonials',
      subtitle: widget.section['subtitle'] as String?,
      eyebrow: 'Patient Stories',
      backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.04),
      centerHeader: true,
      child: Column(
        children: [
          SizedBox(
            height: 280,
            child: PageView.builder(
              controller: _controller,
              itemCount: items.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (context, index) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: HoverLift(
                  child: _TestimonialCard(testimonial: items[index]),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(items.length, (i) {
              return AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: i == _index ? 24 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: i == _index ? theme.colorScheme.secondary : theme.colorScheme.primary.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
              );
            }),
          ),
          const SizedBox(height: 28),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: [
              ElevatedButton.icon(
                onPressed: () => widget.onNavigate?.call('contact_form'),
                icon: const Icon(Icons.rate_review_outlined),
                label: const Text('Leave a Review'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.secondary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                ),
              ),
              if (reviewUrl != null && reviewUrl.isNotEmpty)
                OutlinedButton.icon(
                  onPressed: () async {
                    final uri = Uri.parse(reviewUrl);
                    if (await canLaunchUrl(uri)) {
                      await launchUrl(uri, webOnlyWindowName: '_blank');
                    }
                  },
                  icon: const Icon(Icons.open_in_new, size: 18),
                  label: const Text('Review on Google'),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Tell us about your visit — we read every message and appreciate your feedback.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
            ),
          ),
        ],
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
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('“', style: theme.textTheme.displayMedium?.copyWith(color: theme.colorScheme.secondary, height: 0.8)),
            const SizedBox(height: 8),
            Expanded(
              child: Text(
                testimonial['quote'] as String? ?? '',
                style: theme.textTheme.bodyLarge?.copyWith(fontStyle: FontStyle.italic, height: 1.7),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                if (photo?['url'] != null)
                  CircleAvatar(backgroundImage: NetworkImage(_fullMediaUrl(photo!['url'] as String)), radius: 24)
                else
                  CircleAvatar(
                    backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.1),
                    child: Text((testimonial['author_name'] as String? ?? '?')[0]),
                  ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(testimonial['author_name'] as String? ?? '', style: theme.textTheme.titleSmall),
                      Text(testimonial['author_role'] as String? ?? '', style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
                Row(
                  children: List.generate(
                    5,
                    (i) => Icon(
                      i < rating ? Icons.star : Icons.star_border,
                      size: 16,
                      color: theme.colorScheme.secondary,
                    ),
                  ),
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
  const VideosSection({super.key, required this.page, required this.section, this.onNavigate});

  final Map<String, dynamic> page;
  final Map<String, dynamic> section;
  final NavigateCallback? onNavigate;

  @override
  Widget build(BuildContext context) {
    final videos = (page['videos'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    final columns = MediaQuery.sizeOf(context).width > 900 ? 2 : 1;

    return SectionShell(
      id: 'media_videos',
      title: section['title'] as String? ?? 'Media',
      subtitle: section['subtitle'] as String?,
      eyebrow: 'Video Library',
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          crossAxisSpacing: 28,
          mainAxisSpacing: 28,
          childAspectRatio: columns == 1 ? 1.1 : 0.95,
        ),
        itemCount: videos.length,
        itemBuilder: (context, index) {
          final video = videos[index];
          final embedUrl = video['embed_url'] as String? ?? '';
          return Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: buildIframeEmbed(
                    url: embedUrl,
                    viewType: 'video-${video['id'] ?? index}',
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(video['title'] as String? ?? '', style: Theme.of(context).textTheme.titleMedium),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class GallerySection extends StatelessWidget {
  const GallerySection({super.key, required this.page, required this.section, this.onNavigate});

  final Map<String, dynamic> page;
  final Map<String, dynamic> section;
  final NavigateCallback? onNavigate;

  @override
  Widget build(BuildContext context) {
    final items = (page['gallery'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    final columns = MediaQuery.sizeOf(context).width > 900 ? 4 : MediaQuery.sizeOf(context).width > 600 ? 2 : 1;

    return SectionShell(
      id: 'gallery',
      title: section['title'] as String? ?? 'Gallery',
      subtitle: section['subtitle'] as String?,
      eyebrow: 'Our Practice',
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1,
        ),
        itemCount: items.length,
        itemBuilder: (context, index) {
          final item = items[index];
          final image = item['image'] as Map<String, dynamic>?;
          return HoverLift(
            child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (image?['url'] != null)
                  BrandedImage(url: image!['url'] as String, borderRadius: 12)
                else
                  Container(color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.08)),
                if (item['caption'] != null)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      color: Colors.black54,
                      child: Text(
                        item['caption'] as String,
                        style: const TextStyle(color: Colors.white, fontSize: 13),
                      ),
                    ),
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

class LocationsSection extends StatelessWidget {
  const LocationsSection({super.key, required this.page, required this.section, this.onNavigate});

  final Map<String, dynamic> page;
  final Map<String, dynamic> section;
  final NavigateCallback? onNavigate;

  Future<void> _openMap(String? url) async {
    if (url == null || url.isEmpty) return;
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, webOnlyWindowName: '_blank');
    }
  }

  @override
  Widget build(BuildContext context) {
    final locations = (page['locations'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    final isWide = MediaQuery.sizeOf(context).width > 800;
    final theme = Theme.of(context);

    return SectionShell(
      id: 'locations',
      title: section['title'] as String? ?? 'Locations',
      subtitle: section['subtitle'] as String?,
      eyebrow: 'Visit Us',
      child: Column(
        children: locations.map((loc) {
          final hours = (loc['hours'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
          final mapUrl = loc['map_url'] as String? ??
              (loc['address'] != null
                  ? 'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(loc['address'] as String)}'
                  : null);
          final embedUrl = loc['map_embed_url'] as String? ??
              (loc['address'] != null
                  ? 'https://maps.google.com/maps?q=${Uri.encodeComponent(loc['address'] as String)}&hl=en&z=16&output=embed'
                  : null);

          return Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: HoverLift(
              child: Card(
                elevation: 2,
                shadowColor: theme.colorScheme.primary.withValues(alpha: 0.15),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(loc['name'] as String? ?? '', style: theme.textTheme.titleLarge),
                          ),
                          if (loc['is_primary'] == true) ...[
                            const SizedBox(width: 8),
                            _Badge(text: 'Primary', outlined: true),
                          ],
                        ],
                      ),
                      if (loc['consultation_days'] != null) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.secondary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.event_available, size: 18, color: theme.colorScheme.secondary),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Consultation: ${loc['consultation_days']}',
                                  style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      _infoLine(context, Icons.location_on, loc['address'] as String? ?? ''),
                      if (loc['phone'] != null) ...[
                        const SizedBox(height: 10),
                        _infoLine(context, Icons.phone, loc['phone'] as String),
                      ],
                      if (hours.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Text('Hours', style: theme.textTheme.titleSmall),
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
                      if (mapUrl != null) ...[
                        const SizedBox(height: 16),
                        OutlinedButton.icon(
                          onPressed: () => _openMap(mapUrl),
                          icon: const Icon(Icons.map_outlined, size: 18),
                          label: const Text('Open in Google Maps'),
                        ),
                      ],
                      if (embedUrl != null) ...[
                        const SizedBox(height: 16),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: SizedBox(
                            height: 140,
                            width: double.infinity,
                            child: MouseRegion(
                              cursor: SystemMouseCursors.click,
                              child: GestureDetector(
                                onTap: () => _openMap(mapUrl),
                                child: buildIframeEmbed(
                                  url: embedUrl,
                                  viewType: 'map-${loc['id'] ?? loc['name']}',
                                  aspectRatio: 3 / 1,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _infoLine(BuildContext context, IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 10),
        Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyLarge)),
      ],
    );
  }
}

class ContactStripSection extends StatelessWidget {
  const ContactStripSection({super.key, required this.page, required this.section, this.onNavigate});

  final Map<String, dynamic> page;
  final Map<String, dynamic> section;
  final NavigateCallback? onNavigate;

  @override
  Widget build(BuildContext context) {
    final contact = page['contact'] as Map<String, dynamic>? ?? {};
    final locations = (page['locations'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    final primary = locations.cast<Map<String, dynamic>?>().firstWhere(
          (l) => l?['is_primary'] == true,
          orElse: () => locations.isNotEmpty ? locations.first : null,
        );
    final theme = Theme.of(context);
    final isWide = MediaQuery.sizeOf(context).width > 800;

    return Container(
      key: const Key('section-contact_strip'),
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: sectionHorizontalPadding(context), vertical: 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppDecorations.maxContentWidth),
          child: Card(
            color: theme.colorScheme.primary,
            elevation: 8,
            shadowColor: theme.colorScheme.primary.withValues(alpha: 0.3),
            child: Padding(
              padding: EdgeInsets.all(isWide ? 40 : 28),
              child: Flex(
                direction: isWide ? Axis.horizontal : Axis.vertical,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Schedule Your Consultation',
                          style: theme.textTheme.headlineSmall?.copyWith(color: Colors.white),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          primary?['address'] as String? ?? 'Contact us to book an appointment.',
                          style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white.withValues(alpha: 0.85)),
                        ),
                      ],
                    ),
                  ),
                  if (isWide) const SizedBox(width: 32),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      if (contact['phone'] != null)
                        _ContactChip(
                          icon: Icons.phone,
                          label: contact['phone'] as String,
                          onTap: () => _launch('tel:${contact['phone']}'),
                          light: true,
                        ),
                      ElevatedButton(
                        onPressed: () => onNavigate?.call('contact_form'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.colorScheme.secondary,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Book Now'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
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
  const CtaBannerSection({super.key, required this.page, required this.section, this.onNavigate});

  final Map<String, dynamic> page;
  final Map<String, dynamic> section;
  final NavigateCallback? onNavigate;

  @override
  Widget build(BuildContext context) {
    final cta = page['cta'] as Map<String, dynamic>? ?? {};
    final badges = (cta['trust_badges'] as List<dynamic>? ?? []).cast<String>();
    final theme = Theme.of(context);

    return Container(
      key: const Key('section-cta_banner'),
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: sectionHorizontalPadding(context), vertical: AppDecorations.sectionPaddingY),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [theme.colorScheme.primary, theme.colorScheme.primary.withValues(alpha: 0.88)],
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 840),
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
                  style: theme.textTheme.bodyLarge?.copyWith(color: Colors.white.withValues(alpha: 0.9), height: 1.7),
                ),
              ],
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: () => onNavigate?.call(normalizeSectionTarget(cta['primary_action'] as String? ?? 'contact_form')),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.secondary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 18),
                ),
                child: Text(cta['primary_label'] as String? ?? 'Get in Touch'),
              ),
              if (badges.isNotEmpty) ...[
                const SizedBox(height: 32),
                Wrap(
                  spacing: 20,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: badges.map((b) => _TrustBadge(text: b)).toList(),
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
  const ContactFormSection({super.key, required this.page, required this.section, this.onNavigate});

  final Map<String, dynamic> page;
  final Map<String, dynamic> section;
  final NavigateCallback? onNavigate;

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
    final isWide = MediaQuery.sizeOf(context).width > 800;

    return SectionShell(
      id: 'contact_form',
      title: widget.section['title'] as String? ?? 'Contact',
      subtitle: widget.section['subtitle'] as String?,
      eyebrow: 'Get In Touch',
      child: isWide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildInfo(contact)),
                const SizedBox(width: 48),
                Expanded(child: contact['form_enabled'] as bool? ?? true ? _buildForm(contact) : const SizedBox.shrink()),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfo(contact),
                const SizedBox(height: 32),
                if (contact['form_enabled'] as bool? ?? true) _buildForm(contact),
              ],
            ),
    );
  }

  Widget _buildInfo(Map<String, dynamic> contact) {
    final socials = (widget.page['social_links'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Ready to begin?', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 12),
        Text(
          'Send a message and our team will respond within one business day.',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
              ),
        ),
        const SizedBox(height: 24),
        if (contact['email'] != null) _infoRow(Icons.email_outlined, contact['email'] as String),
        if (contact['phone'] != null) _infoRow(Icons.phone_outlined, contact['phone'] as String),
        if (socials.isNotEmpty) ...[
          const SizedBox(height: 28),
          Text('Connect', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: socials.map((s) => _SocialButton(link: s)).toList(),
          ),
        ],
      ],
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Icon(icon, size: 22, color: Theme.of(context).colorScheme.secondary),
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
          padding: const EdgeInsets.all(40),
          child: Column(
            children: [
              Icon(Icons.check_circle, size: 56, color: Theme.of(context).colorScheme.secondary),
              const SizedBox(height: 16),
              Text(_successMessage!, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodyLarge),
            ],
          ),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Full Name'),
                validator: (v) => v == null || v.length < 2 ? 'Enter your name' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email Address'),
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
                decoration: const InputDecoration(labelText: 'How can we help?'),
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
                child: Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'DEMO CONTENT — Replace content via ',
                      style: TextStyle(color: Colors.brown.shade800, fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                    GestureDetector(
                      onTap: () async {
                        final uri = Uri.parse(AppConfig.resolveAdminUiUrl());
                        if (await canLaunchUrl(uri)) {
                          await launchUrl(uri, webOnlyWindowName: '_blank');
                        }
                      },
                      child: Text(
                        'Admin Login',
                        style: TextStyle(
                          color: Colors.brown.shade900,
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                    Text(
                      '.',
                      style: TextStyle(color: Colors.brown.shade800, fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                  ],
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
  const SiteFooter({super.key, required this.page, this.onNavigate});

  final Map<String, dynamic> page;
  final NavigateCallback? onNavigate;

  @override
  Widget build(BuildContext context) {
    final footer = page['footer'] as Map<String, dynamic>? ?? {};
    final site = page['site'] as Map<String, dynamic>? ?? {};
    final services = (page['services'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    final contact = page['contact'] as Map<String, dynamic>? ?? {};
    final theme = Theme.of(context);
    final columns = (footer['columns'] as List<dynamic>? ?? []).cast<Map<String, dynamic>>();
    final isWide = MediaQuery.sizeOf(context).width > 900;

    return Container(
      width: double.infinity,
      color: theme.colorScheme.primary,
      padding: EdgeInsets.symmetric(horizontal: sectionHorizontalPadding(context), vertical: 56),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppDecorations.maxContentWidth),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Flex(
                direction: isWide ? Axis.horizontal : Axis.vertical,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(site['site_name'] as String? ?? 'Portfolio', style: theme.textTheme.titleLarge?.copyWith(color: Colors.white)),
                        const SizedBox(height: 12),
                        Text(
                          footer['about_text'] as String? ?? '',
                          style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white.withValues(alpha: 0.8), height: 1.6),
                        ),
                      ],
                    ),
                  ),
                  if (isWide) const SizedBox(width: 48),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Services', style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.secondary)),
                        const SizedBox(height: 12),
                        ...services.take(5).map(
                              (s) => Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: InkWell(
                                  onTap: () => onNavigate?.call('services'),
                                  child: Text(
                                    s['title'] as String? ?? '',
                                    style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white.withValues(alpha: 0.85)),
                                  ),
                                ),
                              ),
                            ),
                      ],
                    ),
                  ),
                  if (isWide) const SizedBox(width: 48),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Contact', style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.secondary)),
                        const SizedBox(height: 12),
                        if (contact['phone'] != null)
                          Text(contact['phone'] as String, style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white.withValues(alpha: 0.85))),
                        if (contact['email'] != null) ...[
                          const SizedBox(height: 8),
                          Text(contact['email'] as String, style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white.withValues(alpha: 0.85))),
                        ],
                        ...columns.expand((col) {
                          final items = (col['items'] as List<dynamic>? ?? []).cast<String>();
                          return [
                            const SizedBox(height: 16),
                            Text(col['title'] as String? ?? '', style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.secondary)),
                            const SizedBox(height: 8),
                            ...items.map(
                              (item) => Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Text(item, style: theme.textTheme.bodySmall?.copyWith(color: Colors.white.withValues(alpha: 0.75))),
                              ),
                            ),
                          ];
                        }),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 40),
              Divider(color: Colors.white.withValues(alpha: 0.15)),
              const SizedBox(height: 20),
              Text(
                footer['copyright_text'] as String? ?? '© ${DateTime.now().year} All rights reserved.',
                style: theme.textTheme.bodySmall?.copyWith(color: Colors.white.withValues(alpha: 0.6)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.text, this.outlined = false, this.icon, this.light = false});

  final String text;
  final bool outlined;
  final IconData? icon;
  final bool light;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = light ? theme.colorScheme.secondary : theme.colorScheme.secondary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: outlined
            ? Colors.transparent
            : (light ? Colors.white.withValues(alpha: 0.15) : accent.withValues(alpha: 0.15)),
        border: outlined ? Border.all(color: light ? Colors.white70 : accent) : null,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: light ? accent : accent),
            const SizedBox(width: 6),
          ],
          Text(
            text,
            style: theme.textTheme.labelLarge?.copyWith(
              color: light ? Colors.white : (outlined ? accent : theme.colorScheme.primary),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _SpecialtyChip extends StatelessWidget {
  const _SpecialtyChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.12)),
      ),
      child: Text(label, style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.primary)),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.icon, required this.title, required this.lines});

  final IconData icon;
  final String title;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: theme.colorScheme.secondary, size: 20),
                const SizedBox(width: 10),
                Text(title, style: theme.textTheme.titleSmall),
              ],
            ),
            const SizedBox(height: 12),
            ...lines.map((line) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(line, style: theme.textTheme.bodyMedium),
                )),
          ],
        ),
      ),
    );
  }
}

class _ContactChip extends StatelessWidget {
  const _ContactChip({required this.icon, required this.label, required this.onTap, this.light = false});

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
            Text(label, style: TextStyle(color: light ? Colors.white : Theme.of(context).colorScheme.onSurface, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}

class _TrustBadge extends StatelessWidget {
  const _TrustBadge({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.check_circle, color: Colors.white70, size: 16),
        const SizedBox(width: 6),
        Text(text, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white.withValues(alpha: 0.85))),
      ],
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({required this.link});

  final Map<String, dynamic> link;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return OutlinedButton.icon(
      onPressed: () => _launchUrl(link['url'] as String?),
      icon: Icon(_socialIcon(link['platform'] as String?), size: 18),
      label: Text(link['label'] as String? ?? link['platform'] as String? ?? ''),
      style: OutlinedButton.styleFrom(foregroundColor: theme.colorScheme.primary),
    );
  }

  IconData _socialIcon(String? platform) => switch (platform) {
        'linkedin' => Icons.work_outline,
        'facebook' => Icons.facebook,
        'instagram' => Icons.camera_alt_outlined,
        _ => Icons.link,
      };
}

String _fullMediaUrl(String? url) {
  if (url == null) return '';
  return url.startsWith('http') ? url : '${AppConfig.apiBaseUrl}$url';
}

Future<void> _launchUrl(String? url) async {
  if (url == null || url.isEmpty) return;
  final uri = Uri.parse(url);
  if (await canLaunchUrl(uri)) await launchUrl(uri);
}

Widget buildSectionWidget({
  required String key,
  required Map<String, dynamic> page,
  required Map<String, dynamic> section,
  NavigateCallback? onNavigate,
}) {
  return switch (key) {
    'hero' => HeroSection(page: page, onNavigate: onNavigate),
    'about' => AboutSection(page: page, section: section, onNavigate: onNavigate),
    'statistics' => StatisticsSection(page: page, section: section, onNavigate: onNavigate),
    'services' => ServicesSection(page: page, section: section, onNavigate: onNavigate),
    'qualifications' => QualificationsSection(page: page, section: section, onNavigate: onNavigate),
    'organizations' => OrganizationsSection(page: page, section: section, onNavigate: onNavigate),
    'experience' => ExperienceSection(page: page, section: section, onNavigate: onNavigate),
    'testimonials' => TestimonialsSection(page: page, section: section, onNavigate: onNavigate),
    'media_videos' => VideosSection(page: page, section: section, onNavigate: onNavigate),
    'videos' => VideosSection(page: page, section: section, onNavigate: onNavigate),
    'gallery' => GallerySection(page: page, section: section, onNavigate: onNavigate),
    'locations' => LocationsSection(page: page, section: section, onNavigate: onNavigate),
    'contact_strip' => ContactStripSection(page: page, section: section, onNavigate: onNavigate),
    'cta_banner' => CtaBannerSection(page: page, section: section, onNavigate: onNavigate),
    'contact_form' => ContactFormSection(page: page, section: section, onNavigate: onNavigate),
    _ => SectionShell(
        id: key,
        title: section['title'] as String? ?? key,
        subtitle: section['subtitle'] as String?,
        child: const SizedBox.shrink(),
      ),
  };
}
