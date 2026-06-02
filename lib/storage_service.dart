import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models.dart';

class StorageService extends ChangeNotifier {
  static const String _keyMembers = 'media_members';
  static const String _keySchedules = 'media_schedules';
  static const String _keySessions = 'media_sessions';

  final SharedPreferences _prefs;

  List<TeamMember> _members = [];
  List<ServiceSchedule> _schedules = [];
  List<ServiceSession> _sessions = [];

  StorageService(this._prefs) {
    _loadData();
  }

  List<TeamMember> get members => _members.where((m) => m.isActive).toList();
  List<TeamMember> get allMembers => _members;
  List<ServiceSchedule> get schedules => _schedules;
  List<ServiceSession> get sessions => _sessions
    ..sort((a, b) => b.dateTime.compareTo(a.dateTime)); // Sort newest first

  void _loadData() {
    // 1. Load Team Members
    final String? membersJson = _prefs.getString(_keyMembers);
    if (membersJson != null) {
      try {
        final List<dynamic> decoded = jsonDecode(membersJson);
        _members = decoded.map((m) => TeamMember.fromJson(m)).toList();
      } catch (e) {
        _members = [];
      }
    } else {
      _seedDefaultMembers();
    }

    // 2. Load Schedules
    final String? schedulesJson = _prefs.getString(_keySchedules);
    if (schedulesJson != null) {
      try {
        final List<dynamic> decoded = jsonDecode(schedulesJson);
        _schedules = decoded.map((s) => ServiceSchedule.fromJson(s)).toList();
        
        // Auto-migrate old default schedules if present
        final hasOld = _schedules.any((s) => 
          s.name == 'Sunday First Service' || 
          s.name == 'Sunday Second Service' || 
          (s.name == 'Wednesday Midweek Service' && s.endTime == '20:00')
        );
        if (hasOld) {
          _seedDefaultSchedules();
        }
      } catch (e) {
        _schedules = [];
      }
    } else {
      _seedDefaultSchedules();
    }

    // 3. Load Sessions
    final String? sessionsJson = _prefs.getString(_keySessions);
    if (sessionsJson != null) {
      try {
        final List<dynamic> decoded = jsonDecode(sessionsJson);
        _sessions = decoded.map((s) => ServiceSession.fromJson(s)).toList();
      } catch (e) {
        _sessions = [];
      }
    }
  }

  void _seedDefaultMembers() {
    _members = [
      TeamMember(id: 'm1', name: 'Favour', role: 'HOD'),
      TeamMember(id: 'm2', name: 'John Doe', role: 'Camera Operator'),
      TeamMember(id: 'm3', name: 'Sarah Connor', role: 'Live Stream Engineer'),
      TeamMember(id: 'm4', name: 'David Smith', role: 'Sound Engineer'),
      TeamMember(id: 'm5', name: 'Grace Hopper', role: 'Photographer'),
      TeamMember(id: 'm6', name: 'Alan Turing', role: 'Projectionist'),
      TeamMember(id: 'm7', name: 'Jane Watson', role: 'Social Media Handler'),
    ];
    _saveMembers();
  }

  void _seedDefaultSchedules() {
    _schedules = [
      ServiceSchedule(
        id: 's1',
        name: 'Sunday Service',
        dayOfWeek: DateTime.sunday,
        startTime: '16:00',
        endTime: '21:30',
      ),
      ServiceSchedule(
        id: 's2',
        name: 'Wednesday Midweek Service',
        dayOfWeek: DateTime.wednesday,
        startTime: '18:00',
        endTime: '21:00',
      ),
    ];
    _saveSchedules();
  }

  // --- Members CRUD ---
  Future<void> saveMember(TeamMember member) async {
    final index = _members.indexWhere((m) => m.id == member.id);
    if (index >= 0) {
      _members[index] = member;
    } else {
      _members.add(member);
    }
    await _saveMembers();
    notifyListeners();
  }

  Future<void> deleteMember(String id) async {
    _members.removeWhere((m) => m.id == id);
    await _saveMembers();
    notifyListeners();
  }

  Future<void> toggleMemberActive(String id) async {
    final index = _members.indexWhere((m) => m.id == id);
    if (index >= 0) {
      _members[index] = _members[index].copyWith(isActive: !_members[index].isActive);
      await _saveMembers();
      notifyListeners();
    }
  }

  Future<void> _saveMembers() async {
    final String serialized = jsonEncode(_members.map((m) => m.toJson()).toList());
    await _prefs.setString(_keyMembers, serialized);
  }

  // --- Schedules CRUD ---
  Future<void> saveSchedule(ServiceSchedule schedule) async {
    final index = _schedules.indexWhere((s) => s.id == schedule.id);
    if (index >= 0) {
      _schedules[index] = schedule;
    } else {
      _schedules.add(schedule);
    }
    await _saveSchedules();
    notifyListeners();
  }

  Future<void> deleteSchedule(String id) async {
    _schedules.removeWhere((s) => s.id == id);
    await _saveSchedules();
    notifyListeners();
  }

  Future<void> _saveSchedules() async {
    final String serialized = jsonEncode(_schedules.map((s) => s.toJson()).toList());
    await _prefs.setString(_keySchedules, serialized);
  }

  // --- Sessions CRUD ---
  Future<void> saveSession(ServiceSession session) async {
    final index = _sessions.indexWhere((s) => s.id == session.id);
    if (index >= 0) {
      _sessions[index] = session;
    } else {
      _sessions.add(session);
    }
    await _saveSessions();
    notifyListeners();
  }

  Future<void> deleteSession(String id) async {
    _sessions.removeWhere((s) => s.id == id);
    await _saveSessions();
    notifyListeners();
  }

  Future<void> _saveSessions() async {
    final String serialized = jsonEncode(_sessions.map((s) => s.toJson()).toList());
    await _prefs.setString(_keySessions, serialized);
  }

  // --- Helpers ---
  ServiceSchedule? getActiveOrNextSchedule() {
    if (_schedules.isEmpty) return null;
    final now = DateTime.now();
    final currentDay = now.weekday;

    // First check if there is an active service schedule today
    final todaySchedules = _schedules.where((s) => s.dayOfWeek == currentDay).toList();
    if (todaySchedules.isNotEmpty) {
      // Find the one closest to current time
      final currentTimeStr = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
      for (final s in todaySchedules) {
        if (currentTimeStr.compareTo(s.startTime) >= 0 && currentTimeStr.compareTo(s.endTime) <= 0) {
          return s;
        }
      }
      return todaySchedules.first;
    }

    // Otherwise return next weekday's schedule
    for (int i = 1; i <= 7; i++) {
      final checkDay = (currentDay + i - 1) % 7 + 1;
      final match = _schedules.where((s) => s.dayOfWeek == checkDay).toList();
      if (match.isNotEmpty) {
        return match.first;
      }
    }
    return _schedules.first;
  }
}
