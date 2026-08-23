import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:portfolio/core/config/app_config.dart';
import 'package:portfolio/features/public/widgets/section_navigator.dart';
import 'package:url_launcher/url_launcher.dart';

/// Pinned premium header: logo left · nav center · appointment pill right.
class PremiumSiteHeader extends StatelessWidget {
  const PremiumSiteHeader({
    super.key,
    required this.site,
    required this.profile,
    required this.navigation,
    required this.contact,
    required this.onNavigate,
  });

  final Map<String, dynamic> site;
  final Map<String, dynamic> profile;
  final List<Map<String, dynamic>> navigation;
  final Map<String, dynamic> contact;
  final void Function(String target) onNavigate;

  void _navigate(String target) => onNavigate(normalizeSectionTarget(target));

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isCompact = width < 960;
    final theme = Theme.of(context);
    final displayName = profile['display_name'] as String? ?? site['site_name'] as String? ?? 'Doctor';
    final specialty = profile['professional_title'] as String? ?? 'Consultant Ophthalmologist';

    return Material(
      elevation: 2,
      shadowColor: theme.colorScheme.primary.withValues(alpha: 0.1),
      color: theme.scaffoldBackgroundColor,
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 76,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: sectionHorizontalPadding(context), vertical: 10),
            child: isCompact
                ? _CompactHeader(
                    navigation: navigation,
                    onNavigate: _navigate,
                  )
                : _DesktopHeader(
                    displayName: displayName,
                    specialty: specialty,
                    navigation: navigation,
                    contact: contact,
                    onNavigate: _navigate,
                  ),
          ),
        ),
      ),
    );
  }
}

class _DesktopHeader extends StatelessWidget {
  const _DesktopHeader({
    required this.displayName,
    required this.specialty,
    required this.navigation,
    required this.contact,
    required this.onNavigate,
  });

  final String displayName;
  final String specialty;
  final List<Map<String, dynamic>> navigation;
  final Map<String, dynamic> contact;
  final void Function(String) onNavigate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          flex: 4,
          child: _HeaderLogo(
            displayName: displayName,
            specialty: specialty,
            onTap: () => onNavigate('hero'),
          ),
        ),
        Expanded(
          flex: 5,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: navigation.map((item) {
              return _PremiumNavLink(
                label: (item['label'] as String? ?? '').toUpperCase(),
                onTap: () => onNavigate(item['target'] as String? ?? ''),
              );
            }).toList(),
          ),
        ),
        Expanded(
          flex: 4,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () => onNavigate('testimonials'),
                child: Text(
                  'LEAVE REVIEW',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                    color: theme.colorScheme.primary.withValues(alpha: 0.7),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _AppointmentPillButton(
                phone: contact['phone'] as String?,
                onBook: () => onNavigate('contact_form'),
              ),
              const SizedBox(width: 8),
              IconButton(
                tooltip: 'Admin',
                icon: Icon(Icons.admin_panel_settings_outlined, color: theme.colorScheme.primary.withValues(alpha: 0.45), size: 20),
                onPressed: () async {
                  final uri = Uri.parse(AppConfig.resolveAdminUiUrl());
                  if (await canLaunchUrl(uri)) await launchUrl(uri, webOnlyWindowName: '_blank');
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CompactHeader extends StatelessWidget {
  const _CompactHeader({
    required this.navigation,
    required this.onNavigate,
  });

  final List<Map<String, dynamic>> navigation;
  final void Function(String) onNavigate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onTap: () => onNavigate('hero'),
            child: OphthalmologyMark(size: 40),
          ),
        ),
        const Spacer(),
        IconButton(
          tooltip: 'Book Appointment',
          onPressed: () => onNavigate('contact_form'),
          icon: Icon(Icons.calendar_month, color: theme.colorScheme.primary),
        ),
        IconButton(
          tooltip: 'Admin Login',
          icon: Icon(Icons.admin_panel_settings_outlined, color: theme.colorScheme.primary),
          onPressed: () => _openAdmin(),
        ),
        IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () => _openMenu(context),
        ),
      ],
    );
  }

  void _openMenu(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ...navigation.map(
                (item) => ListTile(
                  title: Text((item['label'] as String? ?? '').toUpperCase()),
                  onTap: () {
                    Navigator.pop(ctx);
                    onNavigate(item['target'] as String? ?? '');
                  },
                ),
              ),
              const SizedBox(height: 8),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  onNavigate('contact_form');
                },
                icon: const Icon(Icons.calendar_month),
                label: const Text('Book Appointment'),
              ),
              const SizedBox(height: 8),
              ElevatedButton(onPressed: () { Navigator.pop(ctx); onNavigate('testimonials'); }, child: const Text('Leave Review')),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.pop(ctx);
                  _openAdmin();
                },
                icon: const Icon(Icons.admin_panel_settings_outlined),
                label: const Text('Admin Login'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openAdmin() async {
    final uri = Uri.parse(AppConfig.resolveAdminUiUrl());
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, webOnlyWindowName: '_blank');
    }
  }
}

