import 'package:flutter/foundation.dart';

/// One mistake in the learner's sentence. [wrong] is the exact text they said;
/// [noteVi] explains it in Vietnamese.
@immutable
class Correction {
  const Correction({required this.wrong, required this.fix, required this.noteVi});

  final String wrong;
  final String fix;
  final String noteVi;

  @override
  bool operator ==(Object other) =>
      other is Correction && other.wrong == wrong && other.fix == fix && other.noteVi == noteVi;

  @override
  int get hashCode => Object.hash(wrong, fix, noteVi);
}
