import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../site_model.dart';
import 'site_shared.dart';

/// Gallery page — showcase grid.
class SiteGalleryPage extends StatelessWidget {
  final SiteData data;
  const SiteGalleryPage({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return SiteSection(
      eyebrow: 'Showcase',
      title: 'Gallery',
      accent: data.accent,
      child: Wrap(
        spacing: 14,
        runSpacing: 14,
        alignment: WrapAlignment.center,
        children: [
          for (int i = 0; i < data.galleryCount; i++)
            Container(
              width: 160,
              height: 160,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: i.isEven
                      ? [AppColors.beige, const Color(0xFFF6F0E6)]
                      : [const Color(0xFFF3E9D8), AppColors.goldSoft],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.image_rounded,
                color: data.accent.withValues(alpha: 0.5),
                size: 34,
              ),
            ),
        ],
      ),
    );
  }
}
