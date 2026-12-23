import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/widgets/feature_page.dart';
import '../../data/mock_data.dart';
import '../../data/models.dart';
import '../../theme/app_colors.dart';

/// Product Catalogue management (PRD §5).
class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FeaturePage(
      title: 'Products & Catalogue',
      subtitle: 'Configure categories, products and marketplace visibility.',
      icon: Icons.category_rounded,
      accent: AppColors.gold,
      primaryAction: 'Add Product',
      capabilities: [
        'Categories/subcategories: bangles, rings, chains, earrings, etc.',
        'Images, SKU/item code, barcode, description, weight, purity, size',
        'Making charge and other charges',
        'Wholesale/retail price visibility by connection permissions',
        'Filters: category, vendor, location, material, weight, purity, price',
        'Bulk upload/download via approved spreadsheet templates',
        'Status: Draft, Active, Out of Stock, Inactive, Archived',
      ],
      body: DemoList(
        title: 'Product Catalogue',
        accent: AppColors.gold,
        rows: [
          for (final p in MockData.products)
            DemoRow(
              p.name,
              '${p.sku} · ${p.category} · ${p.metal} · Net ${Fmt.gm(p.netWeight)}',
              p.status == StockStatus.outOfStock
                  ? 'Out of stock'
                  : 'Active',
              icon: Icons.diamond_outlined,
              trailingColor: p.status == StockStatus.outOfStock
                  ? AppColors.mutedRed
                  : AppColors.darkGreen,
            ),
        ],
      ),
    );
  }
}
