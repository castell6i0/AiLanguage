import 'package:flutter/widgets.dart';

class MotionScope extends InheritedWidget {
  const MotionScope({super.key, required this.enabled, required super.child});

  final bool enabled;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MotionScope>()?.enabled ?? true;

  @override
  bool updateShouldNotify(MotionScope old) => old.enabled != enabled;
}
