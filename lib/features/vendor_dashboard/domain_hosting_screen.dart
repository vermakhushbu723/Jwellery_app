import 'package:flutter/material.dart';

import '../../core/widgets/feature_page.dart';

/// Domain, Hosting & Digital Services (PRD §14.2).
class DomainHostingScreen extends StatelessWidget {
  const DomainHostingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FeaturePage(
      title: 'Domain & Hosting',
      subtitle: 'Buy domains, hosting, SSL and other digital services.',
      icon: Icons.dns_rounded,
      primaryAction: 'Search Domain',
      capabilities: [
        'Search, register, renew and manage DNS via approved registrar',
        'Hosting plans: storage/bandwidth, backups, SSL, renewal reminders',
        'Transparent provider, plan, renewal date, price, taxes & support',
        'Website deployment, migration and technical support (paid)',
        'Integration catalogue for other third-party services',
        'Secure records: orders, provisioning, credentials handover, renewals',
      ],
      body: const DemoList(
        title: 'Your Services',
        rows: [
          DemoRow(
            'shreegoldpalace.in',
            'Domain · renews 12 Jun 2027',
            'Active',
            icon: Icons.language_rounded,
          ),
          DemoRow(
            'Business Hosting (10 GB)',
            'Hosting · renews 12 Jun 2027',
            'Active',
            icon: Icons.dns_rounded,
          ),
          DemoRow(
            'SSL Certificate',
            'Security · auto-renew',
            'Active',
            icon: Icons.lock_rounded,
          ),
          DemoRow(
            'Business Email (5 users)',
            'Email · renews 01 Jan 2027',
            'Renew soon',
            icon: Icons.email_rounded,
          ),
        ],
      ),
    );
  }
}
