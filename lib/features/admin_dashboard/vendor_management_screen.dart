import 'package:flutter/material.dart';

import '../../core/widgets/feature_page.dart';
import '../../core/widgets/stat_card.dart';
import '../../data/mock_data.dart';
import '../../data/models.dart';
import '../../theme/app_colors.dart';

/// Vendor Management — admin view (PRD §16).
class VendorManagementScreen extends StatelessWidget {
  const VendorManagementScreen({super.key});

  (String, Color) _kyc(KycStatus s) => switch (s) {
    KycStatus.approved => ('Approved', AppColors.darkGreen),
    KycStatus.pending => ('Pending', AppColors.amber),
    KycStatus.moreInfo => ('More Info', AppColors.amber),
    KycStatus.rejected => ('Rejected', AppColors.mutedRed),
  };

  @override
  Widget build(BuildContext context) {
    return FeaturePage(
      title: 'Vendor Management',
      subtitle: 'All registered vendors, their type, plan and status.',
      icon: Icons.store_mall_directory_rounded,
      capabilities: const [
        'View total, verified, pending, rejected vendors',
        'Manage vendor categories and marketplace settings',
        'Product moderation and complaints handling',
        'Activate/suspend accounts with audit trail',
      ],
      body: Panel(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            for (final v in MockData.vendors)
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.beige,
                  child: Icon(Icons.storefront, color: AppColors.burgundy),
                ),
                title: Text(
                  v.businessName,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  '${v.id} · ${v.type.name} · ${v.city} · ${v.plan} plan',
                ),
                trailing: StatusPill(_kyc(v.kyc).$1, _kyc(v.kyc).$2),
              ),
          ],
        ),
      ),
    );
  }
}
