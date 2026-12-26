import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/api_client.dart';
import '../../theme/app_colors.dart';
import '../format.dart';
import 'api_view.dart';

/// Opens the report at [path] (`{title, columns, rows}`) as a table.
Future<void> showReport(BuildContext context, String path) =>
    showDialog<void>(context: context, builder: (_) => _ReportDialog(path));

class _ReportDialog extends StatefulWidget {
  final String path;
  const _ReportDialog(this.path);

  @override
  State<_ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends State<_ReportDialog> {
  DateTimeRange? _range;

  String get _path {
    if (_range == null) return widget.path;
    String day(DateTime d) => d.toIso8601String().substring(0, 10);
    return '${widget.path}?from=${day(_range!.start)}&to=${day(_range!.end)}';
  }

  Future<void> _pickRange() async {
    final r = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: _range,
    );
    if (r != null && mounted) setState(() => _range = r);
  }

  static String _cell(dynamic value, String type) => switch (type) {
    'money' => Fmt.money2(value as num),
    'date' => (value as String).asDate,
    _ => '$value',
  };

  /// Leading = + - @ would run as a formula when opened in a spreadsheet.
  static String _csvCell(dynamic value, String type) {
    var s = type == 'text' ? '$value' : _plain(value, type);
    if (type == 'text' && RegExp(r'^[=+\-@]').hasMatch(s)) s = "'$s";
    return '"${s.replaceAll('"', '""')}"';
  }

  static String _plain(dynamic value, String type) =>
      type == 'date' ? (value as String).asDate : '$value';

  Future<void> _copyCsv(Json data, ApiViewState page) async {
    final columns = data['columns'] as List;
    final lines = [
      columns.map((c) => '"${c['label']}"').join(','),
      for (final row in data['rows'] as List)
        [
          for (var i = 0; i < columns.length; i++)
            _csvCell(row[i], columns[i]['type'] as String),
        ].join(','),
    ];
    await Clipboard.setData(ClipboardData(text: lines.join('\n')));
    page.message('Report copied. Paste it into Excel or Sheets.');
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 980, maxHeight: 640),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: ApiView(
            path: _path,
            builder: (context, data, page) {
              final columns = data['columns'] as List;
              final rows = data['rows'] as List;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          data['title'] as String,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Close',
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  Wrap(
                    spacing: 10,
                    children: [
                      TextButton.icon(
                        onPressed: _pickRange,
                        icon: const Icon(Icons.date_range_rounded, size: 18),
                        label: Text(
                          _range == null
                              ? 'All dates'
                              : '${Fmt.date(_range!.start)} – ${Fmt.date(_range!.end)}',
                        ),
                      ),
                      TextButton.icon(
                        onPressed: rows.isEmpty
                            ? null
                            : () => _copyCsv(data, page),
                        icon: const Icon(Icons.copy_rounded, size: 18),
                        label: const Text('Copy as CSV'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: rows.isEmpty
                        ? const Center(
                            child: Text(
                              'No records for this period.',
                              style: TextStyle(color: AppColors.inkSoft),
                            ),
                          )
                        : SingleChildScrollView(
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: DataTable(
                                columns: [
                                  for (final c in columns)
                                    DataColumn(
                                      label: Text(c['label'] as String),
                                      numeric: c['type'] == 'money',
                                    ),
                                ],
                                rows: [
                                  for (final row in rows)
                                    DataRow(
                                      cells: [
                                        for (var i = 0; i < columns.length; i++)
                                          DataCell(
                                            Text(
                                              _cell(
                                                row[i],
                                                columns[i]['type'] as String,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                ],
                              ),
                            ),
                          ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
