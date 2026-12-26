import 'package:flutter/material.dart';

import '../../core/widgets/api_view.dart';
import '../../core/widgets/stat_card.dart';
import '../../data/api_client.dart';
import '../../data/category_store.dart';
import '../../theme/app_colors.dart';

/// Business Categories — Super Admin can add / edit / delete / enable any
/// business vertical (Gold Jewellery, Food Delivery, Cab Booking, Plumber…).
/// Fully data-driven: nothing is hard-coded in the UI.
class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final _store = CategoryStore.instance;
  String _query = '';
  String _group = 'All';
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      await _store.load();
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  /// Runs a change on the server; shows the reason if it fails.
  Future<bool> _try(Future<void> Function() change) async {
    try {
      await change();
      return true;
    } on ApiException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(e.message)));
      }
      return false;
    }
  }

  List<BusinessCategory> _filtered(List<BusinessCategory> all) {
    final q = _query.trim().toLowerCase();
    return all.where((c) {
      if (_group != 'All' && c.group != _group) return false;
      if (q.isEmpty) return true;
      return c.name.toLowerCase().contains(q) ||
          c.description.toLowerCase().contains(q) ||
          c.subcategories.any((s) => s.toLowerCase().contains(q));
    }).toList();
  }

  Future<void> _openEditor([BusinessCategory? existing]) async {
    final result = await showDialog<BusinessCategory>(
      context: context,
      builder: (_) => _CategoryEditor(existing: existing),
    );
    if (result == null) return;
    if (!await _try(() => _store.upsert(result)) || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          existing == null
              ? '"${result.name}" added'
              : '"${result.name}" updated',
        ),
      ),
    );
  }

  Future<void> _delete(BusinessCategory c) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete category?'),
        content: Text(
          '"${c.name}" and its ${c.subcategories.length} '
          'subcategories will be removed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.mutedRed,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final index = _store.items.indexWhere((e) => e.id == c.id);
    if (!await _try(() => _store.remove(c.id)) || !mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"${c.name}" deleted'),
        action: SnackBarAction(
          label: 'UNDO',
          onPressed: () => _try(() => _store.restore(c, index)),
        ),
      ),
    );
  }

  Future<void> _reset() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Reset to default categories?'),
        content: const Text(
          'All your custom changes will be replaced by the default list.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (ok == true) await _try(_store.resetToDefaults);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _store,
      builder: (context, _) {
        if (_error != null) {
          return ErrorRetry(message: _error!, onRetry: _load);
        }
        if (!_store.loaded) {
          return const Center(child: CircularProgressIndicator());
        }
        final all = _store.items;
        final list = _filtered(all);
        final active = all.where((c) => c.active).length;
        final subs = all.fold<int>(0, (s, c) => s + c.subcategories.length);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _header(context),
              const SizedBox(height: 20),
              _stats(all.length, active, all.length - active, subs),
              const SizedBox(height: 20),
              _toolbar(),
              const SizedBox(height: 16),
              if (list.isEmpty)
                _empty()
              else
                LayoutBuilder(
                  builder: (context, c) {
                    final cols = c.maxWidth >= 1100
                        ? 3
                        : c.maxWidth >= 700
                        ? 2
                        : 1;
                    final w = (c.maxWidth - (cols - 1) * 16) / cols;
                    return Wrap(
                      spacing: 16,
                      runSpacing: 16,
                      children: [
                        for (final cat in list)
                          SizedBox(
                            width: w,
                            child: _CategoryCard(
                              cat: cat,
                              onEdit: () => _openEditor(cat),
                              onDelete: () => _delete(cat),
                              onToggle: () =>
                                  _try(() => _store.toggleActive(cat.id)),
                            ),
                          ),
                      ],
                    );
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _header(BuildContext context) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      alignment: WrapAlignment.spaceBetween,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.burgundy.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.account_tree_rounded,
                color: AppColors.burgundy,
                size: 26,
              ),
            ),
            const SizedBox(width: 16),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Business Categories',
                    style: Theme.of(
                      context,
                    ).textTheme.titleLarge?.copyWith(fontSize: 24),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Add, edit or remove any business vertical.',
                    style: TextStyle(color: AppColors.inkSoft),
                  ),
                ],
              ),
            ),
          ],
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextButton.icon(
              onPressed: _reset,
              icon: const Icon(Icons.restart_alt_rounded, size: 18),
              label: const Text('Reset'),
            ),
            const SizedBox(width: 8),
            ElevatedButton.icon(
              onPressed: () => _openEditor(),
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Add Category'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _stats(int total, int active, int inactive, int subs) {
    final items = [
      StatCard(
        label: 'Total Categories',
        value: '$total',
        icon: Icons.category_rounded,
        accent: AppColors.burgundy,
      ),
      StatCard(
        label: 'Active',
        value: '$active',
        icon: Icons.check_circle_rounded,
        accent: AppColors.darkGreen,
      ),
      StatCard(
        label: 'Inactive',
        value: '$inactive',
        icon: Icons.pause_circle_rounded,
        accent: AppColors.amber,
      ),
      StatCard(
        label: 'Subcategories',
        value: '$subs',
        icon: Icons.account_tree_rounded,
        accent: AppColors.gold,
      ),
    ];
    return LayoutBuilder(
      builder: (context, c) {
        final cols = c.maxWidth >= 1000
            ? 4
            : c.maxWidth >= 640
            ? 2
            : 1;
        return GridView.count(
          crossAxisCount: cols,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 1.7,
          children: items,
        );
      },
    );
  }

  Widget _toolbar() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search_rounded),
            hintText: 'Search categories or subcategories…',
            isDense: true,
          ),
          onChanged: (v) => setState(() => _query = v),
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final g in ['All', ...kCategoryGroups])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(g),
                    selected: _group == g,
                    onSelected: (_) => setState(() => _group = g),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _empty() => Panel(
    child: Center(
      child: Column(
        children: [
          const Icon(
            Icons.search_off_rounded,
            size: 40,
            color: AppColors.inkSoft,
          ),
          const SizedBox(height: 8),
          const Text(
            'No categories found',
            style: TextStyle(color: AppColors.inkSoft),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () => _openEditor(),
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add Category'),
          ),
        ],
      ),
    ),
  );
}

