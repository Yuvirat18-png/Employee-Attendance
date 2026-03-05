import 'package:flutter_dotenv/flutter_dotenv.dart';

class Env {
  static String get apiUrl =>
      dotenv.env['API_URL'] ?? 'http://localhost:5000';

  static String get supabaseUrl =>
      dotenv.env['SUPABASE_URL'] ?? 'https://aakbjfzztsbyywqbhjwz.supabase.co';

  static String get supabaseAnonKey =>
      dotenv.env['SUPABASE_ANON_KEY'] ??
      'sb_publishable_32Rv8yKa-PLd_uN0UCo60g_Xw-AilAI';
}
