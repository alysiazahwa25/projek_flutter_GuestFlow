import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'auth_service.dart';
import 'models.dart';
import 'theme.dart';
import 'utils.dart';

void showMessage(BuildContext context, String text, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(text),
      behavior: SnackBarBehavior.floating,
      backgroundColor: error ? const Color(0xFFB42318) : AppColors.ink,
    ));
}

class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.light = false, this.compact = false});
  final bool light;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final title = light ? Colors.white : AppColors.ink;
    final sub = light ? Colors.white70 : AppColors.muted;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: compact ? 34 : 40,
          height: compact ? 34 : 40,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [AppColors.teal, AppColors.forest],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: const Icon(Icons.apartment_rounded, color: Colors.white, size: 20),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('GuestFlow',
                style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w800,
                    fontSize: compact ? 16 : 18,
                    color: title,
                    letterSpacing: -0.4)),
            if (!compact)
              Text('Penerimaan tamu digital',
                  style: TextStyle(fontSize: 11, color: sub, height: 1.1)),
          ],
        ),
      ],
    );
  }
}

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});
  final GuestStatus status;

  @override
  Widget build(BuildContext context) {
    final (color, bg) = switch (status) {
      GuestStatus.waiting => (AppColors.waiting, const Color(0xFFFFF1D6)),
      GuestStatus.accepted => (AppColors.accepted, const Color(0xFFD9F3EE)),
      GuestStatus.completed => (AppColors.done, const Color(0xFFE8EDF2)),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(999)),
      child: Text(status.label,
          style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12)),
    );
  }
}

class GlowButton extends StatelessWidget {
  const GlowButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.filled = true,
    this.enabled = true,
    this.loading = false,
  });
  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final bool filled;
  final bool enabled;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final active = enabled && !loading;
    final fg = filled ? Colors.white : AppColors.ink;
    return Opacity(
      opacity: active ? 1 : 0.5,
      child: Material(
        color: filled ? AppColors.ink : Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: active ? onTap : null,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: filled ? null : Border.all(color: AppColors.line),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (loading) ...[
                  SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2, color: fg)),
                  const SizedBox(width: 8),
                ] else if (icon != null) ...[
                  Icon(icon, size: 18, color: fg),
                  const SizedBox(width: 8),
                ],
                Text(label, style: TextStyle(color: fg, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(22),
    this.color,
  });
  final Widget child;
  final EdgeInsets padding;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.line.withValues(alpha: 0.8)),
        boxShadow: [
          BoxShadow(
              color: AppColors.ink.withValues(alpha: 0.05),
              blurRadius: 24,
              offset: const Offset(0, 10)),
        ],
      ),
      child: child,
    );
  }
}

class PassCodeBadge extends StatelessWidget {
  const PassCodeBadge({super.key, required this.code, this.large = false});
  final String code;
  final bool large;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: large ? 16 : 10, vertical: large ? 8 : 4),
      decoration: BoxDecoration(color: AppColors.ink, borderRadius: BorderRadius.circular(8)),
      child: Text(code,
          style: GoogleFonts.jetBrainsMono(
              color: AppColors.goldSoft,
              fontWeight: FontWeight.w700,
              fontSize: large ? 18 : 12,
              letterSpacing: 1.2)),
    );
  }
}

/// Kartu kunjungan yang dipakai di halaman admin dan karyawan.
class VisitCard extends StatelessWidget {
  const VisitCard({super.key, required this.visit, this.actions});
  final Visit visit;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      padding: const EdgeInsets.all(16),
      child: LayoutBuilder(builder: (context, c) {
        final compact = c.maxWidth < 640;
        final info = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                PassCodeBadge(code: visit.passCode),
                StatusChip(status: visit.status),
                Text(hm(visit.checkInAt), style: const TextStyle(fontWeight: FontWeight.w700)),
              ],
            ),
            const SizedBox(height: 8),
            Text(visit.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
            Text('${visit.company} · ${visit.purpose.label}',
                style: const TextStyle(color: AppColors.muted)),
            const SizedBox(height: 4),
            Text('Bertemu ${visit.hostName} (${visit.hostDepartment})',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
            if (visit.phone.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('Telp: ${visit.phone}',
                    style: const TextStyle(fontSize: 12, color: AppColors.muted)),
              ),
            if (visit.note.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('Catatan: ${visit.note}',
                    style: const TextStyle(fontSize: 12, color: AppColors.muted)),
              ),
          ],
        );
        if (actions == null) return info;
        if (compact) {
          return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [info, const SizedBox(height: 12), actions!]);
        }
        return Row(children: [Expanded(child: info), actions!]);
      }),
    );
  }
}

