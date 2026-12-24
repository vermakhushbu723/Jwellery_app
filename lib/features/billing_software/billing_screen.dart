import 'package:flutter/material.dart';

import '../../core/format.dart';
import '../../core/widgets/stat_card.dart';
import '../../data/mock_data.dart';
import '../../data/models.dart';
import '../../theme/app_colors.dart';

/// Jewellery Billing / POS — white & light beige, easy-to-read calculations.
class BillingScreen extends StatefulWidget {
  const BillingScreen({super.key});

  @override
  State<BillingScreen> createState() => _BillingScreenState();
}

class _BillingScreenState extends State<BillingScreen> {
  Customer? _customer;
  final List<BillLine> _lines = [];
  double _gstPct = 3; // default 3%, editable by authorised user
  double _billDiscount = 0;

  double get _subtotal =>
      _lines.fold(0.0, (s, l) => s + l.lineSubtotal) - _billDiscount;
  double get _gst => _subtotal * (_gstPct / 100);
  double get _total => _subtotal + _gst;

  void _addItem() async {
    final p = await showModalBottomSheet<Product>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _ProductPicker(),
    );
    if (p != null) {
      setState(
        () => _lines.add(
          BillLine(
            product: p,
            ratePerGram: p.ratePerGram,
            makingChargePct: p.makingChargePct,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final wide = c.maxWidth >= 920;
        final itemsPane = _ItemsPane(
          customer: _customer,
          lines: _lines,
          onPickCustomer: _pickCustomer,
          onAdd: _addItem,
          onChanged: () => setState(() {}),
          onRemove: (l) => setState(() => _lines.remove(l)),
        );
        final summaryPane = _SummaryPane(
          subtotal: _subtotal,
          gstPct: _gstPct,
          gst: _gst,
          total: _total,
          billDiscount: _billDiscount,
          onGst: (v) => setState(() => _gstPct = v),
          onDiscount: (v) => setState(() => _billDiscount = v),
          canSave: _lines.isNotEmpty && _customer != null,
          onSave: _save,
        );

        if (!wide) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [itemsPane, const SizedBox(height: 20), summaryPane],
            ),
          );
        }
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 3, child: itemsPane),
              const SizedBox(width: 20),
              SizedBox(width: 340, child: summaryPane),
            ],
          ),
        );
      },
    );
  }

  void _pickCustomer() async {
    final cust = await showModalBottomSheet<Customer>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _CustomerPicker(),
    );
    if (cust != null) setState(() => _customer = cust);
  }

  void _save() {
    final invoiceNo = 'INV-${DateTime.now().millisecondsSinceEpoch % 100000}';
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: const [
            Icon(Icons.check_circle, color: AppColors.darkGreen),
            SizedBox(width: 10),
            Text('Invoice Saved'),
          ],
        ),
        content: Text(
          'Invoice $invoiceNo generated for ${_customer!.name}.\n'
          'Total ${Fmt.money2(_total)} · GST ${_gstPct.toStringAsFixed(0)}%.\n\n'
          'A snapshot of rate, weight, charges & tax is stored with this '
          'invoice. Bill will be sent via SMS/WhatsApp where configured.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.print, size: 18),
            label: const Text('Print PDF'),
          ),
        ],
      ),
    );
  }
}

// ----------------------------------------------------------------------------

class _ItemsPane extends StatelessWidget {
  final Customer? customer;
  final List<BillLine> lines;
  final VoidCallback onPickCustomer;
  final VoidCallback onAdd;
  final VoidCallback onChanged;
  final ValueChanged<BillLine> onRemove;

