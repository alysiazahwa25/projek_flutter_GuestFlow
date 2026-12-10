/// ISI DUA BARIS PERTAMA dari Supabase Dashboard → Project Settings → API.
/// (anon / publishable key memang aman ditaruh di aplikasi; keamanan dijaga RLS di database.)
class AppConfig {
  static const supabaseUrl = 'https://bwkpfluktfvggxxqjvrn.supabase.co';
  static const supabaseAnonKey = 'sb_publishable_4qx7gotcyoK_qktXFxRE7g_oS_F2ECQ';
  
  static const companyName = 'PT Harmoni Nusantara';
  static const lobbyName = 'Lobby Utama · Lantai 1';

  /// Naikkan versi ini kalau teks persetujuan diubah.
  static const consentVersion = '2026-11-v1';
  static const retentionDays = 90;
}
