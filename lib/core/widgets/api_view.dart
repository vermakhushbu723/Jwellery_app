import 'package:flutter/material.dart';

import '../../data/api_client.dart';
import '../../theme/app_colors.dart';
import 'form_dialog.dart';

/// Loads [path] and builds the page from the response, with loading, error
/// and retry handled in one place for every screen.
class ApiView extends StatefulWidget {
  final String path;
  final Widget Function(BuildContext context, Json data, ApiViewState page)
  builder;
  const ApiView({super.key, required this.path, required this.builder});

  @override
  State<ApiView> createState() => ApiViewState();
}

class ApiViewState extends State<ApiView> {
  Json? _data;
  String? _error;
  int _request = 0;

  /// Changes after every load; use as a key to refresh nested views.
  int get revision => _request;

  @override
  void initState() {
    super.initState();
    reload();
  }

  @override
  void didUpdateWidget(ApiView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.path != widget.path) reload();
  }

  Future<void> reload() async {
    final request = ++_request;
    try {
      final data = await api.get(widget.path);
      if (!mounted || request != _request) return;
      setState(() {
        _data = data;
        _error = null;
      });
    } on ApiException catch (e) {
      if (!mounted || request != _request) return;
      if (_data == null) {
        setState(() => _error = e.message);
      } else {
        message(e.message);
      }
    }
  }

  void message(String text) {
    ScaffoldMessenger.maybeOf(context)
      ?..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  /// Runs one API change, shows the result and refreshes the page.
  Future<void> run(Future<void> Function() action, {String? done}) async {
    try {
      await action();
      if (!mounted) return;
      if (done != null) message(done);
    } on ApiException catch (e) {
      if (!mounted) return;
      message(e.message);
    }
    await reload();
  }

  /// Opens a form for one API change and refreshes the page after saving.
  Future<void> form({
    required String title,
    required List<FormFieldSpec> fields,
    required Future<void> Function(Json values) onSubmit,
    String submitLabel = 'Save',
    String? note,
    String? done,
  }) async {
    final saved = await showFormDialog(
      context,
      title: title,
      fields: fields,
      onSubmit: onSubmit,
      submitLabel: submitLabel,
      note: note,
    );
    if (!saved || !mounted) return;
    if (done != null) message(done);
    await reload();
  }

  @override
  Widget build(BuildContext context) {
    if (_data != null) return widget.builder(context, _data!, this);
    if (_error == null) return const Center(child: CircularProgressIndicator());
    return ErrorRetry(
      message: _error!,
      onRetry: () {
        setState(() => _error = null);
        reload();
      },
    );
  }
}

class ErrorRetry extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const ErrorRetry({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_rounded,
              size: 40,
              color: AppColors.inkSoft,
            ),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
