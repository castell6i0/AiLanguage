import 'dart:async';
import 'dart:js_interop';

import '../../../../core/error/failure.dart';
import '../../domain/services/speech_to_text_service.dart';

/// `window.aiLanguageStt` from web/moonshine_bridge.js.
@JS('aiLanguageStt')
external _Bridge? get _bridge;

extension type _Bridge(JSObject _) implements JSObject {
  external JSPromise<JSAny?> warmUp();
  external JSPromise<JSAny?> start();
  external JSPromise<JSString> stop();
  external set onLevel(JSFunction fn);
  external set onSilence(JSFunction fn);
}

/// Speech to text with MoonshineJS, running in the browser.
class MoonshineWebStt implements SpeechToTextService {
  MoonshineWebStt() {
    _bridge
      ?..onLevel = ((JSNumber v) => _level.add(v.toDartDouble)).toJS
      ..onSilence = (() => _silence.add(null)).toJS;
  }

  final _level = StreamController<double>.broadcast();
  final _silence = StreamController<void>.broadcast();

  _Bridge get _js => _bridge ?? (throw const SpeechFailure(SpeechError.unsupported, 'bridge not loaded'));

  @override
  Future<void> warmUp() => _call(() => _js.warmUp().toDart);

  @override
  Future<void> start() => _call(() => _js.start().toDart);

  @override
  Future<String> stop() async => (await _call(() => _js.stop().toDart)).toDart;

  @override
  Stream<double> get level => _level.stream;

  @override
  Stream<void> get silence => _silence.stream;

  static Future<T> _call<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on SpeechFailure {
      rethrow;
    } catch (e) {
      final s = e.toString();
      throw SpeechFailure(switch (s) {
        _ when s.contains('micDenied') => SpeechError.micDenied,
        _ when s.contains('modelLoad') => SpeechError.modelLoad,
        _ => SpeechError.unsupported,
      }, s);
    }
  }
}

SpeechToTextService createPlatformStt() => MoonshineWebStt();
