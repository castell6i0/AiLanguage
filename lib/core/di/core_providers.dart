import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/backend_mode.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('Override sharedPreferencesProvider in main()'),
);

final backendModeProvider = Provider<BackendMode>(
  (ref) => throw UnimplementedError('Override backendModeProvider in main()'),
);

final supabaseClientProvider = Provider<SupabaseClient>((ref) => Supabase.instance.client);
