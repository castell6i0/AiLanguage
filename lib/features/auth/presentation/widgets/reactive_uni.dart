import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/motion/motion_scope.dart';
import '../../../../core/widgets/uni.dart';

/// How Uni feels about what the user is doing in a form.
enum UniFeeling { calm, thrilled, sad, crushed, sulky }

/// Tells Uni what the user does in the sign-in and sign-up forms, for
/// [ReactiveUni] to show: typing thrills Uni, deleting makes Uni sad (more so
/// when a field is cleared), a mistake makes Uni sulk and shake its head, and
/// Uni squeezes its eyes shut while a password is typed, peeking only when the
/// password is shown.
class UniReactions extends ChangeNotifier {
  UniFeeling _feeling = UniFeeling.calm;
  bool _secretFocused = false;
  bool _revealed = false;
  int _hops = 0;
  int _shakes = 0;
  Timer? _calmDown;
  final _watched = <TextEditingController, VoidCallback>{};
  final _secrets = <FocusNode, VoidCallback>{};
  bool _disposed = false;

  UniFeeling get feeling => _feeling;

  /// Uni's eyes are shut while a password field has focus.
  bool get eyesShut => _secretFocused;

  /// With the password shown, Uni opens one eye to peek.
  bool get peeking => _secretFocused && _revealed;

  /// Goes up on every keystroke, for a little hop.
  int get hops => _hops;

  /// Goes up on every mistake, for a head shake.
  int get shakes => _shakes;

  /// Reacts to typing and deleting in [controller].
  void watch(TextEditingController controller) {
    var last = controller.text;
    void listener() {
      final now = controller.text;
      if (now.length > last.length) {
        typed();
      } else if (now.length < last.length) {
        deleted(emptied: now.isEmpty);
      }
      last = now;
    }

    controller.addListener(listener);
    _watched[controller] = listener;
  }

  /// Shuts Uni's eyes while [focus] (a password field) has focus.
  void watchSecret(FocusNode focus) {
    void listener() {
      if (_secretFocused == focus.hasFocus) return;
      _secretFocused = focus.hasFocus;
      notifyListeners();
    }

    focus.addListener(listener);
    _secrets[focus] = listener;
  }

  /// The password is shown ([shown]) or hidden again.
  void revealed(bool shown) {
    if (_revealed == shown) return;
    _revealed = shown;
    notifyListeners();
  }

  void typed() {
    _hops++;
    _feel(UniFeeling.thrilled, const Duration(milliseconds: 1400));
  }

  void deleted({required bool emptied}) {
    _feel(
      emptied ? UniFeeling.crushed : UniFeeling.sad,
      Duration(milliseconds: emptied ? 2600 : 1600),
    );
  }

  /// The form was sent with a mistake, or the server said no.
  void wrong() {
    _shakes++;
    _feel(UniFeeling.sulky, const Duration(milliseconds: 2400));
  }

  void _feel(UniFeeling feeling, Duration hold) {
    _feeling = feeling;
    _calmDown?.cancel();
    _calmDown = Timer(hold, () {
      if (_disposed) return;
      _feeling = UniFeeling.calm;
      notifyListeners();
    });
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _calmDown?.cancel();
    for (final MapEntry(:key, :value) in _watched.entries) {
      key.removeListener(value);
    }
    for (final MapEntry(:key, :value) in _secrets.entries) {
      key.removeListener(value);
    }
    super.dispose();
  }
}

/// Uni acting out [reactions]: the face eases between feelings, Uni hops on
/// keystrokes, sinks and tilts when sad, and shakes its head when sulking.
class ReactiveUni extends StatefulWidget {
  const ReactiveUni({super.key, required this.reactions, this.size = 112, this.mood = UniMood.happy});

  final UniReactions reactions;
  final double size;

  /// Uni's resting look on this screen.
  final UniMood mood;

