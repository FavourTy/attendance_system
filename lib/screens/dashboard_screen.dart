import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../models.dart';
import '../storage_service.dart';
import '../theme.dart';
import 'attendance_screen.dart';
import 'roster_screen.dart';
import 'history_screen.dart';
import 'schedules_screen.dart';

class DashboardScreen extends StatelessWidget {
  final StorageService storageService;

  const DashboardScreen({super.key, required this.storageService});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: storageService,
      builder: (context, _) {
        final nextSchedule = storageService.getActiveOrNextSchedule();
        final recentSessions = storageService.sessions.take(3).toList();
        final teamCount = storageService.members.length;

        // Calculate average attendance of last 5 services
        double avgAttendance = 0.0;
        final lastSessions = storageService.sessions.take(5).toList();
        if (lastSessions.isNotEmpty) {
          int totalPresent = 0;
          int totalPossible = 0;
          for (var session in lastSessions) {
            totalPossible += session.attendance.length;
            totalPresent += session.attendance.where((a) => a.status == 'Present' || a.status == 'Late').length;
          }
          if (totalPossible > 0) {
            avgAttendance = (totalPresent / totalPossible) * 100;
          }
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('MEDIA.ATTEND'),
            actions: [
              IconButton(
                icon: const Icon(Icons.people_outline, color: AppTheme.white),
                tooltip: 'Roster Management',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => RosterScreen(storageService: storageService)),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.calendar_month_outlined, color: AppTheme.white),
                tooltip: 'Service Templates',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => SchedulesScreen(storageService: storageService)),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.history, color: AppTheme.white),
                tooltip: 'History',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => HistoryScreen(storageService: storageService)),
                ),
              ),
            ],
          ),
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth > 700;
                
                final mainContent = [
                  _buildActiveServiceCard(context, nextSchedule),
                  const SizedBox(height: 16),
                  _buildQuickStatsGrid(teamCount, avgAttendance, storageService.sessions.length),
                ];

                final secondaryContent = [
                  _buildSectionHeader('RECENT SERVICES'),
                  const SizedBox(height: 8),
                  if (recentSessions.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: AppTheme.premiumCardDecoration(),
                      child: const Center(
                        child: Text(
                          'No completed services yet.',
                          style: TextStyle(color: AppTheme.gray),
                        ),
                      ),
                    )
                  else
                    ...recentSessions.map((s) => _buildRecentSessionTile(context, s)),
                ];

                if (isWide) {
                  return Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 3,
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: mainContent,
                            ),
                          ),
                        ),
                        const SizedBox(width: 24),
                        Expanded(
                          flex: 2,
                          child: SingleChildScrollView(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: secondaryContent,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                } else {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ...mainContent,
                        const SizedBox(height: 24),
                        ...secondaryContent,
                      ],
                    ),
                  );
                }
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: GoogleFonts.outfit(
        fontSize: 14,
        fontWeight: FontWeight.bold,
        letterSpacing: 2,
        color: AppTheme.gray,
      ),
    );
  }

  Widget _buildActiveServiceCard(BuildContext context, ServiceSchedule? schedule) {
    final now = DateTime.now();
    final dateStr = DateFormat('EEEE, MMMM d, y').format(now);
    final serviceName = schedule?.name ?? 'General Media Duty';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: AppTheme.premiumCardDecoration(border: AppTheme.white),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'TODAY SERVICE',
                style: GoogleFonts.outfit(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                  color: AppTheme.gray,
                ),
              ),
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppTheme.white,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            serviceName,
            style: GoogleFonts.outfit(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            dateStr,
            style: const TextStyle(color: AppTheme.gray),
          ),
          if (schedule != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                const Icon(Icons.access_time, size: 16, color: AppTheme.gray),
                const SizedBox(width: 6),
                Text(
                  '${schedule.startTime} - ${schedule.endTime}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ],
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _startNewServiceSession(context, serviceName),
              child: const Text('START ATTENDANCE'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStatsGrid(int teamCount, double avgAttendance, int totalServices) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 400;
        
        final children = [
          _buildStatCard('TEAM SIZE', teamCount.toString(), 'Active Roster'),
          _buildStatCard('AVG ATTENDANCE', '${avgAttendance.toStringAsFixed(0)}%', 'Last 5 Services'),
          _buildStatCard('SERVICES LOGGED', totalServices.toString(), 'All-time History'),
        ];

        if (isWide) {
          return Row(
            children: [
              Expanded(child: children[0]),
              const SizedBox(width: 12),
              Expanded(child: children[1]),
              const SizedBox(width: 12),
              Expanded(child: children[2]),
            ],
          );
        } else {
          return Column(
            children: [
              children[0],
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: children[1]),
                  const SizedBox(width: 12),
                  Expanded(child: children[2]),
                ],
              ),
            ],
          );
        }
      },
    );
  }

  Widget _buildStatCard(String title, String value, String subtitle) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.premiumCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: GoogleFonts.outfit(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
              color: AppTheme.gray,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.outfit(
              fontSize: 26,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 11, color: AppTheme.gray),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentSessionTile(BuildContext context, ServiceSession session) {
    final formattedDate = DateFormat('MMM d, yyyy').format(session.dateTime);
    final presentCount = session.attendance.where((a) => a.status == 'Present' || a.status == 'Late').length;
    final totalCount = session.attendance.length;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: AppTheme.premiumCardDecoration(),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  session.name,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  '$formattedDate  •  $presentCount / $totalCount Present',
                  style: const TextStyle(color: AppTheme.gray, fontSize: 13),
                ),
              ],
            ),
          ),
          OutlinedButton(
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AttendanceScreen(
                    storageService: storageService,
                    session: session,
                  ),
                ),
              );
            },
            child: const Text('VIEW', style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }

  void _startNewServiceSession(BuildContext context, String serviceName) {
    // Check if team is empty
    if (storageService.members.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add team members in the roster first.'),
          backgroundColor: AppTheme.mediumGray,
        ),
      );
      return;
    }

    final newSession = ServiceSession(
      id: const Uuid().v4(),
      name: serviceName,
      dateTime: DateTime.now(),
      attendance: storageService.members
          .map((m) => AttendanceRecord(
                memberId: m.id,
                status: 'Present', // Default to present for quick completion
                roleAssigned: m.role,
              ))
          .toList(),
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AttendanceScreen(
          storageService: storageService,
          session: newSession,
        ),
      ),
    );
  }
}
