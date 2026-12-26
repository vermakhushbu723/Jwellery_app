import 'package:flutter/material.dart';

import '../../core/status.dart';
import '../../core/widgets/api_view.dart';
import '../../core/widgets/feature_page.dart';
import '../../data/api_client.dart';

/// Support Tickets — admin view (PRD §16).
class SupportTicketsScreen extends StatelessWidget {
  const SupportTicketsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ApiView(
      path: '/admin/tickets',
      builder: (context, data, page) {
        final items = data['items'] as List;
        return FeaturePage(
          title: 'Support Tickets',
          subtitle: 'Vendor support requests and resolution tracking.',
          icon: Icons.support_agent_rounded,
          capabilities: const [
            'Raise, assign and track support tickets',
            'Status lifecycle: Open, In Progress, Resolved, Closed',
            'Restricted access to sensitive document and payment data',
          ],
          body: RecordList(
            title: 'Tickets',
            emptyText: 'No tickets yet.',
            rows: [
              for (final t in items)
                RecordRow(
                  t['subject'],
                  [
                    '${t['code']} · ${t['vendor']?['businessName']}',
                    if (t['message'] != '') t['message'],
                  ].join('\n'),
                  icon: Icons.confirmation_number_rounded,
                  status: statusPill(t['status']),
                  actions: {
                    for (final s in data['statuses'] as List)
                      if (s != t['status'])
                        'Mark ${(s as String).toLowerCase()}': () => page.run(
                          () => api.patch('/admin/tickets/${t['id']}/status', {
                            'status': s,
                          }),
                          done: 'Ticket updated.',
                        ),
                  },
                ),
            ],
          ),
        );
      },
    );
  }
}
