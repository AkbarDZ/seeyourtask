import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:seeyourtask/core/constants/supabase_constants.dart';

class SupabaseService {
  const SupabaseService._();

  static bool _initialized = false;
  static bool get isInitialized => _initialized;

  static Future<void> initialize() async {
    if (!SupabaseConstants.isConfigured) {
      debugPrint('[SupabaseService] Using offline mock data mode (credentials not configured).');
      return;
    }

    try {
      await Supabase.initialize(
        url: SupabaseConstants.supabaseUrl,
        publishableKey: SupabaseConstants.supabaseAnonKey,
      );
      _initialized = true;
      debugPrint('[SupabaseService] Connected successfully to Supabase.');
    } catch (e) {
      debugPrint('[SupabaseService] Initialization failed: $e. Falling back to offline mode.');
    }
  }

  static SupabaseClient? get client {
    if (!_initialized) return null;
    return Supabase.instance.client;
  }
}
