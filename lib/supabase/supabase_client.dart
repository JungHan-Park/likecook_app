import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseManager {
  // Supabase 초기화 (앱 시작 시 딱 1번 호출)
  static Future<void> initialize() async {
    await Supabase.initialize(
      url: 'https://rzhatqcmalvlkbnhrqta.supabase.co',
      anonKey:
          'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InJ6aGF0cWNtYWx2bGtibmhycXRhIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjMzNTgxNjQsImV4cCI6MjA3ODkzNDE2NH0.xcvqAEGTLEDC_ZcMdGLoUSliIfCTqFes0T7EzAKpxDQ',
    );
  }

  // 어디서든 이 client로 DB에 접근
  static SupabaseClient get client => Supabase.instance.client;
}
