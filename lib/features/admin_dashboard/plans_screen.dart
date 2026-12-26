import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/status.dart';
import '../../core/widgets/api_view.dart';
import '../../core/widgets/feature_page.dart';
import '../../core/widgets/form_dialog.dart';
import '../../core/widgets/stat_card.dart';
import '../../data/api_client.dart';
import '../../theme/app_colors.dart';

/// Subscription Plan Management — admin view (PRD §3, §16).
class PlansScreen extends StatelessWidget {
  const PlansScreen({super.key});

  static List<FormFieldSpec> _fields([Json? p]) => [
    FormFieldSpec.text('name', 'Name', initial: p?['name']),
    FormFieldSpec.pick('kind', 'Shown on', const {
      'onboarding': 'Pricing page (sign-up)',
      'duration': 'Vendor subscription page (renewal)',
    }, initial: p?['kind']),
    FormFieldSpec.number(
      'price',
      'Price (₹)',
      initial: p == null ? null : numText(p['price']),
    ),
    FormFieldSpec.number(
      'months',
      'Months (0 = lifetime)',
      initial: '${p?['months'] ?? 1}',
      integer: true,
    ),
    FormFieldSpec.text(
      'tagline',
      'Tagline',
      initial: p?['tagline'],
      required: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return ApiView(
      path: '/admin/plans',
      builder: (context, data, page) {
        final items = data['items'] as List;
        return FeaturePage(
          title: 'Subscription Plans',
          subtitle: 'Create plans, coupons, trials, renewals and entitlements.',
          icon: Icons.sell_rounded,
          accent: AppColors.gold,
          primaryAction: 'Create Plan',
          onPrimary: () => page.form(
            title: 'Create plan',
            fields: _fields(),
            onSubmit: (v) => api.post('/admin/plans', v),
            done: 'Plan created.',
          ),
          capabilities: const [
            'Create/edit/disable plans and set promotional pricing',
            'Configure prices, taxes, feature limits, validity, trials, renewals',
            'Plan-wise controls: users, stock, invoices, branches, storage, reports',
            'Coupons, trials and renewal rules',
            'View active and expired subscriptions',
            'Define lifetime-plan inclusions and exclusions',
          ],
          body: Column(
            children: [
              RecordList(
                title: 'Payments to Confirm',
                accent: AppColors.gold,
                emptyText: 'No pending payments.',
                rows: [
                  for (final s in data['pendingPayments'] as List)
                    RecordRow(
                      s['vendor']?['businessName'] ?? '',
                      '${s['planName']} plan · since ${(s['startsAt'] as String).asDate}',
                      icon: Icons.payments_rounded,
                      amount: Fmt.money(s['amount']),
                      status: statusPill('pending'),
                      actions: {
                        'Confirm payment received': () => page.run(
                          () => api.post(
                            '/admin/plans/payments/${s['id']}/confirm',
                          ),
                          done: 'Payment confirmed.',
                        ),
                      },
                    ),
                ],
              ),
              const SizedBox(height: 20),
              RecordList(
                title: 'Plans',
                accent: AppColors.gold,
                rows: [
                  for (final p in items)
                    RecordRow(
                      p['name'],
                      '${p['kind'] == 'onboarding' ? 'Sign-up plan' : 'Renewal plan'} · ${p['months'] == 0 ? 'Lifetime' : '${p['months']} month(s)'} · ${p['subscribers']} subscribers',
                      icon: Icons.card_membership_rounded,
                      amount: Fmt.money(p['price']),
                      status: StatusPill(
                        p['active'] ? 'Live' : 'Disabled',
                        p['active'] ? AppColors.darkGreen : AppColors.inkSoft,
                      ),
                      actions: {
                        'Edit': () => page.form(
                          title: 'Edit ${p['name']}',
                          note: 'Current subscribers keep the price they paid.',
                          fields: _fields(p),
                          onSubmit: (v) =>
                              api.patch('/admin/plans/${p['id']}', v),
                          done: 'Plan updated.',
                        ),
                        p['active'] ? 'Disable' : 'Enable': () => page.run(
                          () => api.patch('/admin/plans/${p['id']}', {
                            'active': !p['active'],
                          }),
                          done: 'Plan updated.',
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