class _CategoryCard extends StatelessWidget {
  final BusinessCategory cat;
  final VoidCallback onEdit, onDelete, onToggle;
  const _CategoryCard({
    required this.cat,
    required this.onEdit,
    required this.onDelete,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: cat.active ? 1 : 0.6,
      child: Panel(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 22,
                  backgroundColor: cat.color.withValues(alpha: 0.14),
                  child: Icon(cat.icon, color: cat.color),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cat.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        cat.group,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.inkSoft,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(value: cat.active, onChanged: (_) => onToggle()),
              ],
            ),
            if (cat.description.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                cat.description,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 13, color: AppColors.ink),
              ),
            ],
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final s in cat.subcategories.take(6))
                  StatusPill(s, cat.color),
                if (cat.subcategories.length > 6)
                  StatusPill(
                    '+${cat.subcategories.length - 6}',
                    AppColors.inkSoft,
                  ),
              ],
            ),
            const Divider(height: 24),
            Row(
              children: [
                StatusPill(
                  cat.active ? 'Active' : 'Inactive',
                  cat.active ? AppColors.darkGreen : AppColors.amber,
                ),
                const Spacer(),
                IconButton(
                  tooltip: 'Edit',
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_rounded, size: 20),
                ),
                IconButton(
                  tooltip: 'Delete',
                  onPressed: onDelete,
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    size: 20,
                    color: AppColors.mutedRed,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Add / edit dialog.
class _CategoryEditor extends StatefulWidget {
  final BusinessCategory? existing;
  const _CategoryEditor({this.existing});

  @override
  State<_CategoryEditor> createState() => _CategoryEditorState();
}

class _CategoryEditorState extends State<_CategoryEditor> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.existing?.name);
  late final _desc = TextEditingController(text: widget.existing?.description);
  final _sub = TextEditingController();
  late String _group = widget.existing?.group ?? kCategoryGroups.first;
  late String _iconKey = widget.existing?.iconKey ?? 'category';
  late int _color = widget.existing?.colorValue ?? kCategoryColors.first;
  late bool _active = widget.existing?.active ?? true;
  late final List<String> _subs = List.of(widget.existing?.subcategories ?? []);

  @override
  void dispose() {
    _name.dispose();
    _desc.dispose();
    _sub.dispose();
    super.dispose();
  }

  void _addSub() {
    for (final part in _sub.text.split(',')) {
      final s = part.trim();
      if (s.isNotEmpty &&
          !_subs.any((e) => e.toLowerCase() == s.toLowerCase())) {
        _subs.add(s);
      }
    }
    _sub.clear();
    setState(() {});
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    if (_sub.text.trim().isNotEmpty) _addSub();
    final base =
        widget.existing ??
        BusinessCategory(id: CategoryStore.instance.newId(), name: '');
    Navigator.pop(
      context,
      base.copyWith(
        name: _name.text.trim(),
        description: _desc.text.trim(),
        group: _group,
        iconKey: _iconKey,
        colorValue: _color,
        active: _active,
        subcategories: List.of(_subs),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final color = Color(_color);
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(widget.existing == null ? 'Add Category' : 'Edit Category'),
      content: SizedBox(
        width: 520,
        child: Form(
          key: _form,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  controller: _name,
                  autofocus: true,
                  decoration: const InputDecoration(
                    labelText: 'Category name *',
                  ),
                  validator: (v) {
                    final t = v?.trim() ?? '';
                    if (t.isEmpty) return 'Name is required';
                    final dup = CategoryStore.instance.items.any(
                      (c) =>
                          c.id != widget.existing?.id &&
                          c.name.toLowerCase() == t.toLowerCase(),
                    );
                    return dup ? 'A category with this name exists' : null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _desc,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Description'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: kCategoryGroups.contains(_group)
                      ? _group
                      : kCategoryGroups.last,
                  decoration: const InputDecoration(labelText: 'Group'),
                  items: [
                    for (final g in kCategoryGroups)
                      DropdownMenuItem(value: g, child: Text(g)),
                  ],
                  onChanged: (v) => setState(() => _group = v ?? _group),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Icon',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final e in kCategoryIcons.entries)
                      InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => setState(() => _iconKey = e.key),
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: _iconKey == e.key
                                ? color.withValues(alpha: 0.15)
                                : null,
                            border: Border.all(
                              color: _iconKey == e.key ? color : AppColors.line,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            e.value,
                            size: 20,
                            color: _iconKey == e.key
                                ? color
                                : AppColors.inkSoft,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text(
                  'Colour',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final c in kCategoryColors)
                      InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => setState(() => _color = c),
                        child: CircleAvatar(
                          radius: 15,
                          backgroundColor: Color(c),
                          child: _color == c
                              ? const Icon(
                                  Icons.check,
                                  size: 16,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text(
                  'Subcategories',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _sub,
                        decoration: const InputDecoration(
                          hintText: 'e.g. Rings, Chains (comma separated)',
                          isDense: true,
                        ),
                        onSubmitted: (_) => _addSub(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filledTonal(
                      onPressed: _addSub,
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    for (final s in _subs)
                      InputChip(
                        label: Text(s),
                        onDeleted: () => setState(() => _subs.remove(s)),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Active (visible to vendors & customers)'),
                  value: _active,
                  onChanged: (v) => setState(() => _active = v),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _submit,
          child: Text(widget.existing == null ? 'Add' : 'Save'),
        ),
      ],
    );
  }
}
