import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'config.dart';
import 'theme.dart';
import 'ui.dart';

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width > 980;
    return AppShell(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          _Hero(wide: wide),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: wide ? 48 : 18, vertical: 28),
            child: Column(
              children: [
                _Problems(wide: wide),
                const SizedBox(height: 36),
                _Steps(wide: wide),
                const SizedBox(height: 36),
                const _CtaBand(),
                const SizedBox(height: 24),
                Text('${AppConfig.companyName} · GuestFlow',
                    style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                const SizedBox(height: 18),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.wide});
  final bool wide;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(wide ? 48 : 18, 36, wide ? 48 : 18, 44),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF071A1C), Color(0xFF0F3D3A), Color(0xFF134E4A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.gold.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: AppColors.gold.withValues(alpha: 0.4)),
            ),
            child: const Text('Solusi lobby modern untuk perusahaan',
                style: TextStyle(color: AppColors.goldSoft, fontWeight: FontWeight.w700, fontSize: 12)),
          ),
          const SizedBox(height: 18),
          Text(
            'Tamu datang.\nData rapi.\nOrang yang dituju langsung tahu.',
            style: GoogleFonts.plusJakartaSans(
              fontSize: wide ? 48 : 34,
              height: 1.08,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              letterSpacing: -1.2,
            ),
          ),
          const SizedBox(height: 16),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620),
            child: const Text(
              'GuestFlow mengganti buku tamu dan spreadsheet terpisah dengan check-in digital, rekap otomatis, dan notifikasi ke karyawan — dalam hitungan detik.',
              style: TextStyle(color: Colors.white70, fontSize: 16, height: 1.5),
            ),
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              GlowButton(
                label: 'Check-in tamu',
                icon: Icons.how_to_reg_rounded,
                onTap: () => context.go('/check-in'),
              ),
              GlowButton(
                label: 'Masuk staf',
                filled: false,
                icon: Icons.lock_outline,
                onTap: () => context.go('/login'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          const Wrap(
            spacing: 24,
            runSpacing: 8,
            children: [
              _Metric(value: '< 30 dtk', label: 'Waktu registrasi'),
              _Metric(value: 'Realtime', label: 'Status & notifikasi'),
              _Metric(value: '3 peran', label: 'Tamu · Admin · Karyawan'),
            ],
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value,
            style: GoogleFonts.plusJakartaSans(
                color: AppColors.goldSoft, fontWeight: FontWeight.w800, fontSize: 22)),
        Text(label, style: const TextStyle(color: Colors.white60, fontSize: 12)),
      ],
    );
  }
}

class _Problem {
  const _Problem(this.no, this.title, this.problem, this.solution, this.icon);
  final String no;
  final String title;
  final String problem;
  final String solution;
  final IconData icon;
}

class _Problems extends StatelessWidget {
  const _Problems({required this.wide});
  final bool wide;

  static const _items = [
    _Problem('01', 'Antrean saat registrasi',
        'Tamu mengisi buku tamu manual, sehingga proses penerimaan lambat.',
        'Form digital 3 langkah, selesai di bawah 30 detik tanpa antre.', Icons.timer_outlined),
    _Problem('02', 'Data tamu tidak terorganisasi',
        'Pencatatan di buku atau spreadsheet terpisah sulit dicari dan direkap.',
        'Satu dashboard: cari nama, filter status, lihat rekap hari ini.', Icons.folder_off_outlined),
    _Problem('03', 'Kedatangan tidak tersampaikan',
        'Karyawan yang dituju belum tentu tahu tamunya sudah tiba.',
        'Notifikasi langsung masuk ke karyawan yang dituju.', Icons.notifications_off_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final cards = [for (final p in _items) _ProblemCard(p: p)];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Problem yang sering terjadi di lobby perusahaan',
            style: GoogleFonts.plusJakartaSans(
                fontSize: 28, fontWeight: FontWeight.w800, letterSpacing: -0.6)),
        const SizedBox(height: 8),
        const Text('GuestFlow dirancang untuk tiga titik nyeri ini.',
            style: TextStyle(color: AppColors.muted, height: 1.5)),
        const SizedBox(height: 20),
        if (wide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < cards.length; i++) ...[
                if (i > 0) const SizedBox(width: 16),
                Expanded(child: cards[i]),
              ],
            ],
          )
        else
          Column(children: [for (final c in cards) ...[c, const SizedBox(height: 12)]]),
      ],
    );
  }
}

