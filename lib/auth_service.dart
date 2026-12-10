import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'api.dart';
import 'models.dart';

/// Status login staf (admin / host). Tamu tidak perlu login.
class AuthService extends ChangeNotifier {
  Profile? profile;
  StreamSubscription<AuthState>? _sub;

  Future<void> init() async {
    await _load();
    _sub = db.auth.onAuthStateChange.listen((data) {
      if (data.event == AuthChangeEvent.signedOut && profile != null) {
        profile = null;
        notifyListeners();
      }
    });
  }

  Future<void> _load() async {
    final user = db.auth.currentUser;
    if (user == null) {
      profile = null;
      return;
    }
    try {
      final row = await db.from('profiles').select().eq('id', user.id).maybeSingle();
      final p = row == null ? null : Profile.fromMap(row);
      if (p == null || !p.active) {
        await db.auth.signOut();
        profile = null;
      } else {
        profile = p;
      }
    } catch (_) {
      profile = null;
    }
  }

  /// Mengembalikan pesan error, atau null jika sukses.
  Future<String?> signIn(String email, String password) async {
    try {
      await db.auth.signInWithPassword(email: email.trim(), password: password);
      await _load();
      notifyListeners();
      if (profile == null) {
        return 'Akun ini belum terdaftar sebagai staf atau sudah dinonaktifkan.';
      }
      return null;
    } on AuthException catch (e) {
      return e.message;
    } catch (_) {
      return 'Tidak bisa terhubung. Periksa koneksi internet.';
    }
  }

  Future<void> signOut() async {
    await db.auth.signOut();
    profile = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }
}

final authService = AuthService();
