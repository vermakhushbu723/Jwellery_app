import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../site_model.dart';
import 'site_shared.dart';

/// Home page — hero plus teasers that link to other pages.
class SiteHomePage extends StatelessWidget {
  final SiteData data;
  final ValueChanged<SitePage> onNavigate;
  const SiteHomePage({super.key, required this.data, required this.onNavigate});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Hero
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 24),
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.burgundyDark,
                AppColors.burgundy,
                Color(0xFF8A2B3D),
              ],
            ),
          ),
          child: Column(
            children: [
              Text(
                data.heroEyebrow.toUpperCase(),
                style: TextStyle(
                  color: data.accent,
                  letterSpacing: 4,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                data.heroHeading,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 40,
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'serif',
                ),
              ),
              const SizedBox(height: 18),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Text(
                  data.heroSub,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 15,
                    height: 1.6,
                  ),
                ),
              ),
              const SizedBox(height: 28),
              Wrap(
                spacing: 14,
                runSpacing: 12,
                alignment: WrapAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: () => onNavigate(SitePage.featured),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: data.accent,
                      foregroundColor: AppColors.burgundyDark,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 28,
                        vertical: 18,
                      ),
                    ),
                    child: Text(
                      data.heroCta,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  OutlinedButton(
                    onPressed: () => onNavigate(SitePage.contact),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white54),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 28,
                        vertical: 18,
                      ),
                    ),
                    child: const Text('Book Appointment'),
                  ),
                ],
              ),
            ],
          ),
        ),
        // Collections teaser
        SiteSection(
          eyebrow: 'Shop by category',
          title: 'Our Collections',
          accent: data.accent,
          bg: AppColors.ivory,
          child: Wrap(
            spacing: 18,
            runSpacing: 18,
            alignment: WrapAlignment.center,
            children: [
              for (final c in data.collections)
                _MiniCat(c: c, accent: data.accent),
            ],
          ),
        ),
        // Featured teaser (first 4)
        SiteSection(
          eyebrow: 'Best sellers',
          title: 'Featured Pieces',
          accent: data.accent,
          child: Column(
            children: [
              Wrap(
                spacing: 18,
                runSpacing: 18,
                alignment: WrapAlignment.center,
                children: [
                  for (final f in data.featured.take(4))
                    _MiniProduct(f: f, accent: data.accent),
                ],
              ),
              const SizedBox(height: 24),
              OutlinedButton(
                onPressed: () => onNavigate(SitePage.featured),
                child: const Text('View all products →'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MiniCat extends StatelessWidget {
  final CollectionItem c;
  final Color accent;
  const _MiniCat({required this.c, required this.accent});
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: accent.withValues(alpha: 0.12),
            child: Icon(c.icon, color: accent, size: 28),
          ),
          const SizedBox(height: 14),
          Text(
            c.name,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _MiniProduct extends StatelessWidget {
  final FeaturedItem f;
  final Color accent;
  const _MiniProduct({required this.f, required this.accent});
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 230,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 170,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.beige, Color(0xFFF6F0E6)],
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.goldSoft),
            ),
            child: Icon(f.icon, size: 50, color: accent.withValues(alpha: 0.6)),
          ),
          const SizedBox(height: 10),
          Text(
            f.name,
            style: const TextStyle(fontWeight: FontWeight.w700),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            f.detail,
            style: const TextStyle(color: AppColors.inkSoft, fontSize: 12.5),
          ),
          const SizedBox(height: 4),
          Text(
            f.price,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              color: AppColors.burgundy,
              fontSize: 15,
            ),
          ),
        ],
      ),
    );
  }
}
