import 'package:flutter/material.dart';

import '../../core/widgets/feature_page.dart';
import '../../core/widgets/stat_card.dart';
import '../../theme/app_colors.dart';

/// Business Profile, KYC & Verification — vendor view (PRD §2).
class BusinessProfileScreen extends StatelessWidget {
  const BusinessProfileScreen({super.key});

  static const _docs = [
    ('Mobile (OTP verified)', true),
    ('Aadhaar document', true),
    ('PAN card', true),
    ('Shop photograph & video', true),
    ('GSTIN & tax details', true),
    ('BIS licence (if applicable)', false),
    ('Bank/settlement details', true),
  ];

  @override
  Widget build(BuildContext context) {
    return FeaturePage(
      title: 'Business Profile & KYC',
      subtitle: 'Your verification status and uploaded documents.',
      icon: Icons.verified_user_rounded,
      accent: AppColors.darkGreen,
      stats: const [
        StatCard(
          label: 'KYC Status',
          value: 'Approved',
          icon: Icons.check_circle_rounded,
          accent: AppColors.darkGreen,
        ),
        StatCard(
          label: 'Business Type',
          value: 'Wholesaler',
          icon: Icons.storefront_rounded,
        ),
        StatCard(
          label: 'Vendor ID',
          value: 'VN-1001',
          icon: Icons.tag_rounded,
          accent: AppColors.burgundy,
        ),
      ],
      capabilities: const [
        'Mobile OTP verification; optional alternate mobile',
        'Business name, owner, email, type, address, city, state, PIN, GPS',
        'Documents encrypted, private and access-controlled',
        'Admin review: Pending, Approved, Rejected, More Info Required',
        'Consent, audit logs and retention/deletion rules',
      ],
      body: Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionHeader('Document Checklist'),
            for (final d in _docs)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 7),
                child: Row(
                  children: [
                    Icon(
                      d.$2 ? Icons.check_circle : Icons.radio_button_unchecked,
                      color: d.$2 ? AppColors.darkGreen : AppColors.inkSoft,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text(d.$1)),
                    const Icon(
                      Icons.lock_outline,
                      size: 14,
                      color: AppColors.inkSoft,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
