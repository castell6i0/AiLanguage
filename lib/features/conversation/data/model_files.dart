// The speech models ship inside the APK; sherpa-onnx needs real files, so Android unpacks them once and returns the folder.
import 'package:flutter/services.dart';

Future<String> modelFiles(String name) async =>
    (await const MethodChannel('ailanguage/models').invokeMethod<String>('unpack', name))!;
