import 'package:flutter/material.dart';

import '../../data/api_client.dart';
import '../../theme/app_colors.dart';
import '../format.dart';

enum _Kind { text, password, mobile, number, integer, date }

/// One input of a [showFormDialog]. With [options] it is a dropdown.
class FormFieldSpec {
  final String key;
  final String label;
  final String? initial;
  final bool required;
  final int lines;
  final Map<String, String>? options; // value -> label
  final _Kind _kind;

  const FormFieldSpec.text(
    this.key,
    this.label, {
    this.initial,
    this.required = true,
    this.lines = 1,
  }) : options = null,
       _kind = _Kind.text;

  const FormFieldSpec.password(this.key, this.label)
    : initial = null,
      required = true,
      lines = 1,
      options = null,
      _kind = _Kind.password;

  const FormFieldSpec.mobile(this.key, this.label, {this.initial})
    : required = true,
      lines = 1,
      options = null,
      _kind = _Kind.mobile;

  const FormFieldSpec.number(
    this.key,
    this.label, {
    this.initial,
    bool integer = false,
  }) : required = true,
       lines = 1,
       options = null,
       _kind = integer ? _Kind.integer : _Kind.number;

  const FormFieldSpec.date(this.key, this.label, {this.required = true})
    : initial = null,
      lines = 1,
      options = null,
      _kind = _Kind.date;

  const FormFieldSpec.pick(this.key, this.label, this.options, {this.initial})
    : required = true,
      lines = 1,
      _kind = _Kind.text;
}

/// '9700.0' -> '9700', for pre-filling number fields.
String numText(num v) =>
    v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();

/// Shows a form and calls [onSubmit] with the typed values. The dialog stays
/// open with the message if the server refuses, and returns true on success.
Future<bool> showFormDialog(
  BuildContext context, {
  required String title,
  required List<FormFieldSpec> fields,
  required Future<void> Function(Json values) onSubmit,
  String submitLabel = 'Save',
  String? note,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (_) => _FormDialog(title, fields, onSubmit, submitLabel, note),
    ) ??
    false;

class _FormDialog extends StatefulWidget {
  final String title;
  final List<FormFieldSpec> fields;
  final Future<void> Function(Json values) onSubmit;
  final String submitLabel;
  final String? note;
  const _FormDialog(
    this.title,
    this.fields,
    this.onSubmit,
    this.submitLabel,
    this.note,
  );

  @override
  State<_FormDialog> createState() => _FormDialogState();
}

class _FormDialogState extends State<_FormDialog> {
  final _form = GlobalKey<FormState>();
  late final _text = {
    for (final f in widget.fields)
      if (f.options == null) f.key: TextEditingController(text: f.initial),
  };
  late final _picked = {
    for (final f in widget.fields)
      if (f.options != null) f.key: f.initial ?? f.options!.keys.firstOrNull,
  };
  final _dates = <String, DateTime>{};
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    for (final c in _text.values) {
      c.dispose();
    }
    super.dispose();
  }

  Json _values() {
    final out = <String, dynamic>{};
    for (final f in widget.fields) {
      if (f.options != null) {
        out[f.key] = _picked[f.key];
        continue;
      }
      final t = _text[f.key]!.text.trim();
      if (t.isEmpty && !f.required) continue;
      out[f.key] = switch (f._kind) {
        _Kind.number => double.parse(t),
        _Kind.integer => int.parse(t),
        _Kind.date => _dates[f.key]!.toIso8601String().substring(0, 10),
        _Kind.password => _text[f.key]!.text,
        _ => t,
      };
    }
    return out;
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.onSubmit(_values());
      if (mounted) Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = e.message;
        });
      }
    }
  }

  String? _validate(FormFieldSpec f, String? value) {
    final t = value?.trim() ?? '';
    if (t.isEmpty) return f.required ? 'Required' : null;
    return switch (f._kind) {
      _Kind.number when double.tryParse(t) == null => 'Enter a number',
      _Kind.integer when int.tryParse(t) == null => 'Enter a whole number',
      _Kind.mobile when !RegExp(r'^\d{10}$').hasMatch(t.replaceAll(' ', '')) =>
        'Enter a 10-digit mobile number',
      _Kind.password when t.length < 8 => 'At least 8 characters',
      _ => null,
    };
  }

  Future<void> _pickDate(FormFieldSpec f) async {
    final d = await showDatePicker(
      context: context,
      initialDate: _dates[f.key] ?? DateTime.now(),
      firstDate: DateTime(2015),
      lastDate: DateTime(2050),
    );
    if (d == null || !mounted) return;
    _dates[f.key] = d;
    _text[f.key]!.text = Fmt.date(d);
  }

  Widget _input(FormFieldSpec f) {
    final decoration = InputDecoration(
      labelText: f.required ? f.label : '${f.label} (optional)',
      border: const OutlineInputBorder(),
      alignLabelWithHint: f.lines > 1,
    );
    if (f.options != null) {
      return DropdownButtonFormField<String>(
        initialValue: _picked[f.key],
        isExpanded: true,
        decoration: decoration,
        items: [
          for (final o in f.options!.entries)
            DropdownMenuItem(
              value: o.key,
              child: Text(o.value, overflow: TextOverflow.ellipsis),
            ),
        ],
        validator: (v) => v == null ? 'Required' : null,
        onChanged: (v) => _picked[f.key] = v,
      );
    }
    final isDate = f._kind == _Kind.date;
    return TextFormField(
      controller: _text[f.key],
      maxLines: f.lines,
      readOnly: isDate,
      onTap: isDate ? () => _pickDate(f) : null,
      obscureText: f._kind == _Kind.password,
      keyboardType: switch (f._kind) {
        _Kind.mobile => TextInputType.phone,
        _Kind.number || _Kind.integer => const TextInputType.numberWithOptions(
          decimal: true,
          signed: true,
        ),
        _ => null,
      },
      decoration: decoration,
      validator: (v) => _validate(f, v),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(widget.title),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _form,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (widget.note != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      widget.note!,
                      style: const TextStyle(
                        color: AppColors.inkSoft,
                        fontSize: 13,
                      ),
                    ),
                  ),
                for (final f in widget.fields)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: _input(f),
                  ),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 14),
                    child: Text(
                      _error!,
                      style: const TextStyle(color: AppColors.mutedRed),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _busy ? null : _submit,
          child: Text(_busy ? 'Please wait…' : widget.submitLabel),
        ),
      ],
    );
  }
}
