import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'api.dart';
import 'config.dart';
import 'models.dart';
import 'theme.dart';
import 'ui.dart';
import 'utils.dart';

class CheckInPage extends StatefulWidget {
  const CheckInPage({super.key});

  @override
  State<CheckInPage> createState() => _CheckInPageState();
}

class _CheckInPageState extends State<CheckInPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _company = TextEditingController();
  final _phone = TextEditingController();
  final _note = TextEditingController();

  int _step = 0;
  VisitPurpose? _purpose;
  Host? _host;
  bool _consent = false;
  bool _submitting = false;
  String _hostQuery = '';
  late Future<List<Host>> _hosts = Api.hosts();

  @override
  void dispose() {
    _name.dispose();
    _company.dispose();
    _phone.dispose();
    _note.dispose();
    super.dispose();
  }

  bool get _step1Ok => _purpose != null && _host != null;

  void _next() {
    if (_step == 0) {
      if (!(_form.currentState?.validate() ?? false)) return;
      setState(() => _step = 1);
    } else if (_step == 1 && _step1Ok) {
      setState(() => _step = 2);
    }
  }

  Future<void> _submit() async {
    if (_submitting || !_consent) return;
    setState(() => _submitting = true);
    try {
      final id = await Api.createVisit(
        name: _name.text.trim(),
        company: _company.text.trim(),
        phone: normalizePhone(_phone.text),
        purpose: _purpose!,
        hostId: _host!.id,
        note: _note.text.trim(),
        consentVersion: AppConfig.consentVersion,
      );
      if (!mounted) return;
      context.go('/ticket/$id');
    } catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      showMessage(context, friendlyError(e), error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width > 980;
    return AppShell(
      child: ListView(
        padding: EdgeInsets.symmetric(horizontal: wide ? 48 : 18, vertical: 24),
        children: [
          Text('Check-in tamu',
              style: GoogleFonts.plusJakartaSans(
                  fontSize: wide ? 36 : 28, fontWeight: FontWeight.w800, letterSpacing: -0.8)),
          const SizedBox(height: 6),
          const Text('Tiga langkah, kurang dari 30 detik. Orang yang Anda tuju langsung diberi tahu.',
              style: TextStyle(color: AppColors.muted, height: 1.5)),
          const SizedBox(height: 18),
          _Stepper(step: _step),
          const SizedBox(height: 18),
          if (wide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 7, child: _formCard()),
                const SizedBox(width: 20),
                const Expanded(flex: 4, child: _SideHint()),
              ],
            )
          else
            Column(children: [_formCard(), const SizedBox(height: 16), const _SideHint()]),
        ],
      ),
    );
  }

  Widget _formCard() => SurfaceCard(
        child: Form(
          key: _form,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 280),
            child: switch (_step) {
              0 => _identity(),
              1 => _visit(),
              _ => _confirm(),
            },
          ),
        ),
      );

  Widget _identity() {
    return Column(
      key: const ValueKey('identity'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _StepTitle(
          kicker: 'Langkah 1 dari 3',
          title: 'Identitas tamu',
          subtitle: 'Data ini hanya dipakai untuk pencatatan kunjungan.',
        ),
        const SizedBox(height: 18),
        TextFormField(
          controller: _name,
          textInputAction: TextInputAction.next,
          textCapitalization: TextCapitalization.words,
          maxLength: 100,
          decoration: const InputDecoration(
              labelText: 'Nama lengkap', hintText: 'Contoh: Ayu Wulandari', counterText: ''),
          validator: (v) =>
              (v == null || v.trim().length < 3) ? 'Masukkan nama lengkap' : null,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _company,
          textInputAction: TextInputAction.next,
          textCapitalization: TextCapitalization.words,
          maxLength: 100,
          decoration: const InputDecoration(
              labelText: 'Perusahaan / instansi', hintText: 'Contoh: Unilever Indonesia', counterText: ''),
          validator: (v) =>
              (v == null || v.trim().length < 2) ? 'Masukkan nama perusahaan' : null,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _phone,
          keyboardType: TextInputType.phone,
          decoration: const InputDecoration(
              labelText: 'Nomor WhatsApp / telepon', hintText: '0812xxxxxxxx'),
          validator: (v) => (v == null || !isValidPhone(v))
              ? 'Nomor HP Indonesia tidak valid (contoh: 081234567890)'
              : null,
        ),
        const SizedBox(height: 22),
        Align(
          alignment: Alignment.centerRight,
          child: GlowButton(
              label: 'Lanjut pilih tujuan', icon: Icons.arrow_forward_rounded, onTap: _next),
        ),
      ],
    );
  }

  Widget _hostPicker() {
    return FutureBuilder<List<Host>>(
      future: _hosts,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) {
          return const Padding(
              padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()));
        }
        if (snap.hasError) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(friendlyError(snap.error!), style: const TextStyle(color: Color(0xFFB42318))),
              TextButton(
                  onPressed: () => setState(() => _hosts = Api.hosts()),
                  child: const Text('Coba lagi')),
            ],
          );
        }
        final q = _hostQuery.trim().toLowerCase();
        final list = snap.data!
            .where((h) =>
                q.isEmpty ||
                h.name.toLowerCase().contains(q) ||
                h.department.toLowerCase().contains(q) ||
                h.jobTitle.toLowerCase().contains(q))
            .toList();
        if (list.isEmpty) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Text('Karyawan tidak ditemukan.', style: TextStyle(color: AppColors.muted)),
          );
        }
        return ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 340),
          child: ListView(shrinkWrap: true, children: [for (final h in list) _hostTile(h)]),
        );
      },
    );
  }

  Widget _hostTile(Host h) {
    final on = _host?.id == h.id;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () => setState(() => _host = h),
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: on ? AppColors.mist : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: on ? AppColors.teal : AppColors.line, width: on ? 1.6 : 1),
          ),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: AppColors.ink,
                child: Text(h.initials,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(h.name, style: const TextStyle(fontWeight: FontWeight.w800)),
                    Text(
                      [h.jobTitle, h.department].where((e) => e.isNotEmpty).join(' · '),
                      style: const TextStyle(color: AppColors.muted, fontSize: 12),
                    ),
                  ],
                ),
              ),
              if (on) const Icon(Icons.check_circle, color: AppColors.teal),
            ],
          ),
        ),
      ),
    );
  }

  Widget _visit() {
    return Column(
      key: const ValueKey('visit'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _StepTitle(
          kicker: 'Langkah 2 dari 3',
          title: 'Tujuan & orang yang ditemui',
          subtitle: 'Notifikasi akan langsung dikirim ke karyawan yang Anda pilih.',
        ),
        const SizedBox(height: 16),
        const Text('Tujuan kunjungan', style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final p in VisitPurpose.values)
              ChoiceChip(
                selected: _purpose == p,
                label: Text(p.label),
                selectedColor: AppColors.mist,
                onSelected: (_) => setState(() => _purpose = p),
              ),
          ],
        ),
        const SizedBox(height: 18),
        const Text('Bertemu dengan', style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        TextField(
          onChanged: (v) => setState(() => _hostQuery = v),
          decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search), hintText: 'Cari nama atau divisi…'),
        ),
        const SizedBox(height: 10),
        _hostPicker(),
        const SizedBox(height: 8),
        TextFormField(
          controller: _note,
          maxLines: 2,
          maxLength: 300,
          decoration: const InputDecoration(
              labelText: 'Catatan (opsional)',
              hintText: 'Misalnya: membawa sampel produk / janji jam 14.00'),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            TextButton(onPressed: () => setState(() => _step = 0), child: const Text('Kembali')),
            const Spacer(),
            GlowButton(
                label: 'Tinjau data',
                icon: Icons.fact_check_outlined,
                enabled: _step1Ok,
                onTap: _next),
          ],
        ),
      ],
    );
  }

  Widget _confirm() {
    return Column(
      key: const ValueKey('confirm'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _StepTitle(
          kicker: 'Langkah 3 dari 3',
          title: 'Konfirmasi & kirim notifikasi',
          subtitle: 'Periksa data Anda, lalu setujui pemrosesan data pribadi.',
        ),
        const SizedBox(height: 16),
        _kv('Nama', _name.text.trim()),
        _kv('Perusahaan', _company.text.trim()),
        _kv('Kontak', normalizePhone(_phone.text)),
        _kv('Tujuan', _purpose?.label ?? '-'),
        _kv('Bertemu', '${_host?.name} · ${_host?.department}'),
        if (_note.text.trim().isNotEmpty) _kv('Catatan', _note.text.trim()),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration:
              BoxDecoration(color: const Color(0xFFFFF7E0), borderRadius: BorderRadius.circular(16)),
          child: Text(
            'Notifikasi akan dikirim ke ${_host?.name}: tamu dari ${_company.text.trim()} sudah tiba di ${AppConfig.lobbyName}.',
            style: const TextStyle(height: 1.4, fontWeight: FontWeight.w600),
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.fromLTRB(4, 4, 12, 4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _consent ? AppColors.teal : AppColors.line),
          ),
          child: CheckboxListTile(
            value: _consent,
            onChanged: _submitting ? null : (v) => setState(() => _consent = v ?? false),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsets.zero,
            dense: true,
            title: Text(
              'Saya menyetujui ${AppConfig.companyName} mengumpulkan dan menyimpan nama, perusahaan, '
              'dan nomor telepon saya untuk pencatatan kunjungan serta pemberitahuan kepada karyawan yang '
              'saya tuju. Data disimpan paling lama ${AppConfig.retentionDays} hari lalu dihapus, sesuai '
              'UU No. 27 Tahun 2022 tentang Pelindungan Data Pribadi.',
              style: const TextStyle(fontSize: 13, height: 1.4),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            TextButton(
                onPressed: _submitting ? null : () => setState(() => _step = 1),
                child: const Text('Ubah')),
            const Spacer(),
            GlowButton(
              label: 'Daftar sekarang',
              icon: Icons.verified_outlined,
              enabled: _consent,
              loading: _submitting,
              onTap: _submit,
            ),
          ],
        ),
      ],
    );
  }

  Widget _kv(String k, String v) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(width: 110, child: Text(k, style: const TextStyle(color: AppColors.muted))),
            Expanded(child: Text(v, style: const TextStyle(fontWeight: FontWeight.w700))),
          ],
        ),
      );
}

