import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../site_model.dart';

/// The distinct pages (routes) of the published website. Each navbar menu
/// item maps to one of these, and each has its own page file.
enum SitePage { home, collections, featured, about, gallery, offers, contact }

extension SitePageX on SitePage {
  String get label => switch (this) {
    SitePage.home => 'Home',
    SitePage.collections => 'Collections',
    SitePage.featured => 'Featured',
    SitePage.about => 'About',
    SitePage.gallery => 'Gallery',
    SitePage.offers => 'Offers',
    SitePage.contact => 'Contact',
  };
}

/// Top offer strip.
class SiteAnnouncementBar extends StatelessWidget {
  final SiteData data;
  const SiteAnnouncementBar(this.data, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.burgundyDark,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      child: Text(
        data.announcement,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12.5,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

/// Site navigation bar — each menu item routes to a separate page.
class SiteNavBar extends StatelessWidget {
  final SiteData data;
  final SitePage current;
  final ValueChanged<SitePage> onNavigate;
  const SiteNavBar({
    super.key,
    required this.data,
    required this.current,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 1000;
    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(horizontal: narrow ? 16 : 40, vertical: 16),
      child: Row(
        children: [
          InkWell(
            onTap: () => onNavigate(SitePage.home),
            child: Row(
              children: [
                Icon(Icons.diamond_rounded, color: data.accent, size: 26),
                const SizedBox(width: 10),
                Text(
                  data.businessName,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.burgundy,
                    fontFamily: 'serif',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          if (!narrow) ...[
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                reverse: true,
                child: Row(
                  children: [
                    for (final p in SitePage.values)
                      _NavLink(
                        label: p.label,
                        active: p == current,
                        accent: data.accent,
                        onTap: () => onNavigate(p),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            ElevatedButton.icon(
              onPressed: () => onNavigate(SitePage.contact),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.burgundy,
                foregroundColor: Colors.white,
              ),
              icon: const Icon(Icons.chat, size: 16),
              label: const Text('Enquire'),
            ),
          ] else ...[
            const Spacer(),
            PopupMenuButton<SitePage>(
              icon: const Icon(Icons.menu, color: AppColors.burgundy),
              onSelected: onNavigate,
              itemBuilder: (_) => [
                for (final p in SitePage.values)
                  PopupMenuItem(value: p, child: Text(p.label)),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _NavLink extends StatelessWidget {
  final String label;
  final bool active;
  final Color accent;
  final VoidCallback onTap;
  const _NavLink({
    required this.label,
    required this.active,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: TextButton(
        onPressed: onTap,
        style: TextButton.styleFrom(
          foregroundColor: active ? AppColors.burgundy : AppColors.ink,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontWeight: active ? FontWeight.w800 : FontWeight.w600,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 3),
            Container(
              height: 2,
              width: 18,
              color: active ? accent : Colors.transparent,
            ),
          ],
        ),
      ),
    );
  }
}

/// Standard section wrapper with eyebrow + title.
class SiteSection extends StatelessWidget {
  final String eyebrow;
  final String title;
  final Color accent;
  final Widget child;
  final Color bg;
  const SiteSection({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.accent,
    required this.child,
    this.bg = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: bg,
      padding: const EdgeInsets.symmetric(vertical: 54, horizontal: 24),
      child: Column(
        children: [
          Text(
            eyebrow.toUpperCase(),
            style: TextStyle(
              color: accent,
              letterSpacing: 3,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
              fontFamily: 'serif',
            ),
          ),
          const SizedBox(height: 30),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: child,
          ),
        ],
      ),
    );
  }
}

/// Shared footer.
class SiteFooter extends StatelessWidget {
  final SiteData data;
  const SiteFooter(this.data, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.burgundyDark,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 32),
      child: Column(
        children: [
          Wrap(
            spacing: 60,
            runSpacing: 24,
            alignment: WrapAlignment.center,
            children: [
              SizedBox(
                width: 260,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.diamond_rounded,
                          color: data.accent,
                          size: 24,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            data.businessName,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 18,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Timeless handcrafted jewellery with certified purity and transparent pricing.',
                      style: TextStyle(color: Colors.white70, height: 1.6),
                    ),
                  ],
                ),
              ),
              _col('Shop', const ['Gold', 'Diamond', 'Silver', 'Bridal']),
              _col('Company', const [
                'About Us',
                'Contact',
                'Offers',
                'Store Locator',
              ]),
              _col('Policies', const [
                'Buy-back',
                'Hallmarking',
                'Privacy',
                'Terms',
              ]),
            ],
          ),
          const SizedBox(height: 26),
          const Divider(color: Colors.white24),
          const SizedBox(height: 14),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 16,
            runSpacing: 10,
            children: [
              Text(
                '© 2026 ${data.businessName}. All rights reserved.',
                style: const TextStyle(color: Colors.white54, fontSize: 12.5),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.facebook, color: Colors.white70, size: 20),
                  SizedBox(width: 14),
                  Icon(
                    Icons.camera_alt_rounded,
                    color: Colors.white70,
                    size: 20,
                  ),
                  SizedBox(width: 14),
                  Icon(
                    Icons.play_circle_fill_rounded,
                    color: Colors.white70,
                    size: 20,
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Built with Jewel Platform Website Builder',
            style: TextStyle(color: Colors.white38, fontSize: 11.5),
          ),
        ],
      ),
    );
  }

  Widget _col(String title, List<String> items) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w700,
          fontSize: 14,
        ),
      ),
      const SizedBox(height: 12),
      for (final i in items)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            i,
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
        ),
    ],
  );
}
