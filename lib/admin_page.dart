import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'api.dart';
import 'config.dart';
import 'models.dart';
import 'theme.dart';
import 'ui.dart';

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  List<Visit> _all = [];
  bool _loading = true;
  String? _error;
  String _query = '';
  GuestStatus? _filter;
  RealtimeChannel? _channel;

  @override
  void initState() {
    super.initState();
    _load();
    _channel = listenTable('visits', _load);
  }

  @override
  void dispose() {
    final ch = _channel;
    if (ch != null) db.removeChannel(ch);
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final rows = await Api.visitsToday();
      if (!mounted) return;
      setState(() {
        _all = rows;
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

  Future<void> _act(String id, String status) async {
    try {
      await Api.setStatus(id, status);
      await _load();
    } catch (e) {
      if (mounted) showMessage(context, friendlyError(e), error: true);
    }
  }

  List<Visit> get _items {
    final q = _query.trim().toLowerCase();
    return _all.where((v) {
      if (_filter != null && v.status != _filter) return false;
      if (q.isEmpty) return true;
      return v.name.toLowerCase().contains(q) ||
          v.company.toLowerCase().contains(q) ||
          v.passCode.toLowerCase().contains(q) ||
          v.hostName.toLowerCase().contains(q) ||
          v.purpose.label.toLowerCase().contains(q);
    }).toList();
  }

  int _count(GuestStatus s) => _all.where((v) => v.status == s).length;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width > 1080;
    final items = _items;

    return AppShell(
      child: ListView(
        padding: EdgeInsets.symmetric(horizontal: wide ? 36 : 16, vertical: 22),
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Monitor admin',
                      style: GoogleFonts.plusJakartaSans(
                          fontSize: 32, fontWeight: FontWeight.w800, letterSpacing: -0.7)),
                  Text('${AppConfig.companyName} · ${AppConfig.lobbyName}',
                      style: const TextStyle(color: AppColors.muted)),
                ],
              ),
              TextButton.icon(
                onPressed: () => context.go('/admin/staff'),
                icon: const Icon(Icons.manage_accounts_outlined),
                label: const Text('Kelola staf'),
              ),
            ],
          ),
          const SizedBox(height: 18),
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
          else ...[
            _stats(),
            const SizedBox(height: 18),
            _filters(items.length),
            const SizedBox(height: 14),
            if (items.isEmpty)
              const SurfaceCard(
                  child: Text('Tidak ada tamu pada filter ini. Coba daftar tamu baru dari Check-in.'))
            else
              for (final v in items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: VisitCard(visit: v, actions: visitActions(context, v, _act)),
                ),
          ],
        ],
      ),
    );
  }

  Widget _stats() {
    return LayoutBuilder(builder: (context, c) {
      final cols = c.maxWidth > 900 ? 4 : 2;
      final stats = [
        ('Tamu hari ini', '${_all.length}', Icons.groups_2_outlined, AppColors.ink),
        ('Menunggu', '${_count(GuestStatus.waiting)}', Icons.hourglass_top_rounded, AppColors.waiting),
        ('Diterima', '${_count(GuestStatus.accepted)}', Icons.verified_outlined, AppColors.accepted),
        ('Selesai', '${_count(GuestStatus.completed)}', Icons.task_alt_rounded, AppColors.done),
      ];
      return GridView.count(
        crossAxisCount: cols,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 2.1,
        children: [
          for (final s in stats)
            SurfaceCard(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: s.$4.withValues(alpha: 0.12),
                    child: Icon(s.$3, color: s.$4),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(s.$2,
                              style: GoogleFonts.plusJakartaSans(
                                  fontSize: 26, fontWeight: FontWeight.w800, height: 1)),
                          Text(s.$1, style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      );
    });
  }

  Widget _filters(int count) {
    Widget chip(String label, GuestStatus? value) => FilterChip(
          selected: _filter == value,
          label: Text(label),
          selectedColor: AppColors.mist,
          onSelected: (_) => setState(() => _filter = value),
        );
    return SurfaceCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          LayoutBuilder(builder: (context, c) {
            final search = TextField(
              onChanged: (v) => setState(() => _query = v),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Cari nama, perusahaan, kode tamu, atau host…',
              ),
            );
            final chips = Wrap(spacing: 8, runSpacing: 8, children: [
              chip('Semua', null),
              chip('Menunggu', GuestStatus.waiting),
              chip('Diterima', GuestStatus.accepted),
              chip('Selesai', GuestStatus.completed),
            ]);
            if (c.maxWidth > 720) {
              return Row(children: [Expanded(child: search), const SizedBox(width: 12), chips]);
            }
            return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [search, const SizedBox(height: 10), chips]);
          }),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: Text('$count tamu ditemukan · diperbarui otomatis (realtime).',
                style: const TextStyle(color: AppColors.muted, fontSize: 12)),
          ),
        ],
      ),
    );
  }
}
