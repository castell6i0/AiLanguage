import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app.dart';
import 'core/config/backend_mode.dart';
import 'core/config/supabase_config.dart';
import 'core/di/core_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final backend = await _connectBackend();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        backendModeProvider.overrideWithValue(backend),
      ],
      child: const AiLanguageApp(),
    ),
  );
}

Future<BackendMode> _connectBackend() async {
  if (!SupabaseConfig.isConfigured) {
    debugPrint('Supabase not configured, running in local mode');
    return BackendMode.local;
  }
  await Supabase.initialize(url: SupabaseConfig.url, publishableKey: SupabaseConfig.publishableKey);
  return BackendMode.supabase;
}
