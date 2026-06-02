class TeamMember {
  final String id;
  final String name;
  final String role;
  final bool isActive;

  TeamMember({
    required this.id,
    required this.name,
    required this.role,
    this.isActive = true,
  });

  String get initials {
    if (name.isEmpty) return '';
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length > 1) {
      return (parts[0][0] + parts[1][0]).toUpperCase();
    }
    return parts[0][0].toUpperCase();
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'role': role,
        'isActive': isActive,
      };

  factory TeamMember.fromJson(Map<String, dynamic> json) => TeamMember(
        id: json['id'] as String,
        name: json['name'] as String,
        role: json['role'] as String,
        isActive: json['isActive'] as bool? ?? true,
      );

  TeamMember copyWith({
    String? id,
    String? name,
    String? role,
    bool? isActive,
  }) {
    return TeamMember(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
      isActive: isActive ?? this.isActive,
    );
  }
}

class ServiceSchedule {
  final String id;
  final String name;
  final int dayOfWeek; // 1 = Monday, 7 = Sunday
  final String startTime; // "HH:MM"
  final String endTime; // "HH:MM"

  ServiceSchedule({
    required this.id,
    required this.name,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'dayOfWeek': dayOfWeek,
        'startTime': startTime,
        'endTime': endTime,
      };

  factory ServiceSchedule.fromJson(Map<String, dynamic> json) =>
      ServiceSchedule(
        id: json['id'] as String,
        name: json['name'] as String,
        dayOfWeek: json['dayOfWeek'] as int,
        startTime: json['startTime'] as String,
        endTime: json['endTime'] as String,
      );

  String get dayName {
    switch (dayOfWeek) {
      case 1:
        return 'Monday';
      case 2:
        return 'Tuesday';
      case 3:
        return 'Wednesday';
      case 4:
        return 'Thursday';
      case 5:
        return 'Friday';
      case 6:
        return 'Saturday';
      case 7:
        return 'Sunday';
      default:
        return 'Unknown';
    }
  }
}

class AttendanceRecord {
  final String memberId;
  final String status; // 'Present', 'Absent', 'Excused', 'Late'
  final String roleAssigned; // Specific role for this service session

  AttendanceRecord({
    required this.memberId,
    required this.status,
    required this.roleAssigned,
  });

  Map<String, dynamic> toJson() => {
        'memberId': memberId,
        'status': status,
        'roleAssigned': roleAssigned,
      };

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) =>
      AttendanceRecord(
        memberId: json['memberId'] as String,
        status: json['status'] as String,
        roleAssigned: json['roleAssigned'] as String? ?? '',
      );

  AttendanceRecord copyWith({
    String? memberId,
    String? status,
    String? roleAssigned,
  }) {
    return AttendanceRecord(
      memberId: memberId ?? this.memberId,
      status: status ?? this.status,
      roleAssigned: roleAssigned ?? this.roleAssigned,
    );
  }
}

class ServiceSession {
  final String id;
  final String name;
  final DateTime dateTime;
  final List<AttendanceRecord> attendance;
  final String notes;

  ServiceSession({
    required this.id,
    required this.name,
    required this.dateTime,
    required this.attendance,
    this.notes = '',
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'dateTime': dateTime.toIso8601String(),
        'attendance': attendance.map((a) => a.toJson()).toList(),
        'notes': notes,
      };

  factory ServiceSession.fromJson(Map<String, dynamic> json) => ServiceSession(
        id: json['id'] as String,
        name: json['name'] as String,
        dateTime: DateTime.parse(json['dateTime'] as String),
        attendance: (json['attendance'] as List<dynamic>)
            .map((a) => AttendanceRecord.fromJson(a as Map<String, dynamic>))
            .toList(),
        notes: json['notes'] as String? ?? '',
      );

  ServiceSession copyWith({
    String? id,
    String? name,
    DateTime? dateTime,
    List<AttendanceRecord>? attendance,
    String? notes,
  }) {
    return ServiceSession(
      id: id ?? this.id,
      name: name ?? this.name,
      dateTime: dateTime ?? this.dateTime,
      attendance: attendance ?? this.attendance,
      notes: notes ?? this.notes,
    );
  }
}
