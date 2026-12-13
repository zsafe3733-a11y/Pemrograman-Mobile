import 'dart:convert';

import 'package:flutter/material.dart';

import '../models/user_model.dart';
import '../services/api_service.dart';

class AppDrawer extends StatelessWidget {
  final AppUser user;
  final String selected;
  final VoidCallback onRooms;
  final VoidCallback onSchedules;
  final VoidCallback onCourseSchedules;
  final VoidCallback? onUsers;
  final VoidCallback onProfile;
  final VoidCallback onLogout;

  const AppDrawer({
    super.key,
    required this.user,
    required this.selected,
    required this.onRooms,
    required this.onSchedules,
    required this.onCourseSchedules,
    this.onUsers,
    required this.onProfile,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 22),
              decoration: const BoxDecoration(
                gradient: LinearGradient(colors: [Color(0xFF123B78), Color(0xFF1E5AAF)]),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _ProfileAvatar(user: user),
                  const SizedBox(height: 14),
                  Text(user.name, style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 3),
                  Text(user.isAdmin ? 'Administrator' : 'Mahasiswa', style: const TextStyle(color: Colors.white70, fontSize: 13)),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 12),
                children: [
                  if (user.isAdmin)
                    _DrawerItem(icon: Icons.meeting_room_outlined, label: 'Semua Ruangan', selected: selected == 'rooms', onTap: onRooms),
                  _DrawerItem(icon: Icons.event_available_outlined, label: 'Jadwal Pengganti', selected: selected == 'schedules', onTap: onSchedules),
                  _DrawerItem(icon: Icons.school_outlined, label: 'Jadwal Prodi', selected: selected == 'courseSchedules', onTap: onCourseSchedules),
                  if (onUsers != null)
                    _DrawerItem(icon: Icons.people_outline, label: 'Kelola Pengguna', selected: selected == 'users', onTap: onUsers),
                  const Divider(height: 24),
                  _DrawerItem(icon: Icons.person_outline, label: 'Profil Saya', selected: selected == 'profile', onTap: onProfile),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
              child: _DrawerItem(icon: Icons.logout, label: 'Keluar', selected: false, onTap: onLogout, danger: true),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  final AppUser user;

  const _ProfileAvatar({required this.user});

  @override
  Widget build(BuildContext context) {
    ImageProvider<Object>? image;
    if (user.profilePhotoBase64.isNotEmpty) {
      try {
        image = MemoryImage(base64Decode(user.profilePhotoBase64));
      } on FormatException {
        image = null;
      }
    } else if (user.profilePhotoPath.isNotEmpty) {
      image = NetworkImage(
        ApiService().profilePhotoUrl(user.profilePhotoPath),
      );
    }

    return CircleAvatar(
      radius: 32,
      backgroundColor: Colors.white,
      child: image == null
          ? const Icon(
              Icons.person_outline_rounded,
              size: 38,
              color: Color(0xFF123B78),
            )
          : ClipOval(
              child: Image(
                image: image,
                width: 64,
                height: 64,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const Icon(
                  Icons.person_outline_rounded,
                  size: 38,
                  color: Color(0xFF123B78),
                ),
              ),
            ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final bool danger;

  const _DrawerItem({required this.icon, required this.label, required this.selected, required this.onTap, this.danger = false});

  @override
  Widget build(BuildContext context) {
    final color = danger ? const Color(0xFFB74D3E) : const Color(0xFF123B78);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        selected: selected,
        selectedTileColor: const Color(0xFFEAF0FA),
        leading: Icon(icon, color: color),
        title: Text(label, style: TextStyle(color: color, fontWeight: selected ? FontWeight.w800 : FontWeight.w600)),
        onTap: onTap,
      ),
    );
  }
}