/// Tombol aksi untuk satu kunjungan (Terima / Selesai / Lihat tiket).
Widget visitActions(
  BuildContext context,
  Visit v,
  Future<void> Function(String id, String status) act,
) {
  return Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      if (v.status == GuestStatus.waiting)
        FilledButton.icon(
          onPressed: () => act(v.id, 'accepted'),
          icon: const Icon(Icons.how_to_reg, size: 18),
          label: const Text('Terima'),
        ),
      if (v.status != GuestStatus.completed)
        OutlinedButton.icon(
          onPressed: () => act(v.id, 'completed'),
          icon: const Icon(Icons.task_alt, size: 18),
          label: const Text('Selesai'),
        ),
      TextButton(
        onPressed: () => context.push('/ticket/${v.id}'),
        child: const Text('Lihat tiket'),
      ),
    ],
  );
}

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.child, this.dark = false});
  final Widget child;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: dark ? AppColors.ink : AppColors.cream,
      body: Column(children: [_TopBar(dark: dark), Expanded(child: child)]),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.dark});
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final path = GoRouterState.of(context).uri.path;
    return ListenableBuilder(
      listenable: authService,
      builder: (context, _) {
        final p = authService.profile;
        final links = <(String, String)>[
          ('Beranda', '/'),
          ('Check-in Tamu', '/check-in'),
          if (p != null && p.isAdmin) ...[('Admin Lobby', '/admin'), ('Kelola Staf', '/admin/staff')],
          if (p != null && !p.isAdmin) ('Notifikasi', '/host'),
        ];
        final fg = dark ? Colors.white : AppColors.ink;

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            color: dark ? const Color(0xFF0E2A2A) : AppColors.paper.withValues(alpha: 0.92),
            border: Border(bottom: BorderSide(color: dark ? Colors.white10 : AppColors.line)),
          ),
          child: SafeArea(
            bottom: false,
            child: LayoutBuilder(builder: (context, c) {
              final wide = c.maxWidth > 900;
              final action = p == null
                  ? OutlinedButton.icon(
                      onPressed: () => context.go('/login'),
                      style: OutlinedButton.styleFrom(
                          foregroundColor: fg,
                          side: BorderSide(color: dark ? Colors.white24 : AppColors.line)),
                      icon: const Icon(Icons.lock_outline, size: 18),
                      label: Text(wide ? 'Masuk staf' : 'Masuk'),
                    )
                  : OutlinedButton.icon(
                      onPressed: () async {
                        await authService.signOut();
                        if (context.mounted) context.go('/');
                      },
                      style: OutlinedButton.styleFrom(
                          foregroundColor: fg,
                          side: BorderSide(color: dark ? Colors.white24 : AppColors.line)),
                      icon: const Icon(Icons.logout, size: 18),
                      label: Text(wide ? 'Keluar (${p.fullName})' : 'Keluar'),
                    );
              return Row(
                children: [
                  InkWell(
                    onTap: () => context.go('/'),
                    child: BrandMark(light: dark, compact: !wide),
                  ),
                  const Spacer(),
                  if (wide)
                    for (final (label, to) in links)
                      TextButton(
                        onPressed: () {
                          if (path != to) context.go(to);
                        },
                        child: Text(label,
                            style: TextStyle(
                              color: dark
                                  ? (path == to ? AppColors.goldSoft : Colors.white70)
                                  : (path == to ? AppColors.teal : AppColors.muted),
                              fontWeight: path == to ? FontWeight.w800 : FontWeight.w600,
                            )),
                      )
                  else
                    PopupMenuButton<String>(
                      tooltip: 'Menu',
                      onSelected: (to) {
                        if (path != to) context.go(to);
                      },
                      itemBuilder: (_) => [
                        for (final (label, to) in links)
                          PopupMenuItem(value: to, child: Text(label)),
                      ],
                      icon: Icon(Icons.menu_rounded, color: fg),
                    ),
                  const SizedBox(width: 8),
                  action,
                ],
              );
            }),
          ),
        );
      },
    );
  }
}
