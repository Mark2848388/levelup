import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';

class SupabaseConfig {
  // Replace with your real Supabase project values
  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://your-project.supabase.co',
  );
  static const String anonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'your-anon-key',
  );

  static bool get isConfigured =>
      url != 'https://your-project.supabase.co' &&
      anonKey != 'your-anon-key';
}

class SupabaseService {
  static SupabaseClient? _client;
  static bool _initialized = false;
  static bool useMock = true; // fallback when not configured

  static Future<void> init() async {
    if (_initialized) return;
    try {
      if (SupabaseConfig.isConfigured) {
        await Supabase.initialize(
          url: SupabaseConfig.url,
          anonKey: SupabaseConfig.anonKey,
        );
        _client = Supabase.instance.client;
        useMock = false;
        debugPrint('Supabase initialized successfully');
      } else {
        debugPrint('Supabase not configured — using mock data');
        useMock = true;
      }
    } catch (e) {
      debugPrint('Supabase init error: $e — falling back to mock');
      useMock = true;
    }
    _initialized = true;
  }

  static SupabaseClient? get client => _client;
  static bool get isReady => _initialized && !useMock;
}
