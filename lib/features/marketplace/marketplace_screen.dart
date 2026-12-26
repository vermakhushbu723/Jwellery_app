import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/widgets/api_view.dart';
import '../../core/widgets/form_dialog.dart';
import '../../core/widgets/stat_card.dart';
import '../../data/api_client.dart';
import '../../theme/app_colors.dart';

/// Marketplace & Product Catalogue — white product cards, subtle gold accents.
class MarketplaceScreen extends StatefulWidget {
  const MarketplaceScreen({super.key});

  @override
  State<MarketplaceScreen> createState() => _MarketplaceScreenState();
}

class _MarketplaceScreenState extends State<MarketplaceScreen> {
  String _category = 'All';

  @override
  Widget build(BuildContext context) =>
      ApiView(path: '/vendor/marketplace', builder: _page);

  Widget _page(BuildContext context, Json data, ApiViewState page) {
    final items = data['items'] as List;
    final categories = {'All', for (final p in items) p['category'] as String};
    final filtered = [
      for (final p in items)
        if (_category == 'All' || p['category'] == _category) p as Json,
    ];
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader('Connected Vendor Catalogue'),
          const Text(
            'Live stock shared by your connected vendors. Prices and availability '
            'update in near real time, subject to each owner’s sharing permissions.',
            style: TextStyle(color: AppColors.inkSoft),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            children: [
              for (final c in categories)
                ChoiceChip(
                  label: Text(c),
                  selected: _category == c,
                  selectedColor: AppColors.burgundy,
                  labelStyle: TextStyle(
                    color: _category == c ? Colors.white : AppColors.ink,
                    fontWeight: FontWeight.w600,
                  ),
                  onSelected: (_) => setState(() => _category = c),
                ),
            ],
          ),
          const SizedBox(height: 20),
          if (filtered.isEmpty)
            const Text(
              'No stock is shared with you yet. Connect with vendors from Vendor Network.',
              style: TextStyle(color: AppColors.inkSoft),
            ),
          LayoutBuilder(
            builder: (context, c) {
              final cols = c.maxWidth >= 1100
                  ? 4
                  : c.maxWidth >= 760
                  ? 3
                  : c.maxWidth >= 480
                  ? 2
                  : 1;
              return GridView.count(
                crossAxisCount: cols,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 0.72,
                children: [for (final p in filtered) _ProductCard(p, page)],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final Json p;
  final ApiViewState page;
  const _ProductCard(this.p, this.page);

  @override
  Widget build(BuildContext context) {
    final out = !(p['inStock'] as bool);
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.beige, Color(0xFFF6F0E6)],
                ),
              ),
              child: Stack(
                children: [
                  const Center(
                    child: Icon(
                      Icons.diamond_rounded,
                      size: 46,
                      color: AppColors.goldSoft,
                    ),
                  ),
                  Positioned(
                    top: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.goldSoft),
                      ),
                      child: Text(
                        p['metal'],
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.burgundy,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: out
                        ? const StatusPill('Out of stock', AppColors.mutedRed)
                        : StatusPill(
                            p['available'] == null
                                ? 'In stock'
                                : '${p['available']} avail',
                            AppColors.darkGreen,
                          ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p['name'],
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${p['vendor']} · Net ${Fmt.gm(p['netWeight'])} · ${p['purity']}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.inkSoft,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      '${Fmt.money(p['ratePerGram'])}/g',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: AppColors.burgundy,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'MC ${numText(p['makingChargePct'])}%',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.inkSoft,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: out ? null : _order,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      backgroundColor: AppColors.burgundy,
                    ),
                    child: const Text(
                      'Order Request',
                      style: TextStyle(fontSize: 13),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _order() => page.form(
    title: 'Order ${p['name']}',
    note:
        'From ${p['vendor']}, ${p['city']}. Stock is reserved until they respond.',
    fields: const [
      FormFieldSpec.number('qty', 'Quantity', initial: '1', integer: true),
      FormFieldSpec.text('note', 'Note for the seller', required: false),
    ],
    submitLabel: 'Send request',
    onSubmit: (v) => api.post('/vendor/orders', {'productId': p['id'], ...v}),
    done: 'Order request sent. Track it on the Orders page.',
  );
}