  /// The face Uni shows for each state, exposed for tests.
  static UniFace faceFor(UniReactions r) {
    final shutLeft = r.eyesShut ? 1.0 : 0.0;
    final shutRight = r.eyesShut && !r.peeking ? 1.0 : 0.0;
    return switch (r.feeling) {
      UniFeeling.calm => UniFace(shutLeft: shutLeft, shutRight: shutRight),
      UniFeeling.thrilled => UniFace(joy: 1, shutLeft: shutLeft, shutRight: shutRight),
      UniFeeling.sad => UniFace(sorrow: 0.65, shutLeft: shutLeft, shutRight: shutRight),
      UniFeeling.crushed => UniFace(sorrow: 1, tear: 1, shutLeft: shutLeft, shutRight: shutRight),
      // Sulking, Uni opens its eyes to glare at the mistake.
      UniFeeling.sulky => const UniFace(pout: 1),
    };
  }

  @override
  State<ReactiveUni> createState() => _ReactiveUniState();
}

class _ReactiveUniState extends State<ReactiveUni> with TickerProviderStateMixin {
  late final AnimationController _blend = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
    value: 1,
  );
  late final AnimationController _hop = AnimationController(vsync: this, duration: const Duration(milliseconds: 420));
  late final AnimationController _shake = AnimationController(vsync: this, duration: const Duration(milliseconds: 760));
  late final _tick = Listenable.merge([_blend, _hop, _shake]);

  late UniFace _from = ReactiveUni.faceFor(widget.reactions);
  late UniFace _to = _from;
  late int _hops = widget.reactions.hops;
  late int _shakes = widget.reactions.shakes;

  UniFace get _face => UniFace.lerp(_from, _to, Curves.easeOutCubic.transform(_blend.value));

  @override
  void initState() {
    super.initState();
    widget.reactions.addListener(_react);
  }

  @override
  void didUpdateWidget(ReactiveUni old) {
    super.didUpdateWidget(old);
    if (old.reactions != widget.reactions) {
      old.reactions.removeListener(_react);
      widget.reactions.addListener(_react);
      _react();
    }
  }

  @override
  void dispose() {
    widget.reactions.removeListener(_react);
    _blend.dispose();
    _hop.dispose();
    _shake.dispose();
    super.dispose();
  }

  void _react() {
    final r = widget.reactions;
    final motion = MotionScope.of(context);
    final target = ReactiveUni.faceFor(r);
    if (target != _to) {
      _from = _face;
      _to = target;
      motion ? _blend.forward(from: 0) : _blend.value = 1;
    }
    if (r.hops != _hops) {
      _hops = r.hops;
      // Fast typing keeps Uni bouncing without restarting every hop.
      if (motion && !(_hop.isAnimating && _hop.value < 0.6)) _hop.forward(from: 0);
    }
    if (r.shakes != _shakes) {
      _shakes = r.shakes;
      HapticFeedback.mediumImpact();
      if (motion) _shake.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _tick,
      builder: (context, _) {
        final face = _face;
        // A resting wink melts away as another feeling takes over.
        final winking = widget.mood == UniMood.wink;
        final busy = math.max(face.joy, math.max(face.sorrow, face.pout));
        final hop = math.sin(math.pi * _hop.value);
        final s = _shake.value;
        final swing = math.sin(s * math.pi * 6) * (1 - s);
        return Transform.translate(
          // Hop up on keystrokes, sink a little when sad, shake side to side.
          offset: Offset(9 * swing, -10 * hop + 5 * face.sorrow),
          child: Transform.rotate(
            angle: 0.12 * swing - 0.08 * face.sorrow,
            child: Transform.scale(
              scaleX: 1 - 0.04 * hop,
              scaleY: 1 + 0.06 * hop - 0.03 * face.sorrow,
              alignment: Alignment.bottomCenter,
              child: Uni(
                size: widget.size,
                mood: winking ? UniMood.happy : widget.mood,
                wink: winking ? 1 - busy : 0,
                face: face,
              ),
            ),
          ),
        );
      },
    );
  }
}
