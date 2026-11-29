import 'package:flutter/foundation.dart';

import '../result/result.dart';
import 'failure.dart';

Future<Result<T>> guard<T>(Future<T> Function() run, Failure Function(Object error) mapError) async {
  try {
    return Ok(await run());
  } on Failure catch (f) {
    return Err(f);
  } catch (e) {
    final failure = looksOffline(e) ? NetworkFailure(e.toString()) : mapError(e);
    debugPrint('guard: $failure');
    return Err(failure);
  }
}

bool looksOffline(Object error) {
  final s = error.toString();
  return s.contains('SocketException') ||
      s.contains('ClientException') ||
      s.contains('Failed host lookup') ||
      s.contains('XMLHttpRequest');
}
