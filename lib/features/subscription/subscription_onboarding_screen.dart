import 'package:flutter/material.dart';

import '../../core/widgets/api_view.dart';
import '../../core/widgets/form_dialog.dart';
import '../../data/api_client.dart';
import '../../data/plan_store.dart';
import '../../data/session_store.dart';
import '../../shell/app_shell.dart';
import '../../theme/app_colors.dart';

/// Choose a plan, fill in the business details, then the workspace opens.
class SubscriptionOnboardingScreen extends StatefulWidget {
  /// Index of the plan to pre-select (e.g. the one tapped on the landing page).
  final int initialPlan;
  const SubscriptionOnboardingScreen({super.key, this.initialPlan = 1});

  @override
  State<SubscriptionOnboardingScreen> createState() =>
      _SubscriptionOnboardingScreenState();
}

class _SubscriptionOnboardingScreenState
    extends State<SubscriptionOnboardingScreen> {
  late int _selected = widget.initialPlan;

  final _store = PlanStore.instance;

  @override
  void initState() {
    super.initState();
    _store.load();
  }

  Future<void> _subscribe(SubPlan plan) async {
    final registered = await showFormDialog(
      context,
      title: 'Create your vendor account',
      note: '${plan.name} plan · ${plan.price}${plan.period}',
      fields: const [
        FormFieldSpec.text('businessName', 'Business name'),
        FormFieldSpec.text('ownerName', 'Owner name'),
        FormFieldSpec.mobile('mobile', 'Mobile number (your login)'),
        FormFieldSpec.password('password', 'Password'),
        FormFieldSpec.pick('type', 'Business type', {
          'retailer': 'Retailer',
          'wholesaler': 'Wholesaler',
          'individual': 'Individual',
        }),
        FormFieldSpec.text('city', 'City'),
        FormFieldSpec.text('state', 'State'),
      ],
      submitLabel: 'Create account',
      onSubmit: (v) async => SessionStore.vendor.save(
        await api.post('/auth/vendor/register', {'planId': plan.id, ...v}),
      ),
    );
    if (!registered || !mounted) return;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        icon: const Icon(
          Icons.verified_rounded,
          color: AppColors.darkGreen,
          size: 40,
        ),
        title: const Text('Subscription activated'),
        content: Text(
          'Your "${plan.name}" plan (${plan.price}${plan.period}) is now active '
          'and your workspace is ready. Online payment is not available yet, '
          'so our team will contact you for the payment.',
        ),
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.burgundy),
            onPressed: () {
              Navigator.of(ctx).pop();
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (_) => const AppShell(area: AppArea.vendor),
                ),
              );
            },
            child: const Text('Enter Vendor Workspace'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _store,
    builder: (context, _) => _content(context),
  );

  Widget _content(BuildContext context) {
    final plans = _store.plans;
    if (plans.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Choose your subscription')),
        body: _store.error == null
            ? const Center(child: CircularProgressIndicator())
            : ErrorRetry(message: _store.error!, onRetry: _store.load),
      );
    }
    final selected = plans[_selected.clamp(0, plans.length - 1)];
    final w = MediaQuery.sizeOf(context).width;
    final cols = w >= 1000
        ? 3
        : w >= 680
        ? 2
        : 1;

    return Scaffold(
      backgroundColor: AppColors.ivory,
      appBar: AppBar(
        backgroundColor: AppColors.burgundy,
        foregroundColor: Colors.white,
        title: const Text('Choose your subscription'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 4),
                const Text(
                  'Become a Vendor',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.burgundy,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Pick a plan to unlock your billing, catalogue, marketplace and website tools. '
                  'You can upgrade or downgrade anytime.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.inkSoft, fontSize: 14),
                ),
                const SizedBox(height: 26),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: plans.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: cols,
                    crossAxisSpacing: 18,
                    mainAxisSpacing: 18,
                    childAspectRatio: cols == 1 ? 1.5 : 0.72,
                  ),
                  itemBuilder: (context, i) {
                    final p = plans[i];
                    final sel = p == selected;
                    return _PlanCard(
                      plan: p,
                      selected: sel,
                      onTap: () => setState(() => _selected = i),
                    );
                  },
                ),
                const SizedBox(height: 26),
                Center(
                  child: SizedBox(
                    width: 320,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.burgundy,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      onPressed: () => _subscribe(selected),
                      child: Text(
                        'Subscribe to ${selected.name} ${selected.price}',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                const Center(
                  child: Text(
                    'Cancel anytime',
                    style: TextStyle(color: AppColors.inkSoft, fontSize: 12),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  final SubPlan plan;
  final bool selected;
  final VoidCallback onTap;
  const _PlanCard({
    required this.plan,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? AppColors.burgundy : AppColors.line,
              width: selected ? 2 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      plan.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.ink,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (plan.popular)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.gold,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'POPULAR',
                        style: TextStyle(
                          color: AppColors.burgundyDark,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    plan.price,
                    style: const TextStyle(
                      color: AppColors.burgundy,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    plan.period,
                    style: const TextStyle(
                      color: AppColors.inkSoft,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                plan.tagline,
                style: const TextStyle(
                  color: AppColors.inkSoft,
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
              const Divider(height: 22, color: AppColors.line),
              ...plan.features.map(
                (f) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.darkGreen,
                        size: 17,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          f,
                          style: const TextStyle(
                            color: AppColors.ink,
                            fontSize: 12.5,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 4),
              if (selected)
                const Row(
                  children: [
                    Icon(
                      Icons.radio_button_checked,
                      color: AppColors.burgundy,
                      size: 18,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Selected',
                      style: TextStyle(
                        color: AppColors.burgundy,
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ],
                )
              else
                const Row(
                  children: [
                    Icon(
                      Icons.radio_button_unchecked,
                      color: AppColors.inkSoft,
                      size: 18,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Select plan',
                      style: TextStyle(color: AppColors.inkSoft, fontSize: 13),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
