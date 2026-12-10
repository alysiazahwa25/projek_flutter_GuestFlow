import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'api.dart';
import 'auth_service.dart';
import 'models.dart';
import 'theme.dart';
import 'ui.dart';
import 'utils.dart';

/// Admin mengatur peran (admin / host), data karyawan, nomor WhatsApp, dan status aktif.
/// Akun login baru dibuat di Supabase Dashboard → Authentication → Users → Add user.
class StaffPage extends StatefulWidget {
  const StaffPage({super.key});

  @override
  State<StaffPage> createState() => _StaffPageState();
}

class _StaffPageState extends State<StaffPage> {
  List<Profile> _items = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final rows = await Api.profiles();
      if (!mounted) return;
      setState(() {
        _items = rows;
        _loading = false;
        _error = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = friendlyError(e);
      });
    }
  }

  Future<void> _edit(Profile p) async {
    final name = TextEditingController(text: p.fullName);
    final title = TextEditingController(text: p.jobTitle);
    final dept = TextEditingController(text: p.department);
    final phone = TextEditingController(text: p.phone ?? '');
    var role = p.role;
    var active = p.active;
    final isSelf = p.id == authService.profile?.id;
    String? formError;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Ubah staf'),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(controller: name, decoration: const InputDecoration(labelText: 'Nama lengkap')),
                  const SizedBox(height: 10),
                  TextField(controller: title, decoration: const InputDecoration(labelText: 'Jabatan')),
                  const SizedBox(height: 10),
                  TextField(controller: dept, decoration: const InputDecoration(labelText: 'Divisi / departemen')),
                  const SizedBox(height: 10),
                  TextField(
                    controller: phone,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                        labelText: 'Nomor WhatsApp (untuk notifikasi)', hintText: '0812xxxxxxxx'),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: role,
                    decoration: const InputDecoration(labelText: 'Peran'),
                    items: const [
                      DropdownMenuItem(value: 'host', child: Text('Karyawan (host)')),
                      DropdownMenuItem(value: 'admin', child: Text('Admin / resepsionis')),
                    ],
                    onChanged: isSelf ? null : (v) => setLocal(() => role = v ?? role),
                  ),
                  SwitchListTile(
                    value: active,
                    onChanged: isSelf ? null : (v) => setLocal(() => active = v),
                    title: const Text('Akun aktif'),
                    subtitle: const Text('Nonaktif = tidak bisa login dan tidak muncul di daftar tamu.'),
                    contentPadding: EdgeInsets.zero,
                  ),
                  if (formError != null)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(formError!, style: const TextStyle(color: Color(0xFFB42318))),
                    ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
            FilledButton(
              onPressed: () {
                if (name.text.trim().isEmpty) {
                  setLocal(() => formError = 'Nama wajib diisi');
                  return;
                }
                if (phone.text.trim().isNotEmpty && !isValidPhone(phone.text)) {
                  setLocal(() => formError = 'Nomor HP tidak valid');
                  return;
                }
                Navigator.pop(ctx, true);
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );

    if (saved != true) return;
    try {
      await Api.updateProfile(
        p.id,
        fullName: name.text.trim(),
        jobTitle: title.text.trim(),
        department: dept.text.trim(),
        phone: phone.text.trim().isEmpty ? '' : normalizePhone(phone.text),
        role: role,
        active: active,
      );
      await _load();
      if (mounted) showMessage(context, 'Data staf disimpan.');
    } catch (e) {
      if (mounted) showMessage(context, friendlyError(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width > 980;
    return AppShell(
      child: ListView(
        padding: EdgeInsets.symmetric(horizontal: wide ? 36 : 16, vertical: 22),
        children: [
          Text('Kelola staf',
              style: GoogleFonts.plusJakartaSans(
                  fontSize: 32, fontWeight: FontWeight.w800, letterSpacing: -0.7)),
          const SizedBox(height: 6),
          const Text(
            'Atur siapa admin dan siapa karyawan (host). Akun login baru dibuat di '
            'Supabase Dashboard → Authentication → Users → Add user, lalu muncul di sini untuk dilengkapi.',
            style: TextStyle(color: AppColors.muted, height: 1.5),
          ),
          const SizedBox(height: 16),
          if (_loading)
            const Padding(
                padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator()))
          else if (_error != null)
            SurfaceCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(_error!, style: const TextStyle(color: Color(0xFFB42318))),
                  TextButton(onPressed: _load, child: const Text('Coba lagi')),
                ],
              ),
            )
          else
            for (final p in _items)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SurfaceCard(
                  padding: const EdgeInsets.all(14),
                  color: p.active ? Colors.white : const Color(0xFFF1F3F2),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: p.isAdmin ? AppColors.gold : AppColors.ink,
                        child: Text(initialsOf(p.fullName),
                            style: TextStyle(
                                color: p.isAdmin ? AppColors.ink : Colors.white,
                                fontWeight: FontWeight.w700)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.fullName.isEmpty ? '(belum diisi)' : p.fullName,
                                style: const TextStyle(fontWeight: FontWeight.w800)),
                            Text(
                              [p.jobTitle, p.department].where((e) => e.isNotEmpty).join(' · '),
                              style: const TextStyle(color: AppColors.muted, fontSize: 12),
                            ),
                            Text(
                              p.phone == null ? 'Belum ada nomor WA' : 'WA: ${p.phone}',
                              style: const TextStyle(color: AppColors.muted, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(p.isAdmin ? 'Admin' : 'Karyawan',
                              style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: p.isAdmin ? AppColors.waiting : AppColors.teal)),
                          if (!p.active)
                            const Text('Nonaktif',
                                style: TextStyle(color: AppColors.muted, fontSize: 12)),
                        ],
                      ),
                      IconButton(
                        tooltip: 'Ubah',
                        onPressed: () => _edit(p),
                        icon: const Icon(Icons.edit_outlined),
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
