import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/status.dart';
import '../../core/widgets/api_view.dart';
import '../../core/widgets/feature_page.dart';
import '../../core/widgets/form_dialog.dart';
import '../../core/widgets/stat_card.dart';
import '../../data/api_client.dart';
import '../../data/models.dart';
import '../../theme/app_colors.dart';
import 'product_forms.dart';

/// Product Catalogue management (PRD §5).
class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key});

  RecordRow _row(ApiViewState page, Json j, Product p) {
    final Json? listing = j['listing'];
    return RecordRow(
      p.name,
      [
        p.sku,
        p.category,
        p.metal,
        'Net ${Fmt.gm(p.netWeight)}',
        if (listing != null) 'Online at ${Fmt.money(listing['price'])}',
      ].join(' · '),
      icon: Icons.diamond_outlined,
      status: p.status == 'active' && p.available <= 0
          ? const StatusPill('Out of stock', AppColors.mutedRed)
          : statusPill(p.status),
      actions: {
        'Edit': () => page.form(
          title: 'Edit ${p.sku}',
          fields: productFields(p),
          onSubmit: (v) => api.patch('/vendor/products/${p.id}', v),
          done: 'Product updated.',
        ),
        if (p.status == 'active')
          listing == null ? 'Sell on online shop' : 'Edit online listing': () =>
              _publish(page, p, listing),
        if (listing != null)
          'Remove from online shop': () => page.run(
            () => api.delete('/vendor/products/${p.id}/listing'),
            done: 'Removed from online shop.',
          ),
        if (p.status == 'active')
          'Deactivate': () => _status(page, p, 'inactive')
        else
          'Activate': () => _status(page, p, 'active'),
        'Archive': () => page.run(
          () => api.delete('/vendor/products/${p.id}'),
          done: 'Product archived.',
        ),
      },
    );
  }

  void _status(ApiViewState page, Product p, String status) => page.run(
    () => api.patch('/vendor/products/${p.id}', {'status': status}),
    done: 'Product updated.',
  );

  void _publish(ApiViewState page, Product p, Json? listing) {
    final value = p.netWeight * p.ratePerGram * (1 + p.makingChargePct / 100);
    page.form(
      title: 'Sell on online shop',
      note: 'Shown to every visitor of the public shop page.',
      fields: [
        FormFieldSpec.pick('category', 'Shop category', const {
          'Necklaces': 'Necklaces',
          'Rings': 'Rings',
          'Bracelets': 'Bracelets',
          'Earrings': 'Earrings',
        }, initial: listing?['category']),
        FormFieldSpec.number(
          'price',
          'Selling price (₹)',
          initial: numText(listing?['price'] ?? value.round()),
        ),
        FormFieldSpec.number(
          'mrp',
          'MRP (₹)',
          initial: numText(listing?['mrp'] ?? value.round()),
        ),
        FormFieldSpec.text(
          'description',
          'Description',
          initial: listing?['description'],
          required: false,
          lines: 3,
        ),
        const FormFieldSpec.text(
          'image',
          'Photo link (https://…)',
          required: false,
        ),
      ],
      submitLabel: 'Publish',
      onSubmit: (v) => api.put('/vendor/products/${p.id}/listing', v),
      done: 'Listed on the online shop.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return ApiView(
      path: '/vendor/products',
      builder: (context, data, page) {
        final items = data['items'] as List;
        return FeaturePage(
          title: 'Products & Catalogue',
          subtitle:
              'Configure categories, products and marketplace visibility.',
          icon: Icons.category_rounded,
          accent: AppColors.gold,
          primaryAction: 'Add Product',
          onPrimary: () => addProduct(page),
          capabilities: const [
            'Categories/subcategories: bangles, rings, chains, earrings, etc.',
            'Images, SKU/item code, barcode, description, weight, purity, size',
            'Making charge and other charges',
            'Wholesale/retail price visibility by connection permissions',
            'Filters: category, vendor, location, material, weight, purity, price',
            'Bulk upload/download via approved spreadsheet templates',
            'Status: Draft, Active, Out of Stock, Inactive, Archived',
          ],
          body: RecordList(
            title: 'Product Catalogue',
            accent: AppColors.gold,
            emptyText: 'No products yet.',
            rows: [for (final j in items) _row(page, j, Product.fromJson(j))],
          ),
        );
      },
    );
  }
}
