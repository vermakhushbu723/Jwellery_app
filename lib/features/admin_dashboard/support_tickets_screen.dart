import 'package:flutter/material.dart';

import '../../core/widgets/feature_page.dart';
import '../../core/widgets/stat_card.dart';
import '../../theme/app_colors.dart';

/// Support Tickets — admin view (PRD §16).
class SupportTicketsScreen extends StatelessWidget {
  const SupportTicketsScreen({super.key});

  static const _tickets = [
    ('TKT-201', 'Invoice print alignment issue', 'Open', AppColors.amber),
    (
      'TKT-202',
      'Unable to add staff account',
      'In Progress',
      AppColors.burgundy,
    ),
    ('TKT-203', 'Domain renewal query', 'Resolved', AppColors.darkGreen),
  ];

  @override
  Widget build(BuildContext context) {
    return FeaturePage(
      title: 'Support Tickets',
      subtitle: 'Vendor support requests and resolution tracking.',
      icon: Icons.support_agent_rounded,
      capabilities: const [
        'Raise, assign and track support tickets',
        'Status lifecycle: Open, In Progress, Resolved, Closed',
        'Restricted access to sensitive document and payment data',
      ],
      body: Panel(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            for (final t in _tickets)
              ListTile(
                leading: const Icon(
                  Icons.confirmation_number_rounded,
                  color: AppColors.burgundy,
                ),
                title: Text(
                  t.$2,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(t.$1),
                trailing: StatusPill(t.$3, t.$4),
              ),
          ],
        ),
      ),
    );
  }
}
