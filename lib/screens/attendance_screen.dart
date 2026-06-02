import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models.dart';
import '../storage_service.dart';
import '../theme.dart';

class AttendanceScreen extends StatefulWidget {
  final StorageService storageService;
  final ServiceSession session;

  const AttendanceScreen({
    super.key,
    required this.storageService,
    required this.session,
  });

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  late ServiceSession _currentSession;
  late TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    _currentSession = widget.session;
    _notesController = TextEditingController(text: _currentSession.notes);
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  void _cycleStatus(String memberId) {
    setState(() {
      final records = List<AttendanceRecord>.from(_currentSession.attendance);
      final index = records.indexWhere((r) => r.memberId == memberId);
      if (index >= 0) {
        final currentStatus = records[index].status;
        String nextStatus;
        switch (currentStatus) {
          case 'Present':
            nextStatus = 'Late';
            break;
          case 'Late':
            nextStatus = 'Excused';
            break;
          case 'Excused':
            nextStatus = 'Absent';
            break;
          case 'Absent':
          default:
            nextStatus = 'Present';
            break;
        }
        records[index] = records[index].copyWith(status: nextStatus);
        _currentSession = _currentSession.copyWith(attendance: records);
      }
    });
  }

  void _editSessionRole(String memberId, String currentRole) {
    final controller = TextEditingController(text: currentRole);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppTheme.darkGray,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: AppTheme.mediumGray, width: 1.5),
          ),
          title: Text(
            'ASSIGN SESSION ROLE',
            style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 1),
          ),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              labelText: 'Role for this service',
              hintText: 'e.g., Lead Sound, Camera 1',
            ),
            textCapitalization: TextCapitalization.words,
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('CANCEL', style: TextStyle(color: AppTheme.gray)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              onPressed: () {
                setState(() {
                  final records = List<AttendanceRecord>.from(_currentSession.attendance);
                  final index = records.indexWhere((r) => r.memberId == memberId);
                  if (index >= 0) {
                    records[index] = records[index].copyWith(roleAssigned: controller.text.trim());
                    _currentSession = _currentSession.copyWith(attendance: records);
                  }
                });
                Navigator.pop(context);
              },
              child: const Text('UPDATE'),
            ),
          ],
        );
      },
    );
  }

  String _generateReportText() {
    final dateStr = DateFormat('EEEE, MMMM d, y').format(_currentSession.dateTime);
    final present = <String>[];
    final late = <String>[];
    final excused = <String>[];
    final absent = <String>[];

    for (var record in _currentSession.attendance) {
      final member = widget.storageService.allMembers.firstWhere(
        (m) => m.id == record.memberId,
        orElse: () => TeamMember(id: '', name: 'Unknown Member', role: ''),
      );
      final displayName = member.name;
      final role = record.roleAssigned.isNotEmpty ? record.roleAssigned : member.role;
      final detail = '$displayName ($role)';

      switch (record.status) {
        case 'Present':
          present.add(detail);
          break;
        case 'Late':
          late.add(detail);
          break;
        case 'Excused':
          excused.add(detail);
          break;
        case 'Absent':
        default:
          absent.add(detail);
          break;
      }
    }

    final totalPresentCount = present.length + late.length;
    final totalCount = _currentSession.attendance.length;

    final buffer = StringBuffer();
    buffer.writeln('● *MEDIA DEPARTMENT ATTENDANCE REPORT* ●');
    buffer.writeln('---------------------------------------');
    buffer.writeln('*Service:* ${_currentSession.name}');
    buffer.writeln('*Date:* $dateStr');
    buffer.writeln('*Roster:* $totalPresentCount / $totalCount Present');
    buffer.writeln();

    if (present.isNotEmpty) {
      buffer.writeln('✓ *PRESENT:*');
      for (int i = 0; i < present.length; i++) {
        buffer.writeln('  ${i + 1}. ${present[i]}');
      }
      buffer.writeln();
    }

    if (late.isNotEmpty) {
      buffer.writeln('⏰ *LATE:*');
      for (int i = 0; i < late.length; i++) {
        buffer.writeln('  ${i + 1}. ${late[i]}');
      }
      buffer.writeln();
    }

    if (excused.isNotEmpty) {
      buffer.writeln('✉ *EXCUSED:*');
      for (int i = 0; i < excused.length; i++) {
        buffer.writeln('  ${i + 1}. ${excused[i]}');
      }
      buffer.writeln();
    }

    if (absent.isNotEmpty) {
      buffer.writeln('✗ *ABSENT:*');
      for (int i = 0; i < absent.length; i++) {
        buffer.writeln('  ${i + 1}. ${absent[i]}');
      }
      buffer.writeln();
    }

    if (_notesController.text.trim().isNotEmpty) {
      buffer.writeln('✍ *REMARKS / TECHNICAL NOTES:*');
      buffer.writeln(_notesController.text.trim());
    } else {
      buffer.writeln('✍ *REMARKS:* No issues reported.');
    }

    return buffer.toString();
  }

  void _copyToClipboard() {
    final report = _generateReportText();
    Clipboard.setData(ClipboardData(text: report));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Report copied to clipboard!'),
        backgroundColor: AppTheme.white,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _shareReport() async {
    final report = _generateReportText();
    await Share.share(report, subject: 'Media Attendance Report');
  }

  void _shareViaWhatsApp() async {
    final report = _generateReportText();
    final url = 'whatsapp://send?text=${Uri.encodeComponent(report)}';
    final fallbackUrl = 'https://wa.me/?text=${Uri.encodeComponent(report)}';
    
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      await launchUrl(Uri.parse(fallbackUrl), mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _saveSession() async {
    final updatedSession = _currentSession.copyWith(
      notes: _notesController.text.trim(),
    );
    await widget.storageService.saveSession(updatedSession);
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Attendance saved successfully!'),
          backgroundColor: AppTheme.white,
          behavior: SnackBarBehavior.floating,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('EEE, MMM d, y').format(_currentSession.dateTime);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_currentSession.name.toUpperCase(), style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            Text(dateStr, style: const TextStyle(fontSize: 11, color: AppTheme.gray)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.copy, color: AppTheme.white),
            tooltip: 'Copy Report',
            onPressed: _copyToClipboard,
          ),
          IconButton(
            icon: const Icon(Icons.share, color: AppTheme.white),
            tooltip: 'Share Report',
            onPressed: _shareReport,
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth > 800;

            final memberGrid = _buildAttendanceGrid();
            final sessionConfig = _buildSessionSettings();

            if (isWide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: 3,
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'TAP TO TOGGLE STATUS  •  LONG PRESS TO ASSIGN ROLE',
                            style: GoogleFonts.outfit(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.5,
                              color: AppTheme.gray,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Expanded(child: memberGrid),
                        ],
                      ),
                    ),
                  ),
                  const VerticalDivider(width: 1, color: AppTheme.mediumGray),
                  Expanded(
                    flex: 2,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24.0),
                      child: sessionConfig,
                    ),
                  ),
                ],
              );
            } else {
              return SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TAP TO TOGGLE STATUS  •  LONG PRESS TO ASSIGN ROLE',
                      style: GoogleFonts.outfit(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                        color: AppTheme.gray,
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: constraints.maxHeight * 0.5,
                      child: memberGrid,
                    ),
                    const SizedBox(height: 24),
                    const Divider(color: AppTheme.mediumGray),
                    const SizedBox(height: 12),
                    sessionConfig,
                  ],
                ),
              );
            }
          },
        ),
      ),
    );
  }

  Widget _buildAttendanceGrid() {
    if (_currentSession.attendance.isEmpty) {
      return const Center(
        child: Text(
          'No team members active.',
          style: TextStyle(color: AppTheme.gray),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 500 ? 3 : 2;

        return GridView.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.25,
          ),
          itemCount: _currentSession.attendance.length,
          itemBuilder: (context, index) {
            final record = _currentSession.attendance[index];
            final member = widget.storageService.allMembers.firstWhere(
              (m) => m.id == record.memberId,
              orElse: () => TeamMember(id: '', name: 'Unknown', role: ''),
            );

            return InkWell(
              onTap: () => _cycleStatus(record.memberId),
              onLongPress: () => _editSessionRole(record.memberId, record.roleAssigned.isNotEmpty ? record.roleAssigned : member.role),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: AppTheme.statusDecoration(record.status),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            member.name,
                            style: GoogleFonts.outfit(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: record.status == 'Present' ? AppTheme.black : AppTheme.white,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: record.status == 'Present' ? AppTheme.black : AppTheme.mediumGray,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            record.status.toUpperCase(),
                            style: GoogleFonts.outfit(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              color: record.status == 'Present' ? AppTheme.white : AppTheme.lightGray,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          record.roleAssigned.isNotEmpty ? record.roleAssigned : member.role,
                          style: TextStyle(
                            fontSize: 11,
                            color: record.status == 'Present' ? AppTheme.black.withOpacity(0.7) : AppTheme.gray,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSessionSettings() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'SERVICE NOTES / REMARKS',
          style: GoogleFonts.outfit(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
            color: AppTheme.gray,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _notesController,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: 'Enter technical remarks, issues resolved, or equipment status...',
          ),
          textCapitalization: TextCapitalization.sentences,
          style: const TextStyle(fontSize: 14),
        ),
        const SizedBox(height: 24),
        Text(
          'SHARE & EXPORT',
          style: GoogleFonts.outfit(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
            color: AppTheme.gray,
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(50),
          ),
          onPressed: _shareViaWhatsApp,
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.chat_bubble_outline, size: 18),
              SizedBox(width: 8),
              Text('SEND VIA WHATSAPP'),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  padding: EdgeInsets.zero,
                ),
                onPressed: _copyToClipboard,
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.copy, size: 16),
                    SizedBox(width: 6),
                    Text('COPY TEXT', style: TextStyle(fontSize: 13)),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                  padding: EdgeInsets.zero,
                ),
                onPressed: _shareReport,
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.share, size: 16),
                    SizedBox(width: 6),
                    Text('NATIVE SHARE', style: TextStyle(fontSize: 13)),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        const Divider(color: AppTheme.mediumGray),
        const SizedBox(height: 16),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            minimumSize: const Size.fromHeight(54),
            backgroundColor: AppTheme.white,
            foregroundColor: AppTheme.black,
          ),
          onPressed: _saveSession,
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.check_circle_outline, size: 20),
              SizedBox(width: 8),
              Text('SAVE ATTENDANCE'),
            ],
          ),
        ),
      ],
    );
  }
}
