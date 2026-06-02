import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:uuid/uuid.dart';
import '../models.dart';
import '../storage_service.dart';
import '../theme.dart';

class RosterScreen extends StatelessWidget {
  final StorageService storageService;

  const RosterScreen({super.key, required this.storageService});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: storageService,
      builder: (context, _) {
        final allMembers = storageService.allMembers;

        return Scaffold(
          appBar: AppBar(
            title: const Text('TEAM ROSTER'),
            actions: [
              IconButton(
                icon: const Icon(Icons.add, color: AppTheme.white),
                tooltip: 'Add Member',
                onPressed: () => _showMemberDialog(context),
              ),
            ],
          ),
          body: allMembers.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.people_outline, size: 64, color: AppTheme.gray),
                      const SizedBox(height: 16),
                      const Text(
                        'Your media team is empty.',
                        style: TextStyle(color: AppTheme.white, fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Add team members to get started.',
                        style: TextStyle(color: AppTheme.gray),
                      ),
                      const SizedBox(height: 24),
                      OutlinedButton(
                        onPressed: () => _showMemberDialog(context),
                        child: const Text('ADD FIRST MEMBER'),
                      ),
                    ],
                  ),
                )
              : LayoutBuilder(
                  builder: (context, constraints) {
                    final crossAxisCount = constraints.maxWidth > 900
                        ? 4
                        : constraints.maxWidth > 600
                            ? 3
                            : 2;

                    return GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 1.1,
                      ),
                      itemCount: allMembers.length,
                      itemBuilder: (context, index) {
                        final member = allMembers[index];
                        return _buildMemberCard(context, member);
                      },
                    );
                  },
                ),
        );
      },
    );
  }

  Widget _buildMemberCard(BuildContext context, TeamMember member) {
    return Container(
      decoration: AppTheme.premiumCardDecoration(
        bg: member.isActive ? AppTheme.darkGray : AppTheme.black,
        border: member.isActive ? AppTheme.mediumGray : AppTheme.mediumGray.withOpacity(0.4),
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: member.isActive ? AppTheme.white : AppTheme.mediumGray,
                  child: Text(
                    member.initials,
                    style: GoogleFonts.outfit(
                      color: member.isActive ? AppTheme.black : AppTheme.gray,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  member.name,
                  style: GoogleFonts.outfit(
                    color: member.isActive ? AppTheme.white : AppTheme.gray,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  member.role,
                  style: TextStyle(
                    color: member.isActive ? AppTheme.gray : AppTheme.mediumGray,
                    fontSize: 12,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Positioned(
            top: 4,
            right: 4,
            child: PopupMenuButton<String>(
              icon: Icon(Icons.more_vert, size: 18, color: member.isActive ? AppTheme.white : AppTheme.gray),
              onSelected: (value) {
                if (value == 'edit') {
                  _showMemberDialog(context, member: member);
                } else if (value == 'toggle') {
                  storageService.toggleMemberActive(member.id);
                } else if (value == 'delete') {
                  _confirmDelete(context, member);
                }
              },
              itemBuilder: (BuildContext context) => [
                const PopupMenuItem(
                  value: 'edit',
                  child: Text('Edit Info', style: TextStyle(fontSize: 14)),
                ),
                PopupMenuItem(
                  value: 'toggle',
                  child: Text(
                    member.isActive ? 'Mark Inactive' : 'Mark Active',
                    style: const TextStyle(fontSize: 14),
                  ),
                ),
                const PopupMenuItem(
                  value: 'delete',
                  child: Text(
                    'Remove Member',
                    style: TextStyle(color: Colors.redAccent, fontSize: 14),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showMemberDialog(BuildContext context, {TeamMember? member}) {
    final nameController = TextEditingController(text: member?.name ?? '');
    final roleController = TextEditingController(text: member?.role ?? 'Camera Operator');

    final List<String> standardRoles = [
      'Camera Operator',
      'Sound Engineer',
      'Video Switcher',
      'Projectionist',
      'Live Stream Engineer',
      'Photographer',
      'Social Media Handler',
      'Lighting Technician',
      'HOD',
    ];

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
                member == null ? 'ADD TEAM MEMBER' : 'EDIT TEAM MEMBER',
                style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 18, letterSpacing: 1),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Full Name',
                        hintText: 'e.g., Favour',
                      ),
                      textCapitalization: TextCapitalization.words,
                      autofocus: true,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: standardRoles.contains(roleController.text) ? roleController.text : null,
                      decoration: const InputDecoration(labelText: 'Primary Role'),
                      dropdownColor: AppTheme.darkGray,
                      items: standardRoles.map((role) {
                        return DropdownMenuItem(
                          value: role,
                          child: Text(role, style: const TextStyle(color: AppTheme.white)),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            roleController.text = val;
                          });
                        }
                      },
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

                    final updatedMember = TeamMember(
                      id: member?.id ?? const Uuid().v4(),
                      name: nameController.text.trim(),
                      role: roleController.text,
                      isActive: member?.isActive ?? true,
                    );

                    storageService.saveMember(updatedMember);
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

  void _confirmDelete(BuildContext context, TeamMember member) {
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
            'REMOVE ${member.name.toUpperCase()}?',
            style: GoogleFonts.outfit(fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 1),
          ),
          content: Text(
            'Are you sure you want to remove this member from the roster? This action cannot be undone.',
            style: TextStyle(color: AppTheme.gray.withOpacity(0.9), fontSize: 14),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('CANCEL', style: TextStyle(color: AppTheme.white)),
            ),
            TextButton(
              onPressed: () {
                storageService.deleteMember(member.id);
                Navigator.pop(context);
              },
              child: const Text('REMOVE', style: TextStyle(color: Colors.redAccent)),
            ),
          ],
        );
      },
    );
  }
}
