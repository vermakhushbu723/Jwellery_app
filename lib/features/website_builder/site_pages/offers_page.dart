import 'package:flutter/material.dart';

import '../../../theme/app_colors.dart';
import '../site_model.dart';
import 'site_shared.dart';

/// Offers page — promotional banner plus testimonials.
class SiteOffersPage extends StatelessWidget {
  final SiteData data;
  final ValueChanged<SitePage> onNavigate;
  const SiteOffersPage({
    super.key,
    required this.data,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          margin: const EdgeInsets.fromLTRB(24, 40, 24, 10),
          padding: const EdgeInsets.symmetric(vertical: 50, horizontal: 24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.darkGreen, Color(0xFF34524A)],
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              Text(
                'LIMITED PERIOD OFFER',
                style: TextStyle(
                  color: data.accent,
                  letterSpacing: 3,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                data.offerTitle,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  fontFamily: 'serif',
                ),
              ),
              const SizedBox(height: 10),
              Text(
                data.offerSub,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 22),
              ElevatedButton(
                onPressed: () => onNavigate(SitePage.contact),
                style: ElevatedButton.styleFrom(
                  backgroundColor: data.accent,
                  foregroundColor: AppColors.burgundyDark,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                    vertical: 16,
                  ),
                ),
                child: const Text(
                  'Claim Offer',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
        if (data.testimonials.isNotEmpty)
          SiteSection(
            eyebrow: 'What customers say',
            title: 'Loved by Thousands',
            accent: data.accent,
            bg: AppColors.ivory,
            child: Wrap(
              spacing: 20,
              runSpacing: 20,
              alignment: WrapAlignment.center,
              children: [
                for (final t in data.testimonials)
                  Container(
                    width: 300,
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.line),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: List.generate(
                            5,
                            (_) => Icon(
                              Icons.star_rounded,
                              color: data.accent,
                              size: 18,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '“${t.text}”',
                          style: const TextStyle(
                            height: 1.5,
                            color: AppColors.ink,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          '— ${t.name}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.burgundy,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
