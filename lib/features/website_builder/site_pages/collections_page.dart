import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../site_model.dart';
import 'site_shared.dart';

/// Collections page — every category.
class SiteCollectionsPage extends StatelessWidget {
  final SiteData data;
  const SiteCollectionsPage({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return SiteSection(
      eyebrow: 'Shop by category',
      title: 'Our Collections',
      accent: data.accent,
      child: Wrap(
        spacing: 20,
        runSpacing: 20,
        alignment: WrapAlignment.center,
        children: [
          for (final c in data.collections)
            Container(
              width: 240,
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.line),
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 34,
                    backgroundColor: data.accent.withValues(alpha: 0.12),
                    child: Icon(c.icon, color: data.accent, size: 30),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    c.name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'View designs →',
                    style: TextStyle(
                      color: AppColors.burgundy,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
