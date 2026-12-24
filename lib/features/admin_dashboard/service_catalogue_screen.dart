import 'package:flutter/material.dart';

import '../../core/widgets/feature_page.dart';

/// Website/Domain/Hosting Service Catalogue — admin view (PRD §14, §16).
class ServiceCatalogueScreen extends StatelessWidget {
  const ServiceCatalogueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FeaturePage(
      title: 'Service Catalogue',
      subtitle: 'Website, domain, hosting orders, renewals and provisioning.',
      icon: Icons.inventory_rounded,
      capabilities: [
        'Manage website/domain/hosting service catalogue',
        'Orders, renewals and provisioning status',
        'Transparent provider, plan, price, taxes and support responsibility',
        'Secure credentials handover records',
        'Third-party integration catalogue (subject to provider availability)',
      ],
      body: const DemoList(
        title: 'Service Orders',
        rows: [
          DemoRow(
            'Domain + Hosting Combo',
            'Shree Gold Palace · ₹4,999/yr',
            'Provisioned',
            icon: Icons.dns_rounded,
          ),
          DemoRow(
            'Website Builder Pro',
            'Meena Jewellers · ₹2,499/yr',
            'Active',
            icon: Icons.language_rounded,
          ),
          DemoRow(
            'Business Email (5)',
            'Kalyan Silver House · ₹1,499/yr',
            'Provisioning',
            icon: Icons.email_rounded,
          ),
          DemoRow(
            'SSL Certificate',
            'Anmol Designs · ₹899/yr',
            'Renew soon',
            icon: Icons.lock_rounded,
          ),
        ],
      ),
    );
  }
}
