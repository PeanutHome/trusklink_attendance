import 'package:flutter_dotenv/flutter_dotenv.dart';

abstract final class SupabaseConstants {
  static String get supabaseUrl => dotenv.env['SUPABASE_URL']!;
  static String get supabaseAnonKey => dotenv.env['SUPABASE_ANON_KEY']!;

  // Table names
  static const String profilesTable = 'profiles';
  static const String attendanceTable = 'attendance';
}
