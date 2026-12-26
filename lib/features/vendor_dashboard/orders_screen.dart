import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/status.dart';
import '../../core/widgets/api_view.dart';
import '../../core/widgets/feature_page.dart';
import '../../core/widgets/form_dialog.dart';
import '../../data/api_client.dart';
import '../../shell/shell_scope.dart';

/// Vendor-to-vendor Orders & Fulfilment (PRD §4.2).
class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  Map<String, VoidCallback> _actions(ApiViewState page, Json o) {
    final path = '/vendor/orders/${o['id']}';
    return {
      for (final s in o['next'] as List)
        if (s != 'partiallyFulfilled')
          _verbs[s] ?? s: () => page.run(
            () => api.patch('$path/status', {'status': s}),
            done: 'Order ${statusLabel(s).toLowerCase()}.',
          )
        else if (o['qty'] > 1)
          'Accept partly': () => page.form(
            title: 'Accept part of the order',
            note: '${o['qty']} requested.',
            fields: const [
              FormFieldSpec.number(
                'qty',
                'Quantity you can supply',
                integer: true,
              ),
            ],
            onSubmit: (v) => api.patch('$path/status', {'status': s, ...v}),
            done: 'Order partly accepted.',
          ),
      if (!o['disputed'] &&
          const ['dispatched', 'delivered'].contains(o['status']))
        'Raise dispute': () => page.form(
          title: 'Raise a dispute',
          fields: const [
            FormFieldSpec.text('note', 'What went wrong?', lines: 3),
          ],
          onSubmit: (v) => api.post('$path/dispute', v),
          done: 'Dispute raised.',
        ),
    };
  }

  static const _verbs = {
    'accepted': 'Accept',
    'rejected': 'Reject',
    'ready': 'Mark ready',
    'dispatched': 'Mark dispatched',
    'delivered': 'Mark delivered',
    'cancelled': 'Cancel order',
  };

  @override
  Widget build(BuildContext context) {
    return ApiView(
      path: '/vendor/orders',
      builder: (context, data, page) {
        final items = data['items'] as List;
        return FeaturePage(
          title: 'Orders & Fulfilment',
          subtitle:
              'Incoming and outgoing vendor orders with stock reservation.',
          icon: Icons.shopping_cart_checkout_rounded,
          primaryAction: 'Create Order',
          onPrimary: () => ShellScope.open(context, 'Marketplace'),
          capabilities: const [
            'Enquiry, add to order, instant order request & confirmation',
            'Accept, Reject, Partially Fulfil, Ready, Dispatched, Delivered, Cancel',
            'Order history, invoice, payment status, delivery details',
            'Dispute/return notes',
            'Overselling prevented via stock reservation & atomic updates',
          ],
          body: Column(
            children: [
              RecordList(
                title: 'Vendor Orders',
                emptyText: 'No vendor orders yet.',
                rows: [
                  for (final o in items)
                    RecordRow(
                      '${o['code']} · ${o['item']} ×${o['qty']}',
                      '${o['incoming'] ? 'From' : 'To'} ${o['counterpart']} · ${(o['date'] as String).asDate}${o['disputed'] ? '\nDispute: ${o['disputeNote']}' : ''}',
                      icon: Icons.local_shipping_rounded,
                      amount: Fmt.money(o['value']),
                      status: statusPill(
                        o['disputed'] ? 'disputed' : o['status'],
                      ),
                      actions: _actions(page, o),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              RecordList(
                title: 'Online Shop Orders',
                emptyText: 'No online orders yet.',
                rows: [
                  for (final l in data['shopItems'] as List)
                    RecordRow(
                      '${l['code']} · ${l['name']} ×${l['qty']}',
                      '${l['customer']['name']} · ${l['customer']['mobile']}\n${l['customer']['address']}, ${l['customer']['pin']} · ${l['paymentMethod']} (${l['paymentStatus']})',
                      icon: Icons.shopping_bag_rounded,
                      amount: Fmt.money(l['value']),
                      status: statusPill(l['status']),
                      actions: {
                        for (final s in l['next'] as List)
                          'Mark ${statusLabel(s).toLowerCase()}': () => page.run(
                            () => api.patch(
                              '/vendor/orders/shop/${l['orderId']}/lines/${l['id']}',
                              {'status': s},
                            ),
                            done: 'Order marked $s.',
                          ),
                      },
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