  const _ItemsPane({
    required this.customer,
    required this.lines,
    required this.onPickCustomer,
    required this.onAdd,
    required this.onChanged,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Customer selector
        Panel(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const CircleAvatar(
                backgroundColor: AppColors.beige,
                child: Icon(Icons.person, color: AppColors.burgundy),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: customer == null
                    ? const Text(
                        'No customer selected',
                        style: TextStyle(color: AppColors.inkSoft),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            customer!.name,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          Text(
                            '${customer!.mobile} · Due ${Fmt.money(customer!.outstanding)}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.inkSoft,
                            ),
                          ),
                        ],
                      ),
              ),
              OutlinedButton.icon(
                onPressed: onPickCustomer,
                icon: const Icon(Icons.search, size: 18),
                label: Text(customer == null ? 'Select' : 'Change'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        SectionHeader(
          'Bill Items',
          trailing: ElevatedButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add Item'),
          ),
        ),
        if (lines.isEmpty)
          Panel(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 30),
              child: Center(
                child: Column(
                  children: const [
                    Icon(
                      Icons.qr_code_scanner_rounded,
                      size: 40,
                      color: AppColors.line,
                    ),
                    SizedBox(height: 10),
                    Text(
                      'Add items by search, SKU or barcode scan',
                      style: TextStyle(color: AppColors.inkSoft),
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          for (final l in lines)
            _LineCard(
              line: l,
              onChanged: onChanged,
              onRemove: () => onRemove(l),
            ),
      ],
    );
  }
}

class _LineCard extends StatelessWidget {
  final BillLine line;
  final VoidCallback onChanged;
  final VoidCallback onRemove;
  const _LineCard({
    required this.line,
    required this.onChanged,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.beige.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      line.product.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      '${line.product.sku} · ${line.product.metal} · Net ${Fmt.gm(line.product.netWeight)}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.inkSoft,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onRemove,
                icon: const Icon(Icons.close, size: 18),
                color: AppColors.mutedRed,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _NumField(
                label: 'Qty',
                value: line.qty.toDouble(),
                width: 70,
                onChanged: (v) {
                  line.qty = v.round().clamp(1, 999);
                  onChanged();
                },
              ),
              _NumField(
                label: 'Rate /g (₹)',
                value: line.ratePerGram,
                width: 110,
                onChanged: (v) {
                  line.ratePerGram = v;
                  onChanged();
                },
              ),
              _MakingDropdown(
                value: line.makingChargePct,
                onChanged: (v) {
                  line.makingChargePct = v;
                  onChanged();
                },
              ),
              _NumField(
                label: 'Other (₹)',
                value: line.otherCharge,
                width: 100,
                onChanged: (v) {
                  line.otherCharge = v;
                  onChanged();
                },
              ),
              _NumField(
                label: 'Discount (₹)',
                value: line.discount,
                width: 110,
                onChanged: (v) {
                  line.discount = v;
                  onChanged();
                },
              ),
            ],
          ),
          const Divider(height: 24),
          _calcRow('Metal value', line.metalValue),
          _calcRow(
            'Making charge (${line.makingChargePct.toStringAsFixed(0)}%)',
            line.makingCharge,
          ),
          if (line.otherCharge > 0) _calcRow('Other charges', line.otherCharge),
          if (line.discount > 0)
            _calcRow('Discount', -line.discount, color: AppColors.mutedRed),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Line total',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              Text(
                Fmt.money2(line.lineSubtotal),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.burgundy,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _calcRow(String label, double v, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 13, color: AppColors.inkSoft),
          ),
          Text(
            Fmt.money2(v),
            style: TextStyle(fontSize: 13, color: color ?? AppColors.ink),
          ),
        ],
      ),
    );
  }
}

class _NumField extends StatelessWidget {
  final String label;
  final double value;
  final double width;
  final ValueChanged<double> onChanged;
  const _NumField({
    required this.label,
    required this.value,
    required this.width,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: TextFormField(
        initialValue: value == value.roundToDouble()
            ? value.toStringAsFixed(0)
            : value.toString(),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: label,
          isDense: true,
          labelStyle: const TextStyle(fontSize: 12),
        ),
        onChanged: (t) => onChanged(double.tryParse(t) ?? 0),
      ),
    );
  }
}

class _MakingDropdown extends StatelessWidget {
  final double value;
  final ValueChanged<double> onChanged;
  const _MakingDropdown({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final List<double> options = [10, 11, 12, 13, 14, 15, 16, 17, 18];
    return SizedBox(
      width: 120,
      child: DropdownButtonFormField<double>(
        initialValue: options.contains(value) ? value : 12,
        isDense: true,
        decoration: const InputDecoration(
          labelText: 'Making %',
          isDense: true,
          labelStyle: TextStyle(fontSize: 12),
        ),
        items: [
          for (final o in options)
            DropdownMenuItem(value: o, child: Text('${o.toStringAsFixed(0)}%')),
        ],
        onChanged: (v) => onChanged(v ?? value),
      ),
    );
  }
}

// ----------------------------------------------------------------------------

class _SummaryPane extends StatelessWidget {
  final double subtotal;
  final double gstPct;
  final double gst;
  final double total;
  final double billDiscount;
  final ValueChanged<double> onGst;
  final ValueChanged<double> onDiscount;
  final bool canSave;
  final VoidCallback onSave;

