import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'api.dart';
import 'auth_service.dart';
import 'config.dart';
import 'models.dart';
import 'theme.dart';
import 'ui.dart';
import 'utils.dart';

class TicketPage extends StatefulWidget {
  const TicketPage({super.key, required this.visitId});
  final String visitId;

  @override
  State<TicketPage> createState() => _TicketPageState();
}

class _TicketPageState extends State<TicketPage> {
  Visit? _visit;
  bool _loading = true;
  String? _error;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _load();
    // Tiket dibuka oleh tamu (tanpa login) → pakai polling ringan tiap 5 detik.
    _timer = Timer.periodic(const Duration(seconds: 5), (_) => _load(silent: true));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _load({bool silent = false}) async {
    try {
      final v = await Api.getVisit(widget.visitId);
      if (!mounted) return;
      setState(() {
        _visit = v;
        _loading = false;
        _error = null;
      });
      if (v?.status == GuestStatus.completed) _timer?.cancel();
    } catch (e) {
      if (!mounted || silent) return;
      setState(() {
        _loading = false;
        _error = friendlyError(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width > 860;

    if (_loading) {
      return const AppShell(child: Center(child: CircularProgressIndicator()));
    }
    final v = _visit;
    if (v == null) {
      return AppShell(
        child: Center(
          child: SurfaceCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Tiket tidak ditemukan', style: TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Text(_error ?? 'Silakan check-in ulang dari halaman tamu.'),
                const SizedBox(height: 16),
                GlowButton(label: 'Ke check-in', onTap: () => context.go('/check-in')),
              ],
            ),
          ),
        ),
      );
    }

    final message = switch (v.status) {
      GuestStatus.waiting =>
        '${v.hostName} sudah diberi tahu. Mohon menunggu di ${AppConfig.lobbyName}.',
      GuestStatus.accepted =>
        'Anda sudah diterima. Silakan menemui ${v.hostName} / ikuti arahan resepsionis.',
      GuestStatus.completed =>
        'Kunjungan selesai. Terima kasih telah berkunjung ke ${AppConfig.companyName}.',
    };

    return AppShell(
      child: ListView(
        padding: EdgeInsets.symmetric(horizontal: wide ? 48 : 18, vertical: 24),
        children: [
          Text('Tiket kunjungan',
              style: GoogleFonts.plusJakartaSans(
                  fontSize: 32, fontWeight: FontWeight.w800, letterSpacing: -0.7)),
          const SizedBox(height: 6),
          Text(message, style: const TextStyle(color: AppColors.muted, height: 1.5)),
          const SizedBox(height: 20),
          if (wide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 6, child: _Pass(v: v)),
                const SizedBox(width: 18),
                Expanded(flex: 5, child: _Timeline(v: v)),
              ],
            )
          else
            Column(children: [_Pass(v: v), const SizedBox(height: 16), _Timeline(v: v)]),
          const SizedBox(height: 18),
          ListenableBuilder(
            listenable: authService,
            builder: (context, _) {
              final p = authService.profile;
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  if (p != null)
                    GlowButton(
                      label: 'Kembali ke dashboard',
                      filled: false,
                      icon: Icons.dashboard_outlined,
                      onTap: () => context.go(p.isAdmin ? '/admin' : '/host'),
                    ),
                  GlowButton(label: 'Daftar tamu lain', onTap: () => context.go('/check-in')),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _Pass extends StatelessWidget {
  const _Pass({required this.v});
  final Visit v;

  @override
  Widget build(BuildContext context) {
    Widget line(IconData icon, String text) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(children: [
            Icon(icon, color: Colors.white54, size: 18),
            const SizedBox(width: 8),
            Expanded(child: Text(text, style: const TextStyle(color: Colors.white70))),
          ]),
        );
    return SurfaceCard(
      color: AppColors.ink,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Expanded(
              child: Text(AppConfig.companyName,
                  style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w600)),
            ),
            StatusChip(status: v.status),
          ]),
          const SizedBox(height: 18),
          const Text('KODE TAMU',
              style: TextStyle(color: Colors.white54, fontSize: 11, letterSpacing: 1.4)),
          const SizedBox(height: 6),
          PassCodeBadge(code: v.passCode, large: true),
          const SizedBox(height: 22),
          Text(v.name,
              style: GoogleFonts.plusJakartaSans(
                  color: Colors.white, fontSize: 28, fontWeight: FontWeight.w800)),
          Text(v.company, style: const TextStyle(color: AppColors.goldSoft, fontSize: 16)),
          const SizedBox(height: 18),
          line(Icons.flag_outlined, v.purpose.label),
          line(Icons.person_outline, '${v.hostName} · ${v.hostDepartment}'),
          line(Icons.schedule, hm(v.checkInAt)),
          line(Icons.place_outlined, AppConfig.lobbyName),
        ],
      ),
    );
  }
}

class _Timeline extends StatelessWidget {
  const _Timeline({required this.v});
  final Visit v;

  @override
  Widget build(BuildContext context) {
    Widget item(String title, bool done, String sub) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(children: [
            Icon(done ? Icons.check_circle : Icons.radio_button_unchecked,
                color: done ? AppColors.teal : AppColors.line),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: done ? AppColors.ink : AppColors.muted)),
                  Text(sub, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                ],
              ),
            ),
          ]),
        );

    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Status kunjungan',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
          const SizedBox(height: 16),
          item('Check-in selesai', true, hm(v.checkInAt)),
          item('Host diberi tahu', true, 'Notifikasi ke ${v.hostName}'),
          item('Diterima', v.status != GuestStatus.waiting,
              v.acceptedAt == null ? 'Menunggu' : hm(v.acceptedAt)),
          item('Kunjungan selesai', v.status == GuestStatus.completed,
              v.completedAt == null ? 'Belum' : hm(v.completedAt)),
          if (v.status == GuestStatus.waiting) ...[
            const SizedBox(height: 4),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: const Color(0xFFFFF1D6), borderRadius: BorderRadius.circular(14)),
              child: const Text(
                'Anda dalam antrean. Layar ini otomatis berubah saat Anda diterima.',
                style: TextStyle(height: 1.4, fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
