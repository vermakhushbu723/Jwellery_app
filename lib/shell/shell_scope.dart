import 'package:flutter/widgets.dart';

/// Lets a page inside the workspace open another menu page by its label.
class ShellScope extends InheritedWidget {
  final void Function(String label) onOpen;
  const ShellScope({super.key, required this.onOpen, required super.child});

  static void open(BuildContext context, String label) =>
      context.getInheritedWidgetOfExactType<ShellScope>()?.onOpen(label);

  @override
  bool updateShouldNotify(ShellScope oldWidget) => false;
}