class _HeaderLogo extends StatelessWidget {
  const _HeaderLogo({
    required this.displayName,
    required this.specialty,
    this.compact = false,
    required this.onTap,
  });

  final String displayName;
  final String specialty;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final script = GoogleFonts.playfairDisplay(
      fontSize: compact ? 16 : 20,
      fontWeight: FontWeight.w600,
      color: theme.colorScheme.primary,
      height: 1.15,
    );
    final tagStyle = theme.textTheme.labelSmall?.copyWith(
      letterSpacing: 1.6,
      fontWeight: FontWeight.w700,
      color: theme.colorScheme.secondary.withValues(alpha: 0.85),
      fontSize: compact ? 8 : 9,
    );

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            OphthalmologyMark(size: compact ? 40 : 52),
            SizedBox(width: compact ? 10 : 14),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(displayName, style: script, maxLines: 1, overflow: TextOverflow.ellipsis),
                  if (!compact) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Expanded(child: Container(height: 1, color: theme.colorScheme.secondary.withValues(alpha: 0.35))),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: Text(specialty.toUpperCase(), style: tagStyle, maxLines: 1, overflow: TextOverflow.ellipsis),
                        ),
                        Expanded(child: Container(height: 1, color: theme.colorScheme.secondary.withValues(alpha: 0.35))),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Original stylized eye mark — inspired by medical branding, not a copy.
class OphthalmologyMark extends StatelessWidget {
  const OphthalmologyMark({super.key, this.size = 52});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _OphthalmologyMarkPainter(Theme.of(context).colorScheme)),
    );
  }
}

class _OphthalmologyMarkPainter extends CustomPainter {
  _OphthalmologyMarkPainter(this.scheme);

  final ColorScheme scheme;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final r = size.width * 0.38;

    final iris = Paint()..color = scheme.secondary;
    canvas.drawCircle(center, r * 0.55, iris);

    final pupil = Paint()..color = scheme.primary;
    canvas.drawCircle(center, r * 0.22, pupil);

    final highlight = Paint()..color = Colors.white.withValues(alpha: 0.9);
    canvas.drawCircle(center + Offset(-r * 0.12, -r * 0.12), r * 0.08, highlight);

    final arcs = [
      (scheme.secondary, 0.8, 1.4),
      (scheme.primary.withValues(alpha: 0.7), 2.0, 2.6),
      (const Color(0xFF52B788), 3.4, 4.0),
    ];
    for (final (color, start, end) in arcs) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: r * 1.05),
        start,
        end - start,
        false,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = size.width * 0.055
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PremiumNavLink extends StatefulWidget {
  const _PremiumNavLink({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  State<_PremiumNavLink> createState() => _PremiumNavLinkState();
}

class _PremiumNavLinkState extends State<_PremiumNavLink> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = _hovered ? theme.colorScheme.secondary : const Color(0xFF2D3748);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: TextButton(
        onPressed: widget.onTap,
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          foregroundColor: color,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.1,
                color: color,
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              margin: const EdgeInsets.only(top: 3),
              height: 2,
              width: _hovered ? 18 : 0,
              decoration: BoxDecoration(
                color: theme.colorScheme.secondary,
                borderRadius: BorderRadius.circular(1),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppointmentPillButton extends StatefulWidget {
  const _AppointmentPillButton({
    required this.onBook,
    this.phone,
    this.compact = false,
  });

  final VoidCallback onBook;
  final String? phone;
  final bool compact;

  @override
  State<_AppointmentPillButton> createState() => _AppointmentPillButtonState();
}

class _AppointmentPillButtonState extends State<_AppointmentPillButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final accent = theme.colorScheme.secondary;

    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onBook,
          borderRadius: BorderRadius.circular(40),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            transform: _hovered ? (Matrix4.identity()..setTranslationRaw(0, -2, 0)) : Matrix4.identity(),
            padding: EdgeInsets.symmetric(horizontal: widget.compact ? 14 : 22, vertical: widget.compact ? 10 : 12),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [primary, Color.lerp(primary, accent, 0.45)!],
              ),
              borderRadius: BorderRadius.circular(40),
              boxShadow: [
                BoxShadow(
                  color: primary.withValues(alpha: _hovered ? 0.35 : 0.22),
                  blurRadius: _hovered ? 18 : 12,
                  offset: Offset(0, _hovered ? 6 : 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.phone_in_talk_rounded, color: Colors.white, size: 18),
                const SizedBox(width: 8),
                Text(
                  widget.compact ? 'Book' : 'Book Appointment',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13),
                ),
              ],
            ),
          ),
        ),
      ),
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
