import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'models.dart';

SupabaseClient get db => Supabase.instance.client;

String friendlyError(Object e) {
  if (e is PostgrestException) return e.message;
  if (e is AuthException) return e.message;
  return 'Terjadi kesalahan. Periksa koneksi internet lalu coba lagi.';
}

/// Dengarkan perubahan tabel secara realtime. Panggil `db.removeChannel(ch)` di dispose.
RealtimeChannel listenTable(String table, VoidCallback onChange, {String? hostId}) {
  final ch = db.channel('rt-$table-${DateTime.now().microsecondsSinceEpoch}');
  ch
      .onPostgresChanges(
        event: PostgresChangeEvent.all,
        schema: 'public',
        table: table,
        filter: hostId == null
            ? null
            : PostgresChangeFilter(
                type: PostgresChangeFilterType.eq,
                column: 'host_id',
                value: hostId,
              ),
        callback: (_) => onChange(),
      )
      .subscribe();
  return ch;
}

class Api {
  // ---------- Publik (tamu) ----------
  static Future<List<Host>> hosts() async {
    final rows = await db.rpc('list_hosts') as List<dynamic>;
    return rows.map((e) => Host.fromMap(Map<String, dynamic>.from(e as Map))).toList();
  }

  static Future<String> createVisit({
    required String name,
    required String company,
    required String phone,
    required VisitPurpose purpose,
    required String hostId,
    required String note,
    required String consentVersion,
  }) async {
    final res = await db.rpc('create_visit', params: {
      'p_name': name,
      'p_company': company,
      'p_phone': phone,
      'p_purpose': purpose.name,
      'p_host_id': hostId,
      'p_note': note,
      'p_consent': true,
      'p_consent_version': consentVersion,
    });
    return (res as Map)['id'] as String;
  }

  static Future<Visit?> getVisit(String id) async {
    final res = await db.rpc('get_visit', params: {'p_id': id});
    if (res == null) return null;
    return Visit.fromMap(Map<String, dynamic>.from(res as Map));
  }

  // ---------- Staf ----------
  static Future<List<Visit>> visitsToday({String? hostId}) async {
    final now = DateTime.now();
    final from = DateTime(now.year, now.month, now.day).toUtc().toIso8601String();
    final base = db
        .from('visits')
        .select('*, host:profiles!host_id(full_name, job_title, department)')
        .gte('check_in_at', from);
    final rows = await (hostId == null ? base : base.eq('host_id', hostId))
        .order('check_in_at', ascending: false);
    return rows.map((e) => Visit.fromMap(e)).toList();
  }

  static Future<void> setStatus(String id, String status) async {
    await db.rpc('set_visit_status', params: {'p_id': id, 'p_status': status});
  }

  static Future<List<AppNotification>> notifications() async {
    final rows = await db
        .from('notifications')
        .select('*, visit:visits(pass_code, guest_name, company, status)')
        .order('created_at', ascending: false)
        .limit(50);
    return rows.map((e) => AppNotification.fromMap(e)).toList();
  }

  static Future<void> markRead(String id) async {
    await db.from('notifications').update({'read': true}).eq('id', id);
  }

  static Future<void> markAllRead() async {
    await db.from('notifications').update({'read': true}).eq('read', false);
  }

  // ---------- Admin: kelola staf ----------
  static Future<List<Profile>> profiles() async {
    final rows = await db.from('profiles').select().order('full_name');
    return rows.map((e) => Profile.fromMap(e)).toList();
  }

  static Future<void> updateProfile(
    String id, {
    required String fullName,
    required String jobTitle,
    required String department,
    required String phone,
    required String role,
    required bool active,
  }) async {
    await db.from('profiles').update({
      'full_name': fullName,
      'job_title': jobTitle,
      'department': department,
      'phone': phone.isEmpty ? null : phone,
      'role': role,
      'active': active,
    }).eq('id', id);
  }
}
