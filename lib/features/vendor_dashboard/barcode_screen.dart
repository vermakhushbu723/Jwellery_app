import 'package:flutter/material.dart';

import '../../core/widgets/feature_page.dart';

/// Barcode Generation & Printing (PRD §11).
class BarcodeScreen extends StatelessWidget {
  const BarcodeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return FeaturePage(
      title: 'Barcode Generation',
      subtitle: 'Generate, print and scan barcodes for every stock item.',
      icon: Icons.qr_code_2_rounded,
      primaryAction: 'Generate Barcode',
      capabilities: [
        'Unique barcode for every stock item or variant',
        'Supported 1D/2D formats and label printers',
        'Labels with vendor name, item code, barcode & product details',
        'Scan during purchase inward, lookup, billing and stock audit',
        'Prevent duplicate barcode assignment; item-to-barcode mapping',
        'Configurable label size and print layout',
      ],
      body: const DemoList(
        title: 'Recently Printed Labels',
        rows: [
          DemoRow(
            'BNG-22K-001',
            'Antique Gold Bangles · 8 labels',
            'Printed',
            icon: Icons.qr_code_2_rounded,
          ),
          DemoRow(
            'RNG-22K-014',
            'Diamond-cut Gold Ring · 15 labels',
            'Printed',
            icon: Icons.qr_code_2_rounded,
          ),
          DemoRow(
            'CHN-22K-009',
            'Rope Gold Chain 20" · 3 labels',
            'Printed',
            icon: Icons.qr_code_2_rounded,
          ),
          DemoRow(
            'NCK-22K-003',
            'Bridal Gold Necklace Set · 2 labels',
            'Queued',
            icon: Icons.schedule_rounded,
          ),
        ],
      ),
    );
  }
}