  const _SummaryPane({
    required this.subtotal,
    required this.gstPct,
    required this.gst,
    required this.total,
    required this.billDiscount,
    required this.onGst,
    required this.onDiscount,
    required this.canSave,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader('Bill Summary'),
          _row('Subtotal', Fmt.money2(subtotal)),
          const SizedBox(height: 10),
          Row(
            children: [
              const Expanded(
                child: Text('GST', style: TextStyle(color: AppColors.inkSoft)),
              ),
              SizedBox(
                width: 72,
                child: _MiniField(value: gstPct, suffix: '%', onChanged: onGst),
              ),
              const SizedBox(width: 10),
              SizedBox(
                width: 90,
                child: Text(Fmt.money2(gst), textAlign: TextAlign.end),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Bill discount',
                  style: TextStyle(color: AppColors.inkSoft),
                ),
              ),
              SizedBox(
                width: 110,
                child: _MiniField(
                  value: billDiscount,
                  suffix: '₹',
                  onChanged: onDiscount,
                ),
              ),
            ],
          ),
          const Divider(height: 26),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.burgundy,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Payable',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  Fmt.money2(total),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 20,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: canSave ? onSave : null,
              icon: const Icon(Icons.save_rounded, size: 18),
              label: const Text('Save & Generate Invoice'),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: canSave ? onSave : null,
              icon: const Icon(Icons.request_quote_rounded, size: 18),
              label: const Text('Save as Quotation'),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'GST default 3% is configurable. Confirm tax treatment with your '
            'tax professional before production.',
            style: TextStyle(fontSize: 11, color: AppColors.inkSoft),
          ),
        ],
      ),
    );
  }

  Widget _row(String l, String v) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(l, style: const TextStyle(color: AppColors.inkSoft)),
      Text(v, style: const TextStyle(fontWeight: FontWeight.w600)),
    ],
  );
}

class _MiniField extends StatelessWidget {
  final double value;
  final String suffix;
  final ValueChanged<double> onChanged;
  const _MiniField({
    required this.value,
    required this.suffix,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      initialValue: value == value.roundToDouble()
          ? value.toStringAsFixed(0)
          : value.toString(),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textAlign: TextAlign.end,
      decoration: InputDecoration(
        isDense: true,
        suffixText: suffix,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 10,
        ),
      ),
      onChanged: (t) => onChanged(double.tryParse(t) ?? 0),
    );
  }
}

// ----------------------------------------------------------------------------

class _ProductPicker extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final avail = MockData.products
        .where((p) => p.status == StockStatus.active)
        .toList();
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select Item',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
            ),
            const SizedBox(height: 14),
            for (final p in avail)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const CircleAvatar(
                  backgroundColor: AppColors.beige,
                  child: Icon(
                    Icons.diamond_outlined,
                    color: AppColors.burgundy,
                  ),
                ),
                title: Text(p.name),
                subtitle: Text(
                  '${p.sku} · ${p.category} · ${Fmt.gm(p.netWeight)} · ${p.available} in stock',
                ),
                trailing: Text('₹${p.ratePerGram.toStringAsFixed(0)}/g'),
                onTap: () => Navigator.pop(context, p),
              ),
          ],
        ),
      ),
    );
  }
}

class _CustomerPicker extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select Customer',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
            ),
            const SizedBox(height: 14),
            for (final c in MockData.customers)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const CircleAvatar(
                  backgroundColor: AppColors.beige,
                  child: Icon(Icons.person, color: AppColors.burgundy),
                ),
                title: Text(c.name),
                subtitle: Text('${c.mobile} · ${c.id}'),
                trailing: c.outstanding > 0
                    ? StatusPill(
                        'Due ${Fmt.money(c.outstanding)}',
                        AppColors.mutedRed,
                      )
                    : const StatusPill('Clear', AppColors.darkGreen),
                onTap: () => Navigator.pop(context, c),
              ),
          ],
        ),
      ),
    );
  }
}
