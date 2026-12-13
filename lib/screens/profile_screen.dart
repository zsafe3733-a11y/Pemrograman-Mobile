import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../main.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../widgets/app_drawer.dart';
import 'admin_dashboard_screen.dart';
import 'course_schedule_screen.dart';
import 'login_screen.dart';
import 'user_dashboard_screen.dart';

class ProfileScreen extends StatefulWidget {
  final AppUser user;
  const ProfileScreen({super.key, required this.user});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late AppUser _user;
  bool _uploadingPhoto = false;

  @override
  void initState() {
    super.initState();
    _user = widget.user;
  }

  Future<void> _logout(BuildContext context) async {
    await context.read<AppState>().api.logout();
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
  }

  Future<void> _pickProfilePhoto() async {
    setState(() => _uploadingPhoto = true);
    try {
      final api = context.read<AppState>().api;
      final file = await ImagePicker().pickImage(source: ImageSource.gallery);
      if (file == null || !mounted) return;

      final fileSize = await file.length();
      if (!mounted) return;
      if (fileSize > ApiService.maxProfilePhotoBytes) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ukuran foto maksimal 1 MB.')),
        );
        return;
      }

      final bytes = await file.readAsBytes();
      if (!mounted) return;
      if (bytes.length > ApiService.maxProfilePhotoBytes) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ukuran foto maksimal 1 MB.')),
        );
        return;
      }

      final updated = await api.uploadProfilePhoto(bytes, file.name);
      if (!mounted) return;
      setState(() => _user = updated);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Foto profil berhasil diperbarui.')),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString())),
        );
      }
    } finally {
      if (mounted) setState(() => _uploadingPhoto = false);
    }
  }

  ImageProvider<Object>? _photoProvider(BuildContext context) {
    if (_user.profilePhotoBase64.isNotEmpty) {
      try {
        return MemoryImage(base64Decode(_user.profilePhotoBase64));
      } on FormatException {
        return null;
      }
    }
    if (_user.profilePhotoPath.isNotEmpty) {
      final api = context.read<AppState>().api;
      return NetworkImage(api.profilePhotoUrl(_user.profilePhotoPath));
    }
    return null;
  }

  Widget _avatarFallback() => Text(
        _user.name.isEmpty ? '?' : _user.name[0].toUpperCase(),
        style: TextStyle(
          fontSize: 34,
          fontWeight: FontWeight.w800,
          color: _user.isAdmin ? const Color(0xFF123B78) : Colors.white,
        ),
      );

  void _openRooms(BuildContext context) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => _user.isAdmin
            ? const AdminDashboardScreen(initialView: 'rooms')
            : const UserDashboardScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final photoProvider = _photoProvider(context);
    return Scaffold(
      drawer: AppDrawer(
        user: _user,
        selected: 'profile',
        onRooms: () => _openRooms(context),
        onSchedules: () => Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (_) => _user.isAdmin
                ? const AdminDashboardScreen(initialView: 'schedules')
                : const UserDashboardScreen(),
          ),
        ),
        onCourseSchedules: () {
          Navigator.of(context).pop();
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => CourseScheduleScreen(user: _user),
            ),
          );
        },
        onUsers: _user.isAdmin ? () => Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const AdminDashboardScreen(initialView: 'users'))) : null,
        onProfile: () => Navigator.of(context).pop(),
        onLogout: () => _logout(context),
      ),
      appBar: AppBar(title: const Text('Profil Saya')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      CircleAvatar(
                        radius: 44,
                        backgroundColor: _user.isAdmin
                            ? const Color(0xFFF2C94C)
                            : const Color(0xFF123B78),
                        child: photoProvider == null
                            ? _avatarFallback()
                            : ClipOval(
                                child: Image(
                                  image: photoProvider,
                                  width: 88,
                                  height: 88,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => Center(
                                    child: _avatarFallback(),
                                  ),
                                ),
                              ),
                      ),
                      Positioned(
                        right: -4,
                        bottom: -4,
                        child: Material(
                          color: const Color(0xFFF2C94C),
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: _uploadingPhoto ? null : _pickProfilePhoto,
                            child: SizedBox(
                              width: 36,
                              height: 36,
                              child: Center(
                                child: _uploadingPhoto
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Icon(
                                        Icons.camera_alt_outlined,
                                        size: 19,
                                        color: Color(0xFF123B78),
                                      ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(_user.name, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: Color(0xFF17355E))),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(color: const Color(0xFFEAF0FA), borderRadius: BorderRadius.circular(20)),
                    child: Text(_user.isAdmin ? 'Administrator' : 'Mahasiswa', style: const TextStyle(color: Color(0xFF123B78), fontWeight: FontWeight.w700)),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Foto profil maksimum 1 MB',
                    style: TextStyle(fontSize: 12, color: Color(0xFF68758A)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                _ProfileItem(icon: Icons.badge_outlined, label: _user.isAdmin ? 'ID Admin' : 'NIM/NIDN', value: _user.identifier),
                if (!_user.isAdmin) ...[
                  const Divider(height: 1),
                  _ProfileItem(icon: Icons.class_outlined, label: 'Kelas', value: _user.className),
                  const Divider(height: 1),
                  _ProfileItem(icon: Icons.school_outlined, label: 'Program Studi', value: _user.studyProgram),
                  const Divider(height: 1),
                  _ProfileItem(icon: Icons.account_balance_outlined, label: 'Fakultas', value: _user.faculty),
                ],
                const Divider(height: 1),
                _ProfileItem(icon: Icons.email_outlined, label: 'Email', value: _user.email),
                const Divider(height: 1),
                _ProfileItem(icon: Icons.security_outlined, label: 'Hak Akses', value: _user.isAdmin ? 'Administrator' : 'Mahasiswa'),
              ],
            ),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: () => _logout(context),
            icon: const Icon(Icons.logout),
            label: const Text('Keluar dari Aplikasi'),
            style: OutlinedButton.styleFrom(foregroundColor: const Color(0xFFB74D3E), minimumSize: const Size.fromHeight(48)),
          ),
        ],
      ),
    );
  }
}

class _ProfileItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _ProfileItem({required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF123B78)),
      title: Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF68758A))),
      subtitle: Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF17355E))),
    );
  }
}
