import 'package:flutter/material.dart';
import 'package:proven/core/theme/app_palette.dart';

/// Shows the first project image (small Cloudinary version). If there is no
/// image, or it fails to load, an icon is shown instead.
class ProjectCover extends StatelessWidget {
  const ProjectCover({
    super.key,
    required this.url,
    this.icon = Icons.image_outlined,
    this.thumbWidth = 600,
    this.fit = BoxFit.cover,
  });

  final String? url;
  final IconData icon;
  final int thumbWidth;
  final BoxFit fit;

  /// First valid http link in the images field
  static String? firstImage(dynamic images) {
    if (images is List) {
      for (final e in images) {
        final s = '$e';
        if (s.startsWith('http')) return s;
      }
    }
    return null;
  }

  /// Asks Cloudinary for a smaller version (faster, less data)
  static String thumb(String url, int width) {
    const marker = '/upload/';
    if (!url.contains('res.cloudinary.com') || !url.contains(marker)) return url;
    return url.replaceFirst(marker, '$marker' 'w_$width,c_limit,q_auto,f_auto/');
  }

  Widget _placeholder(BuildContext context) {
    final p = context.palette;
    return Container(
      color: p.bg,
      alignment: Alignment.center,
      child: Icon(icon, size: 30, color: p.accent.withValues(alpha: 0.7)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final u = url;
    if (u == null || !u.startsWith('http')) return _placeholder(context);
    return Image.network(
      thumb(u, thumbWidth),
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      loadingBuilder: (_, child, progress) =>
          progress == null ? child : _placeholder(context),
      errorBuilder: (_, __, ___) => _placeholder(context),
    );
  }
}