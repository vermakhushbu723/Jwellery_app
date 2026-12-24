import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../site_model.dart';
import 'site_shared.dart';

/// Featured products page — all products, dynamic names/details/prices.
class SiteFeaturedPage extends StatelessWidget {
  final SiteData data;
  const SiteFeaturedPage({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    return SiteSection(
      eyebrow: 'Our catalogue',
      title: 'Featured Pieces',
      accent: data.accent,
      child: data.featured.isEmpty
          ? const Padding(
              padding: EdgeInsets.all(30),
              child: Text(
                'No products yet. Add products from the builder.',
                style: TextStyle(color: AppColors.inkSoft),
              ),
            )
          : Wrap(
              spacing: 20,
              runSpacing: 24,
              alignment: WrapAlignment.center,
              children: [
                for (final f in data.featured)
                  SizedBox(
                    width: 250,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 200,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [AppColors.beige, Color(0xFFF6F0E6)],
                            ),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.goldSoft),
                          ),
                          child: Icon(
                            f.icon,
                            size: 56,
                            color: data.accent.withValues(alpha: 0.6),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          f.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          f.detail,
                          style: const TextStyle(
                            color: AppColors.inkSoft,
                            fontSize: 12.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              f.price,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: AppColors.burgundy,
                                fontSize: 16,
                              ),
                            ),
                            Icon(
                              Icons.favorite_border,
                              color: data.accent,
                              size: 20,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: () =>
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Enquiry for ${f.name}'),
                                  ),
                                ),
                            child: const Text('Enquire'),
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
