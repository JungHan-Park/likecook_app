import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseManager {
  static const String supabaseUrl = 'https://rzhatqcmalvlkbnhrqta.supabase.co';
  static const String supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InJ6aGF0cWNtYWx2bGtibmhycXRhIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjMzNTgxNjQsImV4cCI6MjA3ODkzNDE2NH0.xcvqAEGTLEDC_ZcMdGLoUSliIfCTqFes0T7EzAKpxDQ';

  static Future<void> init() async {
    await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);
  }

  static SupabaseClient get client => Supabase.instance.client;
}
