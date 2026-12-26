import '../../core/widgets/api_view.dart';
import '../../core/widgets/form_dialog.dart';
import '../../data/api_client.dart';
import '../../data/models.dart';

/// Fields shared by "Add" and "Edit" on the Inventory and Products pages.
List<FormFieldSpec> productFields([Product? p]) => [
  FormFieldSpec.text('sku', 'SKU / item code', initial: p?.sku),
  FormFieldSpec.text('name', 'Name', initial: p?.name),
  FormFieldSpec.text('category', 'Category', initial: p?.category),
  FormFieldSpec.text(
    'metal',
    'Metal (e.g. Gold 22K)',
    initial: p?.metal ?? 'Gold 22K',
  ),
  FormFieldSpec.text('purity', 'Purity', initial: p?.purity ?? '916'),
  FormFieldSpec.number(
    'grossWeight',
    'Gross weight (g)',
    initial: p == null ? null : numText(p.grossWeight),
  ),
  FormFieldSpec.number(
    'netWeight',
    'Net weight (g)',
    initial: p == null ? null : numText(p.netWeight),
  ),
  FormFieldSpec.number(
    'ratePerGram',
    'Rate per gram (₹)',
    initial: p == null ? null : numText(p.ratePerGram),
  ),
  FormFieldSpec.number(
    'makingChargePct',
    'Making charge (%)',
    initial: numText(p?.makingChargePct ?? 12),
  ),
  if (p == null)
    const FormFieldSpec.number(
      'quantity',
      'Opening quantity',
      initial: '1',
      integer: true,
    ),
];

Future<void> addProduct(ApiViewState page) => page.form(
  title: 'Add product',
  fields: productFields(),
  onSubmit: (v) => api.post('/vendor/products', v),
  done: 'Product added.',
);
