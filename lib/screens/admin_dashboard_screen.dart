import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../main.dart';
import '../models/room_model.dart';
import '../models/room_schedule_model.dart';
import '../models/user_model.dart';
import '../widgets/app_drawer.dart';
import '../widgets/campus_logo.dart';
import '../widgets/room_schedule_card.dart';
import 'course_schedule_screen.dart';
import 'login_screen.dart';
import 'profile_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  final String initialView;
  const AdminDashboardScreen({super.key, this.initialView = 'rooms'});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  AppUser? _admin;
  List<RoomModel> _rooms = [];
  List<RoomSchedule> _schedules = [];
  List<AppUser> _users = [];
  bool _loading = true;
  Timer? _pollTimer;
  late String _view;

  @override
  void initState() {
    super.initState();
    _view = widget.initialView;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _load();
      _pollTimer = Timer.periodic(
        const Duration(seconds: 30),
        (_) {
          _loadRooms();
          _loadSchedules();
        },
      );
    });
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final api = context.read<AppState>().api;
    _admin ??= await api.getSavedUser();
    await Future.wait([_loadRooms(), _loadUsers(), _loadSchedules()]);
  }

  Future<void> _loadRooms() async {
    try {
      final rooms = await context.read<AppState>().api.getRooms();
      if (mounted) {
        setState(() => _rooms = rooms);
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }

  Future<void> _loadUsers() async {
    try {
      final users = await context.read<AppState>().api.getUsers();
      if (mounted) {
        setState(() {
          _users = users;
          _loading = false;
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _loadSchedules() async {
    try {
      final schedules = await context.read<AppState>().api.getSchedules();
      if (mounted) setState(() => _schedules = schedules);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }

  Future<void> _logout() async {
    await context.read<AppState>().api.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  Future<void> _setView(String view) async {
    Navigator.of(context).pop();
    setState(() {
      _view = view;
      _loading = true;
    });
    if (view == 'users') {
      await _loadUsers();
    } else if (view == 'schedules') {
      await _loadSchedules();
      if (mounted) setState(() => _loading = false);
    } else {
      await _loadRooms();
      if (mounted) setState(() => _loading = false);
    }
  }

  void _openProfile() {
    final admin = _admin;
    if (admin == null) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => ProfileScreen(user: admin)),
    );
  }

  Future<void> _verifySchedule(RoomSchedule schedule) async {
    try {
      await context.read<AppState>().api.verifySchedule(schedule.id);
      await _loadSchedules();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }

  Future<void> _cancelSchedule(RoomSchedule schedule) async {
    try {
      await context.read<AppState>().api.cancelSchedule(schedule.id);
      await _loadSchedules();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }

  Future<void> _roomDialog({RoomModel? room}) async {
    final code = TextEditingController(text: room?.roomCode);
    final name = TextEditingController(text: room?.roomName);
    final building = TextEditingController(text: room?.building);
    final floor = TextEditingController(text: room?.floor);
    final capacity = TextEditingController(text: room?.capacity.toString());
    final selectedFacilities = <String>{...(room?.facilities ?? const [])};
    var category = room?.category ?? 'classroom';

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(room == null ? 'Tambah Ruangan' : 'Edit Ruangan'),
          content: SizedableDialog(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: code,
                  decoration: const InputDecoration(labelText: 'Kode Ruangan'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: name,
                  decoration: const InputDecoration(labelText: 'Nama Ruangan'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: category,
                  decoration: const InputDecoration(labelText: 'Kategori'),
                  items: const [
                    DropdownMenuItem(
                      value: 'classroom',
                      child: Text('Ruang Kelas'),
                    ),
                    DropdownMenuItem(
                      value: 'laboratory',
                      child: Text('Laboratorium'),
                    ),
                    DropdownMenuItem(value: 'hall', child: Text('Aula')),
                  ],
                  onChanged: (value) =>
                      setDialogState(() => category = value ?? 'classroom'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: building,
                  decoration: const InputDecoration(labelText: 'Gedung'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: floor,
                  decoration: const InputDecoration(labelText: 'Lantai'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: capacity,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Kapasitas'),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 6,
                  children:
                      ['Projector', 'AC', 'Wi-Fi', 'Whiteboard', 'Komputer']
                          .map(
                            (facility) => FilterChip(
                              label: Text(facility),
                              selected: selectedFacilities.contains(facility),
                              onSelected: (selected) => setDialogState(
                                () => selected
                                    ? selectedFacilities.add(facility)
                                    : selectedFacilities.remove(facility),
                              ),
                            ),
                          )
                          .toList(),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
    if (result != true) return;
    if (!mounted) return;
    final payload = {
      'room_code': code.text.trim(),
      'room_name': name.text.trim(),
      'category': category,
      'building': building.text.trim(),
      'floor': floor.text.trim(),
      'capacity': int.tryParse(capacity.text) ?? 0,
      'facilities': selectedFacilities.toList(),
      'status': room?.status ?? 'kosong',
    };
    try {
      final api = context.read<AppState>().api;
      if (room == null) {
        await api.createRoom(payload);
      } else {
        await api.updateRoom(room.id, payload);
      }
      await _loadRooms();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }

  Future<void> _userDialog({AppUser? user}) async {
    final name = TextEditingController(text: user?.name);
    final identifier = TextEditingController(text: user?.identifier);
    final email = TextEditingController(text: user?.email);
    final password = TextEditingController();
    final className = TextEditingController(text: user?.className);
    final studyProgram = TextEditingController(text: user?.studyProgram);
    final faculty = TextEditingController(text: user?.faculty);
    var role = user?.role ?? 'user';
    var isRepresentative = user?.isProgramRepresentative ?? false;

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(user == null ? 'Tambah Pengguna' : 'Edit Pengguna'),
          content: SizedableDialog(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: name,
                  decoration: const InputDecoration(labelText: 'Nama'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: identifier,
                  decoration: const InputDecoration(labelText: 'NIM/NIDN'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: email,
                  decoration: const InputDecoration(labelText: 'Email'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: password,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: user == null
                        ? 'Kata sandi'
                        : 'Kata sandi baru (opsional)',
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: role,
                  decoration: const InputDecoration(labelText: 'Role'),
                  items: const [
                    DropdownMenuItem(value: 'user', child: Text('Mahasiswa')),
                    DropdownMenuItem(value: 'admin', child: Text('Admin')),
                  ],
                  onChanged: (value) => setDialogState(() {
                    role = value ?? 'user';
                    if (role == 'admin') isRepresentative = false;
                  }),
                ),
                if (role == 'user') ...[
                  const SizedBox(height: 10),
                  TextField(
                    controller: className,
                    decoration: const InputDecoration(labelText: 'Kelas'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: studyProgram,
                    decoration: const InputDecoration(
                      labelText: 'Program Studi',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: faculty,
                    decoration: const InputDecoration(labelText: 'Fakultas'),
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: isRepresentative,
                    title: const Text('Perwakilan Program Studi'),
                    subtitle: const Text(
                      'Maksimal satu perwakilan untuk setiap program studi.',
                    ),
                    onChanged: (value) => setDialogState(
                      () => isRepresentative = value ?? false,
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
    if (result != true) return;
    if (!mounted) return;
    final payload = {
      'name': name.text.trim(),
      'identifier': identifier.text.trim(),
      'email': email.text.trim(),
      'role': role,
      'class_name': role == 'user' && className.text.trim().isNotEmpty
          ? className.text.trim()
          : null,
      'study_program': role == 'user' && studyProgram.text.trim().isNotEmpty
          ? studyProgram.text.trim()
          : null,
      'faculty': role == 'user' && faculty.text.trim().isNotEmpty
          ? faculty.text.trim()
          : null,
      'is_program_representative': role == 'user' && isRepresentative,
      if (password.text.isNotEmpty) 'password': password.text,
    };
    try {
      final api = context.read<AppState>().api;
      if (user == null) {
        await api.createUser(payload);
      } else {
        await api.updateUser(user.id, payload);
      }
      await _loadUsers();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }

  Future<void> _confirmDelete({
    required String title,
    required Future<void> Function() action,
  }) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content: Text(title),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      try {
        await action();
        await _load();
      } catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(error.toString())));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final admin =
        _admin ??
        const AppUser(
          id: 0,
          name: 'Administrator',
          identifier: '',
          email: '',
          role: 'admin',
        );
    final title = switch (_view) {
      'schedules' => 'Jadwal Pengganti',
      'users' => 'Kelola Pengguna',
      _ => 'Semua Ruangan',
    };
    return Scaffold(
      drawer: AppDrawer(
        user: admin,
        selected: _view,
        onRooms: () => _setView('rooms'),
        onSchedules: () => _setView('schedules'),
        onCourseSchedules: () {
          Navigator.of(context).pop();
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => CourseScheduleScreen(user: admin),
            ),
          );
        },
        onUsers: () => _setView('users'),
        onProfile: _openProfile,
        onLogout: _logout,
      ),
      appBar: AppBar(
        title: Row(
          children: [
            const CampusLogo(size: 38),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _load,
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _view == 'users'
          ? _usersTab()
          : _view == 'schedules'
          ? _schedulesTab()
          : _roomsTab(),
    );
  }

  Widget _schedulesTab() {
    return RefreshIndicator(
      onRefresh: _loadSchedules,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            '${_schedules.length} Jadwal',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          if (_schedules.isEmpty)
            const Padding(
              padding: EdgeInsets.all(40),
              child: Center(child: Text('Belum ada jadwal pengganti')),
            )
          else
            ..._schedules.map(
              (schedule) => RoomScheduleCard(
                schedule: schedule,
                showStudent: true,
                onVerify: () => _verifySchedule(schedule),
                onCancel: schedule.isPending
                    ? () => _cancelSchedule(schedule)
                    : null,
              ),
            ),
        ],
      ),
    );
  }

  Widget _roomsTab() {
    return RefreshIndicator(
      onRefresh: _loadRooms,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${_rooms.length} Ruangan',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              FilledButton.icon(
                onPressed: () => _roomDialog(),
                icon: const Icon(Icons.add),
                label: const Text('Tambah'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 16,
            children: [
              _roomStatusLegend(
                color: Color(0xFF1E5AAF),
                label: 'Digunakan',
              ),
              _roomStatusLegend(
                color: Color(0xFF2AAE7D),
                label: 'Kosong',
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_rooms.isEmpty)
            const Padding(
              padding: EdgeInsets.all(40),
              child: Center(child: Text('Belum ada ruangan')),
            )
          else
            Card(
              clipBehavior: Clip.antiAlias,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columnSpacing: 20,
                  columns: const [
                    DataColumn(label: Text('Ruangan')),
                    DataColumn(label: Text('Kode')),
                    DataColumn(label: Text('Status')),
                    DataColumn(label: Text('Aksi')),
                  ],
                  rows: _rooms.map((room) {
                    final statusColor = room.isAvailable
                        ? const Color(0xFF2AAE7D)
                        : const Color(0xFF1E5AAF);
                    return DataRow(
                      cells: [
                        DataCell(
                          SizedBox(
                            width: 150,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  room.roomName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  '${room.building}, Lantai ${room.floor}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF68758A),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        DataCell(Text(room.roomCode)),
                        DataCell(
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  color: statusColor,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                room.isAvailable ? 'Kosong' : 'Digunakan',
                                style: TextStyle(
                                  color: statusColor,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        DataCell(
                          PopupMenuButton<String>(
                            onSelected: (value) async {
                              final api = context.read<AppState>().api;
                              if (value == 'edit') {
                                await _roomDialog(room: room);
                              }
                              if (value == 'reset') {
                                await api
                                    .releaseRoom(room.id)
                                    .then((_) => _loadRooms());
                              }
                              if (value == 'delete') {
                                await _confirmDelete(
                                  title: 'Hapus ${room.roomName}?',
                                  action: () => api.deleteRoom(room.id),
                                );
                              }
                            },
                            itemBuilder: (_) => [
                              const PopupMenuItem(
                                value: 'edit',
                                child: Text('Edit'),
                              ),
                              if (!room.isAvailable)
                                const PopupMenuItem(
                                  value: 'reset',
                                  child: Text('Reset Status'),
                                ),
                              const PopupMenuItem(
                                value: 'delete',
                                child: Text('Hapus'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _roomStatusLegend({
    required Color color,
    required String label,
  }) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 6),
      Text(label, style: const TextStyle(color: Color(0xFF68758A))),
    ],
  );

  Widget _usersTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                '${_users.length} Pengguna',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            FilledButton.icon(
              onPressed: () => _userDialog(),
              icon: const Icon(Icons.person_add),
              label: const Text('Tambah'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ..._users.map(
          (user) => Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: user.isAdmin
                    ? const Color(0xFFF2C94C)
                    : const Color(0xFF123B78),
                foregroundColor: user.isAdmin
                    ? const Color(0xFF123B78)
                    : Colors.white,
                child: Text(
                  user.name.isEmpty ? '?' : user.name[0].toUpperCase(),
                ),
              ),
              title: Text(
                user.name,
                style: const TextStyle(fontWeight: FontWeight.w800),
              ),
              subtitle: Text(
                '${user.identifier} • ${user.email}\nRole: ${user.role == 'user' ? 'Mahasiswa' : 'Admin'}',
              ),
              isThreeLine: true,
              trailing: PopupMenuButton<String>(
                onSelected: (value) async {
                  final api = context.read<AppState>().api;
                  if (value == 'edit') {
                    await _userDialog(user: user);
                    if (!mounted) return;
                  }
                  if (value == 'delete') {
                    if (user.id == _admin?.id) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Admin tidak dapat menghapus akun sendiri.',
                          ),
                        ),
                      );
                    } else {
                      await _confirmDelete(
                        title: 'Hapus akun ${user.name}?',
                        action: () => api.deleteUser(user.id),
                      );
                    }
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'edit', child: Text('Edit')),
                  PopupMenuItem(value: 'delete', child: Text('Hapus')),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class SizedableDialog extends StatelessWidget {
  final Widget child;
  const SizedableDialog({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return SizedBox(width: 460, child: SingleChildScrollView(child: child));
  }
}
