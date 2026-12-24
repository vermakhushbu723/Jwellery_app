import 'package:flutter/material.dart';

import '../../core/widgets/feature_page.dart';
import '../../core/widgets/stat_card.dart';
import '../../data/mock_data.dart';
import '../../data/models.dart';
import '../../theme/app_colors.dart';

/// Vendor Network, Connections & Permissions (PRD §4).
class VendorNetworkScreen extends StatelessWidget {
  const VendorNetworkScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FeaturePage(
      title: 'Vendor Network',
      subtitle:
          'Connect with wholesalers & retailers; share stock by permission.',
      icon: Icons.hub_rounded,
      primaryAction: 'Find Vendors',
      stats: const [
        StatCard(
          label: 'Connections',
          value: '24',
          icon: Icons.link_rounded,
          accent: AppColors.darkGreen,
        ),
        StatCard(
          label: 'Pending Requests',
          value: '3',
          icon: Icons.mark_email_unread_rounded,
          accent: AppColors.amber,
        ),
        StatCard(
          label: 'Shared Catalogues',
          value: '11',
          icon: Icons.folder_shared_rounded,
        ),
      ],
      capabilities: const [
        'Search vendors by name, ID, location, category or business type',
        'Send connection request with optional note',
        'Accept, Reject or Block requests',
        'Choose what to share: catalogue, stock, indicative/wholesale price, MOQ',
        'Remove connection or revoke stock visibility anytime',
        'Private stock never visible without connection + permission',
      ],
      body: Panel(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            for (final v in MockData.vendors.where(
              (v) => v.kyc == KycStatus.approved,
            ))
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: AppColors.beige,
                  child: Icon(Icons.storefront, color: AppColors.burgundy),
                ),
                title: Text(
                  v.businessName,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text('${v.type.name} · ${v.city}, ${v.state}'),
                trailing: OutlinedButton(
                  onPressed: () {},
                  child: const Text('Connected'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
