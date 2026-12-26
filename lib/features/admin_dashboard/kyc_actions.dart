import '../../core/widgets/api_view.dart';
import '../../core/widgets/form_dialog.dart';
import '../../data/api_client.dart';

/// Records a KYC decision; rejecting or asking for more needs a reason.
Future<void> reviewKyc(ApiViewState page, Json vendor, String status) {
  final path = '/admin/kyc/${vendor['id']}';
  if (status == 'approved') {
    return page.run(
      () => api.patch(path, {'status': status}),
      done: '${vendor['businessName']} approved.',
    );
  }
  return page.form(
    title: status == 'rejected' ? 'Reject KYC' : 'Ask for more information',
    note: '${vendor['businessName']} will see this message.',
    fields: const [FormFieldSpec.text('note', 'Message', lines: 3)],
    submitLabel: 'Send',
    onSubmit: (v) => api.patch(path, {'status': status, ...v}),
    done: 'Decision sent.',
  );
}
