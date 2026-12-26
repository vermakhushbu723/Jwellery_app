import 'package:flutter/material.dart';

import '../../core/status.dart';
import '../../core/widgets/api_view.dart';
import '../../core/widgets/feature_page.dart';
import '../../core/widgets/form_dialog.dart';
import '../../core/widgets/pickers.dart';
import '../../data/api_client.dart';

/// Barcode Generation & Printing (PRD §11).
class BarcodeScreen extends StatelessWidget {
  const BarcodeScreen({super.key});

  Future<void> _generate(ApiViewState page) async {
    final Map<String, String> products;
    try {
      products = await productOptions();
    } on ApiException catch (e) {
      return page.message(e.message);
    }
    if (products.isEmpty) return page.message('Add a product first.');
    if (!page.mounted) return;
    await page.form(
      title: 'Generate barcode labels',
      note: 'The item SKU is used as the barcode value.',
      fields: [
        FormFieldSpec.pick('productId', 'Item', products),
        const FormFieldSpec.number(
          'copies',
          'Number of labels',
          initial: '1',
          integer: true,
        ),
      ],
      submitLabel: 'Generate',
      onSubmit: (v) => api.post('/vendor/barcodes', v),
      done: 'Labels added to the queue.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return ApiView(
      path: '/vendor/barcodes',
      builder: (context, data, page) {
        final items = data['items'] as List;
        return FeaturePage(
          title: 'Barcode Generation',
          subtitle: 'Generate, print and scan barcodes for every stock item.',
          icon: Icons.qr_code_2_rounded,
          primaryAction: 'Generate Barcode',
          onPrimary: () => _generate(page),
          capabilities: const [
            'Unique barcode for every stock item or variant',
            'Supported 1D/2D formats and label printers',
            'Labels with vendor name, item code, barcode & product details',
            'Scan during purchase inward, lookup, billing and stock audit',
            'Prevent duplicate barcode assignment; item-to-barcode mapping',
            'Configurable label size and print layout',
          ],
          body: RecordList(
            title: 'Label Queue',
            emptyText: 'No labels generated yet.',
            rows: [
              for (final b in items)
                RecordRow(
                  b['sku'],
                  '${b['name']} · ${b['copies']} labels',
                  icon: b['status'] == 'queued'
                      ? Icons.schedule_rounded
                      : Icons.qr_code_2_rounded,
                  status: statusPill(b['status']),
                  actions: {
                    if (b['status'] == 'queued')
                      'Mark printed': () => page.run(
                        () => api.patch(
                          '/vendor/barcodes/${b['id']}/printed',
                          const {},
                        ),
                        done: 'Labels marked printed.',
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
