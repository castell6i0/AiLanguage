import 'package:flutter/widgets.dart';

class PointerTracker {
  PointerTracker._();

  static final PointerTracker instance = PointerTracker._();

  Offset? _last;
  final Map<LocalKey, Offset?> _origins = {};

  void record(Offset position) => _last = position;

  Offset? originFor(LocalKey key) => _origins.putIfAbsent(key, () => _last);

  void release(LocalKey key) => _origins.remove(key);
}

class PointerTrackerScope extends StatelessWidget {
  const PointerTrackerScope({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (event) => PointerTracker.instance.record(event.position),
      child: child,
    );
  }
}
