import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import '../models.dart';
import '../storage_service.dart';
import '../theme.dart';
import 'attendance_screen.dart';

class HistoryScreen extends StatefulWidget {
  final StorageService storageService;

  const HistoryScreen({super.key, required this.storageService});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.storageService,
      builder: (context, _) {
        final sessions = widget.storageService.sessions;
        final filteredSessions = sessions.where((s) {
          final query = _searchQuery.toLowerCase();
          final nameMatch = s.name.toLowerCase().contains(query);
          final dateStr = DateFormat('EEEE, MMMM d, y').format(s.dateTime).toLowerCase();
          final dateMatch = dateStr.contains(query);
          return nameMatch || dateMatch;
        }).toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('SERVICE HISTORY'),
          ),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search services by name or date...',
                    prefixIcon: const Icon(Icons.search, color: AppTheme.gray),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, color: AppTheme.white),
                            onPressed: () {
                              setState(() {
                                _searchController.clear();
                                _searchQuery = '';
                              });
                            },
                          )
                        : null,
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                ),
              ),
              Expanded(
                child: filteredSessions.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.history, size: 64, color: AppTheme.gray),
                            const SizedBox(height: 16),
                            Text(
                              _searchQuery.isEmpty
                                  ? 'No service history available.'
                                  : 'No matches found for "$_searchQuery".',
                              style: const TextStyle(color: AppTheme.white, fontSize: 16, fontWeight: FontWeight.bold),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: filteredSessions.length,
                        itemBuilder: (context, index) {
                          final session = filteredSessions[index];
                          return _buildSessionCard(context, session);
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSessionCard(BuildContext context, ServiceSession session) {
    final formattedDate = DateFormat('EEEE, MMMM d, y').format(session.dateTime);
    final presentCount = session.attendance.where((a) => a.status == 'Present' || a.status == 'Late').length;
    final totalCount = session.attendance.length;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: AppTheme.premiumCardDecoration(),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Dismissible(
          key: Key(session.id),
          direction: DismissDirection.endToStart,
          background: Container(
            color: Colors.redAccent,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: const Icon(Icons.delete_outline, color: AppTheme.white),
          ),
          confirmDismiss: (direction) => _confirmDelete(context, session),
          onDismissed: (direction) {
            widget.storageService.deleteSession(session.id);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('${session.name} deleted'),
                backgroundColor: AppTheme.mediumGray,
              ),
            );
          },
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AttendanceScreen(
                    storageService: widget.storageService,
                    session: session,
                  ),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          session.name.toUpperCase(),
                          style: GoogleFonts.outfit(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: AppTheme.white,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          formattedDate,
                          style: const TextStyle(color: AppTheme.gray, fontSize: 13),
                        ),
                        if (session.notes.trim().isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            session.notes,
                            style: TextStyle(
                              color: AppTheme.gray.withOpacity(0.8),
                              fontSize: 12,
                              fontStyle: FontStyle.italic,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '$presentCount / $totalCount',
                        style: GoogleFonts.outfit(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.white,
                        ),
                      ),
                      const Text(
                        'Present',
                        style: TextStyle(fontSize: 11, color: AppTheme.gray),
                      ),
                    ],
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.chevron_right, color: AppTheme.gray, size: 18),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<bool?> _confirmDelete(BuildContext context, ServiceSession session) {
    return showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppTheme.darkGray,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: AppTheme.mediumGray, width: 1.5),
          ),
          title: Text(
            'DELETE SERVICE HISTORY?',
            style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 1),
          ),
          content: Text(
            'Are you sure you want to delete this record of "${session.name}"? This action cannot be undone.',
            style: TextStyle(color: AppTheme.gray.withOpacity(0.9), fontSize: 14),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('CANCEL', style: TextStyle(color: AppTheme.white)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('DELETE', style: TextStyle(color: Colors.redAccent)),
            ),
          ],
        );
      },
    );
  }
}
