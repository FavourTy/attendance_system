import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uuid/uuid.dart';
import '../models.dart';
import '../storage_service.dart';
import '../theme.dart';

class SchedulesScreen extends StatelessWidget {
  final StorageService storageService;

  const SchedulesScreen({super.key, required this.storageService});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: storageService,
      builder: (context, _) {
        final schedules = storageService.schedules;

        return Scaffold(
          appBar: AppBar(
            title: const Text('SERVICE TEMPLATES'),
            actions: [
              IconButton(
                icon: const Icon(Icons.add, color: AppTheme.white),
                tooltip: 'Add Schedule',
                onPressed: () => _showScheduleDialog(context),
              ),
            ],
          ),
          body: schedules.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.calendar_today_outlined, size: 64, color: AppTheme.gray),
                      const SizedBox(height: 16),
                      const Text(
                        'No recurring schedules configured.',
                        style: TextStyle(color: AppTheme.white, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 24),
                      OutlinedButton(
                        onPressed: () => _showScheduleDialog(context),
                        child: const Text('ADD NEW SCHEDULE'),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: schedules.length,
                  itemBuilder: (context, index) {
                    final schedule = schedules[index];
                    return _buildScheduleCard(context, schedule);
                  },
                ),
        );
      },
    );
  }

  Widget _buildScheduleCard(BuildContext context, ServiceSchedule schedule) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: AppTheme.premiumCardDecoration(),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  schedule.name.toUpperCase(),
                  style: GoogleFonts.outfit(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: AppTheme.white,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${schedule.dayName}s  •  ${schedule.startTime} - ${schedule.endTime}',
                  style: const TextStyle(color: AppTheme.gray, fontSize: 14),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: AppTheme.white),
            onSelected: (value) {
              if (value == 'edit') {
                _showScheduleDialog(context, schedule: schedule);
              } else if (value == 'delete') {
                _confirmDelete(context, schedule);
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'edit',
                child: Text('Edit Template', style: TextStyle(fontSize: 14)),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Text(
                  'Delete Template',
                  style: TextStyle(color: Colors.redAccent, fontSize: 14),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showScheduleDialog(BuildContext context, {ServiceSchedule? schedule}) {
    final nameController = TextEditingController(text: schedule?.name ?? '');
    final startTimeController = TextEditingController(text: schedule?.startTime ?? '08:00');
    final endTimeController = TextEditingController(text: schedule?.endTime ?? '11:00');
    int selectedDay = schedule?.dayOfWeek ?? DateTime.sunday;

    final days = {
      DateTime.sunday: 'Sunday',
      DateTime.monday: 'Monday',
      DateTime.tuesday: 'Tuesday',
      DateTime.wednesday: 'Wednesday',
      DateTime.thursday: 'Thursday',
      DateTime.friday: 'Friday',
      DateTime.saturday: 'Saturday',
    };

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: AppTheme.darkGray,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: AppTheme.mediumGray, width: 1.5),
              ),
              title: Text(
                schedule == null ? 'ADD SERVICE SCHEDULE' : 'EDIT SERVICE SCHEDULE',
                style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 18, letterSpacing: 1),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Service Name',
                        hintText: 'e.g., Sunday Service',
                      ),
                      textCapitalization: TextCapitalization.words,
                      autofocus: true,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<int>(
                      value: selectedDay,
                      decoration: const InputDecoration(labelText: 'Day of the Week'),
                      dropdownColor: AppTheme.darkGray,
                      items: days.entries.map((entry) {
                        return DropdownMenuItem<int>(
                          value: entry.key,
                          child: Text(entry.value, style: const TextStyle(color: AppTheme.white)),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            selectedDay = val;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: startTimeController,
                            decoration: const InputDecoration(
                              labelText: 'Start Time',
                              hintText: 'HH:MM',
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: endTimeController,
                            decoration: const InputDecoration(
                              labelText: 'End Time',
                              hintText: 'HH:MM',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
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
                    if (nameController.text.trim().isEmpty) return;

                    final updatedSchedule = ServiceSchedule(
                      id: schedule?.id ?? const Uuid().v4(),
                      name: nameController.text.trim(),
                      dayOfWeek: selectedDay,
                      startTime: startTimeController.text.trim(),
                      endTime: endTimeController.text.trim(),
                    );

                    storageService.saveSchedule(updatedSchedule);
                    Navigator.pop(context);
                  },
                  child: const Text('SAVE'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _confirmDelete(BuildContext context, ServiceSchedule schedule) {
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
            'DELETE TEMPLATE?',
            style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 1),
          ),
          content: Text(
            'Are you sure you want to delete "${schedule.name}"? Active service auto-detection won\'t work for this schedule anymore.',
            style: TextStyle(color: AppTheme.gray.withOpacity(0.9), fontSize: 14),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('CANCEL', style: TextStyle(color: AppTheme.white)),
            ),
            TextButton(
              onPressed: () {
                storageService.deleteSchedule(schedule.id);
                Navigator.pop(context);
              },
              child: const Text('DELETE', style: TextStyle(color: Colors.redAccent)),
            ),
          ],
        );
      },
    );
  }
}
