import 'package:flutter/material.dart';

import '../../core/status.dart';
import '../../core/widgets/api_view.dart';
import '../../core/widgets/feature_page.dart';
import '../../core/widgets/stat_card.dart';
import '../../data/api_client.dart';
import '../../theme/app_colors.dart';

/// Vendor Network, Connections & Permissions (PRD §4).
class VendorNetworkScreen extends StatelessWidget {
  const VendorNetworkScreen({super.key});

  Map<String, VoidCallback> _actions(ApiViewState page, Json c) {
    final path = '/vendor/network/${c['id']}';
    VoidCallback change(Json body, String done) =>
        () => page.run(() => api.patch(path, body), done: done);
    VoidCallback remove(String done) =>
        () => page.run(() => api.delete(path), done: done);
    final share = c['myShare'];
    return switch (c['status']) {
      'pending' when c['outgoing'] => {
        'Withdraw request': remove('Request withdrawn.'),
      },
      'pending' => {
        'Accept': change({'action': 'accept'}, 'Connected.'),
        'Reject': change({'action': 'reject'}, 'Request rejected.'),
        'Block': change({'action': 'block'}, 'Vendor blocked.'),
      },
      'accepted' => {
        share['catalogue'] ? 'Stop sharing catalogue' : 'Share my catalogue':
            change({'shareCatalogue': !share['catalogue']}, 'Sharing updated.'),
        share['stock'] ? 'Hide my stock count' : 'Show my stock count': change({
          'shareStock': !share['stock'],
        }, 'Sharing updated.'),
        'Remove connection': remove('Connection removed.'),
        'Block': change({'action': 'block'}, 'Vendor blocked.'),
      },
      _ => {'Unblock': remove('Vendor unblocked.')},
    };
  }

  Future<void> _find(BuildContext context, ApiViewState page) async {
    await showDialog<void>(
      context: context,
      builder: (_) => const _FindVendorsDialog(),
    );
    if (page.mounted) await page.reload();
  }

  @override
  Widget build(BuildContext context) {
    return ApiView(
      path: '/vendor/network',
      builder: (context, data, page) {
        final items = data['items'] as List;
        final stats = data['stats'];
        return FeaturePage(
          title: 'Vendor Network',
          subtitle:
              'Connect with wholesalers & retailers; share stock by permission.',
          icon: Icons.hub_rounded,
          primaryAction: 'Find Vendors',
          onPrimary: () => _find(context, page),
          stats: [
            StatCard(
              label: 'Connections',
              value: '${stats['connections']}',
              icon: Icons.link_rounded,
              accent: AppColors.darkGreen,
            ),
            StatCard(
              label: 'Pending Requests',
              value: '${stats['pending']}',
              icon: Icons.mark_email_unread_rounded,
              accent: AppColors.amber,
            ),
            StatCard(
              label: 'Shared Catalogues',
              value: '${stats['sharedCatalogues']}',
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
          body: RecordList(
            title: 'Connections',
            emptyText: 'No connections yet. Find vendors to connect with.',
            rows: [
              for (final c in items)
                RecordRow(
                  c['vendor']['businessName'],
                  '${statusLabel(c['vendor']['type'])} · ${c['vendor']['city']}, ${c['vendor']['state']}${c['note'] == null ? '' : '\n“${c['note']}”'}',
                  icon: Icons.storefront,
                  status: StatusPill(
                    c['status'] == 'accepted'
                        ? 'Connected'
                        : c['status'] == 'pending'
                        ? (c['outgoing'] ? 'Request sent' : 'New request')
                        : 'Blocked',
                    statusColor(c['status']),
                  ),
                  actions: _actions(page, c),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _FindVendorsDialog extends StatefulWidget {
  const _FindVendorsDialog();

  @override
  State<_FindVendorsDialog> createState() => _FindVendorsDialogState();
}

class _FindVendorsDialogState extends State<_FindVendorsDialog> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Find vendors'),
      content: SizedBox(
        width: 480,
        height: 440,
        child: Column(
          children: [
            TextField(
              decoration: const InputDecoration(
                hintText: 'Name, ID, city or type — press Enter',
                prefixIcon: Icon(Icons.search_rounded),
              ),
              onSubmitted: (q) => setState(() => _query = q.trim()),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ApiView(
                path:
                    '/vendor/network/search?q=${Uri.encodeQueryComponent(_query)}',
                builder: (context, data, page) => SingleChildScrollView(
                  child: RecordList(
                    title: 'Verified vendors',
                    emptyText: 'No new vendors found.',
                    rows: [
                      for (final v in data['items'] as List)
                        RecordRow(
                          v['businessName'],
                          '${v['code']} · ${statusLabel(v['type'])} · ${v['city']}',
                          icon: Icons.storefront,
                          actions: {
                            'Send request': () => page.run(
                              () => api.post('/vendor/network', {
                                'vendorId': v['id'],
                              }),
                              done: 'Request sent.',
                            ),
                          },
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Done'),
        ),
      ],
    );
  }
}
