enum GuestStatus {
  waiting('Menunggu'),
  accepted('Diterima'),
  completed('Selesai');

  const GuestStatus(this.label);
  final String label;

  static GuestStatus parse(String? v) => GuestStatus.values
      .firstWhere((e) => e.name == v, orElse: () => GuestStatus.waiting);
}

enum VisitPurpose {
  meeting('Meeting bisnis'),
  vendor('Vendor / supplier'),
  interview('Interview / HR'),
  visit('Kunjungan perusahaan'),
  document('Pengiriman dokumen');

  const VisitPurpose(this.label);
  final String label;

  static VisitPurpose parse(String? v) => VisitPurpose.values
      .firstWhere((e) => e.name == v, orElse: () => VisitPurpose.meeting);
}

DateTime? _dt(dynamic v) => v == null ? null : DateTime.parse(v as String).toLocal();

String initialsOf(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return '?';
  String l(String s) => s.substring(0, 1).toUpperCase();
  return parts.length == 1 ? l(parts.first) : l(parts.first) + l(parts.last);
}

class Host {
  const Host({required this.id, required this.name, required this.jobTitle, required this.department});
  final String id;
  final String name;
  final String jobTitle;
  final String department;

  String get initials => initialsOf(name);

  factory Host.fromMap(Map<String, dynamic> m) => Host(
        id: m['id'] as String,
        name: (m['full_name'] as String?) ?? '',
        jobTitle: (m['job_title'] as String?) ?? '',
        department: (m['department'] as String?) ?? '',
      );
}

class Profile {
  const Profile({
    required this.id,
    required this.fullName,
    required this.jobTitle,
    required this.department,
    required this.phone,
    required this.role,
    required this.active,
  });
  final String id;
  final String fullName;
  final String jobTitle;
  final String department;
  final String? phone;
  final String role; // 'admin' | 'host'
  final bool active;

  bool get isAdmin => role == 'admin';

  factory Profile.fromMap(Map<String, dynamic> m) => Profile(
        id: m['id'] as String,
        fullName: (m['full_name'] as String?) ?? '',
        jobTitle: (m['job_title'] as String?) ?? '',
        department: (m['department'] as String?) ?? '',
        phone: m['phone'] as String?,
        role: (m['role'] as String?) ?? 'host',
        active: (m['active'] as bool?) ?? true,
      );
}

class Visit {
  const Visit({
    required this.id,
    required this.passCode,
    required this.name,
    required this.company,
    required this.phone,
    required this.purpose,
    required this.hostName,
    required this.hostDepartment,
    required this.note,
    required this.status,
    required this.checkInAt,
    this.acceptedAt,
    this.completedAt,
  });
  final String id;
  final String passCode;
  final String name;
  final String company;
  final String phone;
  final VisitPurpose purpose;
  final String hostName;
  final String hostDepartment;
  final String note;
  final GuestStatus status;
  final DateTime checkInAt;
  final DateTime? acceptedAt;
  final DateTime? completedAt;

  /// Menerima dua bentuk: hasil RPC get_visit (host_name, ...) atau hasil query dengan join `host`.
  factory Visit.fromMap(Map<String, dynamic> m) {
    final host = m['host'] as Map?;
    return Visit(
      id: m['id'] as String,
      passCode: m['pass_code'] as String,
      name: m['guest_name'] as String,
      company: m['company'] as String,
      phone: (m['phone'] as String?) ?? '',
      purpose: VisitPurpose.parse(m['purpose'] as String?),
      hostName: (m['host_name'] ?? host?['full_name'] ?? '') as String,
      hostDepartment: (m['host_department'] ?? host?['department'] ?? '') as String,
      note: (m['note'] as String?) ?? '',
      status: GuestStatus.parse(m['status'] as String?),
      checkInAt: _dt(m['check_in_at'])!,
      acceptedAt: _dt(m['accepted_at']),
      completedAt: _dt(m['completed_at']),
    );
  }
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.message,
    required this.read,
    required this.createdAt,
    required this.passCode,
    required this.guestName,
    required this.company,
    required this.status,
  });
  final String id;
  final String message;
  final bool read;
  final DateTime createdAt;
  final String passCode;
  final String guestName;
  final String company;
  final GuestStatus status;

  factory AppNotification.fromMap(Map<String, dynamic> m) {
    final v = (m['visit'] as Map?) ?? const {};
    return AppNotification(
      id: m['id'] as String,
      message: m['message'] as String,
      read: (m['read'] as bool?) ?? false,
      createdAt: _dt(m['created_at'])!,
      passCode: (v['pass_code'] as String?) ?? '-',
      guestName: (v['guest_name'] as String?) ?? '-',
      company: (v['company'] as String?) ?? '',
      status: GuestStatus.parse(v['status'] as String?),
    );
  }
}
