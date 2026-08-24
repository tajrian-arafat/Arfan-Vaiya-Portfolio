import 'package:flutter/material.dart';
import 'package:portfolio/core/config/app_config.dart';

class BrandedImage extends StatelessWidget {
  const BrandedImage({
    super.key,
    required this.url,
    this.alt,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.height,
    this.width,
    this.borderRadius = 16,
    this.aspectRatio,
  });

  final String url;
  final String? alt;
  final BoxFit fit;
  final Alignment alignment;
  final double? height;
  final double? width;
  final double borderRadius;
  final double? aspectRatio;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final imageUrl = url.startsWith('http') ? url : '${AppConfig.apiBaseUrl}$url';

    Widget image = Image.network(
      imageUrl,
      fit: fit,
      alignment: alignment,
      height: height,
      width: width,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return Container(
          height: height,
          width: width,
          alignment: Alignment.center,
          color: theme.colorScheme.primary.withValues(alpha: 0.06),
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: theme.colorScheme.secondary,
          ),
        );
      },
      errorBuilder: (_, _, _) => _placeholder(theme),
    );

    if (aspectRatio != null) {
      image = AspectRatio(aspectRatio: aspectRatio!, child: image);
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Semantics(label: alt, child: image),
    );
  }

  Widget _placeholder(ThemeData theme) {
    return Container(
      height: height,
      width: width,
      color: theme.colorScheme.primary.withValues(alpha: 0.08),
      child: Icon(Icons.image_outlined, size: 48, color: theme.colorScheme.primary.withValues(alpha: 0.25)),
    );
  }
}