class _ProblemCard extends StatelessWidget {
  const _ProblemCard({required this.p});
  final _Problem p;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Text(p.no, style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.w800)),
            const Spacer(),
            Icon(p.icon, color: AppColors.teal),
          ]),
          const SizedBox(height: 12),
          Text(p.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
          const SizedBox(height: 8),
          Text(p.problem, style: const TextStyle(color: AppColors.muted, height: 1.45)),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppColors.mist, borderRadius: BorderRadius.circular(14)),
            child: Text('Solusi: ${p.solution}',
                style: const TextStyle(height: 1.4, fontWeight: FontWeight.w600, fontSize: 13)),
          ),
        ],
      ),
    );
  }
}

class _Steps extends StatelessWidget {
  const _Steps({required this.wide});
  final bool wide;

  static const _steps = [
    ('1', 'Tamu check-in', 'Isi nama, perusahaan, tujuan, dan orang yang ditemui.'),
    ('2', 'Admin memantau', 'Resepsionis melihat antrean live, menerima tamu, dan merekap data.'),
    ('3', 'Karyawan diberi tahu', 'Host mendapat notifikasi bahwa tamunya sudah tiba di lobby.'),
  ];

  @override
  Widget build(BuildContext context) {
    Widget step((String, String, String) s) => Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.05), borderRadius: BorderRadius.circular(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: AppColors.gold,
                child: Text(s.$1,
                    style: const TextStyle(color: AppColors.ink, fontWeight: FontWeight.w800)),
              ),
              const SizedBox(height: 10),
              Text(s.$2, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text(s.$3, style: const TextStyle(color: Colors.white60, height: 1.4, fontSize: 13)),
            ],
          ),
        );

    return SurfaceCard(
      color: AppColors.ink,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Alur kerja',
              style: TextStyle(color: AppColors.goldSoft, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text('Dari pendaftaran sampai tamu diterima — tanpa sistem rumit.',
              style: GoogleFonts.plusJakartaSans(
                  color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
          const SizedBox(height: 20),
          if (wide)
            Row(children: [
              for (var i = 0; i < _steps.length; i++) ...[
                if (i > 0) const SizedBox(width: 12),
                Expanded(child: step(_steps[i])),
              ],
            ])
          else
            Column(children: [for (final s in _steps) ...[step(s), const SizedBox(height: 10)]]),
        ],
      ),
    );
  }
}

class _CtaBand extends StatelessWidget {
  const _CtaBand();

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      color: const Color(0xFF123C38),
      child: LayoutBuilder(builder: (context, c) {
        final row = c.maxWidth > 640;
        final text = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Siap menerima tamu pertama Anda?',
                style: GoogleFonts.plusJakartaSans(
                    color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            const Text('Mulai dari sisi tamu, atau masuk sebagai staf untuk mengelola antrean.',
                style: TextStyle(color: Colors.white70)),
          ],
        );
        final actions = Wrap(spacing: 10, runSpacing: 10, children: [
          GlowButton(label: 'Mulai sebagai tamu', onTap: () => context.go('/check-in')),
          GlowButton(label: 'Masuk staf', filled: false, onTap: () => context.go('/login')),
        ]);
        if (row) return Row(children: [Expanded(child: text), actions]);
        return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [text, const SizedBox(height: 16), actions]);
      }),
    );
  }
}
