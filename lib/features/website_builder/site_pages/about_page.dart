import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../site_model.dart';
import 'site_shared.dart';

/// About page — story text and headline stats.
class SiteAboutPage extends StatelessWidget {
  final SiteData data;
  const SiteAboutPage({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return SiteSection(
      eyebrow: 'Our story',
      title: data.aboutTitle,
      accent: data.accent,
      bg: AppColors.ivory,
      child: Column(
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Text(
              data.aboutText,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                height: 1.7,
                color: AppColors.ink,
              ),
            ),
          ),
          const SizedBox(height: 34),
          Wrap(
            spacing: 44,
            runSpacing: 20,
            alignment: WrapAlignment.center,
            children: [
              for (final s in data.stats)
                Column(
                  children: [
                    Text(
                      s.value,
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w800,
                        color: data.accent,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      s.label,
                      style: const TextStyle(color: AppColors.inkSoft),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}
