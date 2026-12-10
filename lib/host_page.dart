import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'api.dart';
import 'auth_service.dart';
import 'models.dart';
import 'theme.dart';
import 'ui.dart';
import 'utils.dart';

/// Panel karyawan (host): hanya melihat notifikasi dan tamu miliknya sendiri.
class HostPage extends StatefulWidget {
  const HostPage({super.key});

  @override
  State<HostPage> createState() => _HostPageState();
}

class _HostPageState extends State<HostPage> {
  late final Profile _me = authService.profile!;
  List<AppNotification> _inbox = [];
  List<Visit> _mine = [];
  bool _loading = true;
  String? _error;
  bool _first = true;
  int _lastUnread = 0;
  RealtimeChannel? _chNotif;
  RealtimeChannel? _chVisit;

  @override
  void initState() {
    super.initState();
    _load();
    _chNotif = listenTable('notifications', _load, hostId: _me.id);
    _chVisit = listenTable('visits', _load, hostId: _me.id);
  }

  @override
  void dispose() {
    final a = _chNotif;
    final b = _chVisit;
    if (a != null) db.removeChannel(a);
    if (b != null) db.removeChannel(b);
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final n = await Api.notifications();
      final v = await Api.visitsToday(hostId: _me.id);
      if (!mounted) return;
      final unread = n.where((a) => !a.read).length;
      final hasNew = !_first && unread > _lastUnread;
      setState(() {
        _inbox = n;
        _mine = v;
        _loading = false;
        _error = null;
      });
      _lastUnread = unread;
      _first = false;
      if (hasNew) showMessage(context, '🔔 Ada tamu baru yang menunggu Anda di lobby');
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = friendlyError(e);
      });
    }
  }

  Future<void> _act(String id, String status) async {
    try {
      await Api.setStatus(id, status);
      await _load();
    } catch (e) {
      if (mounted) showMessage(context, friendlyError(e), error: true);
    }
  }

  Future<void> _read(String id) async {
    try {
      await Api.markRead(id);
      await _load();
    } catch (_) {}
  }

  Future<void> _readAll() async {
    try {
      await Api.markAllRead();
      await _load();
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width > 980;
    final inbox = _InboxCard(me: _me, items: _inbox, onRead: _read, onReadAll: _readAll);
    final mine = _MineCard(me: _me, visits: _mine, act: _act);

    return AppShell(
      child: ListView(
        padding: EdgeInsets.symmetric(horizontal: wide ? 36 : 16, vertical: 22),
        children: [
          Text('Notifikasi karyawan',
              style: GoogleFonts.plusJakartaSans(
                  fontSize: 32, fontWeight: FontWeight.w800, letterSpacing: -0.7)),
          const SizedBox(height: 6),
          Text('Halo ${_me.fullName}. Anda langsung tahu saat tamu Anda tiba — tanpa telepon resepsionis.',
              style: const TextStyle(color: AppColors.muted, height: 1.5)),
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
          else if (wide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 6, child: inbox),
                const SizedBox(width: 16),
                Expanded(flex: 5, child: mine),
              ],
            )
          else
            Column(children: [inbox, const SizedBox(height: 16), mine]),
        ],
      ),
    );
  }
}

class _InboxCard extends StatelessWidget {
  const _InboxCard({
    required this.me,
    required this.items,
    required this.onRead,
    required this.onReadAll,
  });
  final Profile me;
  final List<AppNotification> items;
  final Future<void> Function(String id) onRead;
  final Future<void> Function() onReadAll;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            const Expanded(
              child: Text('Kotak masuk',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
            ),
            if (items.any((a) => !a.read))
              TextButton(onPressed: onReadAll, child: const Text('Tandai dibaca')),
          ]),
          const SizedBox(height: 8),
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Text('Belum ada notifikasi.', style: TextStyle(color: AppColors.muted)),
            )
          else
            for (final a in items)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: InkWell(
                  onTap: () => onRead(a.id),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: a.read ? Colors.white : const Color(0xFFFFF7E0),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: a.read ? AppColors.line : AppColors.gold.withValues(alpha: 0.4)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          PassCodeBadge(code: a.passCode),
                          const SizedBox(width: 8),
                          StatusChip(status: a.status),
                          const Spacer(),
                          Text(hm(a.createdAt),
                              style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                        ]),
                        const SizedBox(height: 8),
                        Text('${a.guestName} · ${a.company}',
                            style: const TextStyle(fontWeight: FontWeight.w800)),
                        const SizedBox(height: 4),
                        Text(a.message, style: const TextStyle(height: 1.4, fontSize: 13)),
                      ],
                    ),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

class _MineCard extends StatelessWidget {
  const _MineCard({required this.me, required this.visits, required this.act});
  final Profile me;
  final List<Visit> visits;
  final Future<void> Function(String id, String status) act;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      color: AppColors.ink,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Tamu Anda hari ini',
              style: TextStyle(color: AppColors.goldSoft, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text(
            visits.isEmpty ? 'Belum ada tamu yang menemui Anda.' : '${visits.length} kunjungan tercatat.',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 20),
          ),
          const SizedBox(height: 14),
          for (final v in visits)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.06), borderRadius: BorderRadius.circular(14)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(v.name,
                              style: const TextStyle(
                                  color: Colors.white, fontWeight: FontWeight.w700)),
                          Text('${v.company} · ${v.purpose.label}',
                              style: const TextStyle(color: Colors.white60, fontSize: 12)),
                        ],
                      ),
                    ),
                    StatusChip(status: v.status),
                  ]),
                  const SizedBox(height: 8),
                  Wrap(spacing: 8, runSpacing: 6, children: [
                    if (v.status == GuestStatus.waiting)
                      FilledButton.icon(
                        onPressed: () => act(v.id, 'accepted'),
                        icon: const Icon(Icons.how_to_reg, size: 18),
                        label: const Text('Saya terima'),
                      ),
                    if (v.status != GuestStatus.completed)
                      OutlinedButton.icon(
                        onPressed: () => act(v.id, 'completed'),
                        style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white24)),
                        icon: const Icon(Icons.task_alt, size: 18),
                        label: const Text('Selesai'),
                      ),
                  ]),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