class _StepTitle extends StatelessWidget {
  const _StepTitle({required this.kicker, required this.title, required this.subtitle});
  final String kicker;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(kicker, style: const TextStyle(color: AppColors.teal, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text(subtitle, style: const TextStyle(color: AppColors.muted, height: 1.4)),
      ],
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({required this.step});
  final int step;

  @override
  Widget build(BuildContext context) {
    const labels = ['Identitas', 'Tujuan', 'Konfirmasi'];
    return Row(
      children: [
        for (var i = 0; i < labels.length; i++) ...[
          if (i > 0)
            Expanded(child: Container(height: 2, color: i <= step ? AppColors.teal : AppColors.line)),
          Column(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: i <= step ? AppColors.ink : AppColors.line,
                child: Text('${i + 1}',
                    style: TextStyle(
                        color: i <= step ? Colors.white : AppColors.muted,
                        fontWeight: FontWeight.w800,
                        fontSize: 12)),
              ),
              const SizedBox(height: 6),
              Text(labels[i],
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: i <= step ? AppColors.ink : AppColors.muted)),
            ],
          ),
        ],
      ],
    );
  }
}

class _SideHint extends StatelessWidget {
  const _SideHint();

  @override
  Widget build(BuildContext context) {
    Widget dot(String t) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.check_rounded, color: AppColors.goldSoft, size: 18),
              const SizedBox(width: 8),
              Expanded(child: Text(t, style: const TextStyle(color: Colors.white70, height: 1.35))),
            ],
          ),
        );
    return SurfaceCard(
      color: AppColors.ink,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Kenapa lebih cepat dari buku tamu?',
              style: TextStyle(color: AppColors.goldSoft, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text('Tidak ada antrean bolpoin. Data langsung masuk dashboard admin.',
              style: GoogleFonts.plusJakartaSans(
                  color: Colors.white, fontWeight: FontWeight.w800, fontSize: 20, height: 1.25)),
          const SizedBox(height: 16),
          dot('Orang yang dituju mendapat notifikasi instan.'),
          dot('Status menunggu → diterima → selesai bisa dipantau di tiket Anda.'),
          dot('Data dihapus otomatis setelah ${AppConfig.retentionDays} hari.'),
        ],
      ),
    );
  }
}
