// The vocabulary topics, read once from the app's assets.
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/vocabulary_asset.dart';

final vocabularyProvider = FutureProvider((ref) => loadVocabulary(rootBundle));
