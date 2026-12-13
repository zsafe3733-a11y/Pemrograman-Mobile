import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../main.dart';
import '../models/room_model.dart';
import '../models/room_schedule_model.dart';
import '../models/user_model.dart';
import '../widgets/app_drawer.dart';
import '../widgets/campus_logo.dart';
import '../widgets/room_card.dart';
import '../widgets/room_schedule_card.dart';
import 'course_schedule_screen.dart';
import 'login_screen.dart';
import 'profile_screen.dart';

class UserDashboardScreen extends StatefulWidget {
  const UserDashboardScreen({super.key});

  @override
  State<UserDashboardScreen> createState() => _UserDashboardScreenState();
}

class _UserDashboardScreenState extends State<UserDashboardScreen> {
  AppUser? _user;
  List<RoomModel> _allRooms = [];
  List<RoomSchedule> _schedules = [];
  DateTime? _selectedDate;
  TimeOfDay? _selectedStartTime;
  TimeOfDay? _selectedEndTime;
  String _search = '';
  bool _loading = true;
  Timer? _pollTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
    _pollTimer = Timer.periodic(const Duration(seconds: 30), (_) => _load());
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final api = context.read<AppState>().api;
      _user ??= await api.getSavedUser();
      final schedules = await api.getSchedules();
      final rooms = _selectedDate != null &&
              _selectedStartTime != null &&
              _selectedEndTime != null &&
              _validRange &&
              _validFutureSchedule
          ? await api.getAvailableRooms(
              date: _dateString(_selectedDate!),
              startTime: _formatTime(_selectedStartTime!),
              endTime: _formatTime(_selectedEndTime!),
            )
          : <RoomModel>[];
      if (!mounted) return;
      setState(() {
        _schedules = schedules;
        _allRooms = rooms
            .where(
              (room) =>
                  _search.isEmpty ||
                  room.roomCode.toLowerCase().contains(_search.toLowerCase()) ||
                  room.roomName.toLowerCase().contains(_search.toLowerCase()) ||
                  room.building.toLowerCase().contains(_search.toLowerCase()),
            )
            .toList();
        _loading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _loading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  Future<void> _useRoom(RoomModel room) async {
    final activityController = TextEditingController();
    final accepted = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: MediaQuery.viewInsetsOf(sheetContext).bottom + 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Gunakan ${room.roomName}', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            Text('Jadwal ${_dateLabel(_selectedDate!)} • ${_formatTime(_selectedStartTime!)}–${_formatTime(_selectedEndTime!)}', style: const TextStyle(color: Color(0xFF68758A))),
            const SizedBox(height: 12),
            TextField(controller: activityController, decoration: const InputDecoration(labelText: 'Mata kuliah/kegiatan pengganti')),
            const SizedBox(height: 18),
            SizedBox(width: double.infinity, height: 48, child: FilledButton(onPressed: () => Navigator.pop(sheetContext, true), child: const Text('Konfirmasi Gunakan'))),
          ],
        ),
      ),
    );
    if (accepted != true) return;
    if (!mounted) return;
    if (activityController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Deskripsi kegiatan wajib diisi.')));
      return;
    }
    final api = context.read<AppState>().api;
    try {
      await api.createSchedule(
        roomId: room.id,
        date: _dateString(_selectedDate!),
        startTime: _formatTime(_selectedStartTime!),
        endTime: _formatTime(_selectedEndTime!),
        activityNote: activityController.text.trim(),
      );
      if (!mounted) return;
      await _load();
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  Future<void> _verifySchedule(RoomSchedule schedule) async {
    try {
      await context.read<AppState>().api.verifySchedule(schedule.id);
      await _load();
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  Future<void> _cancelSchedule(RoomSchedule schedule) async {
    try {
      await context.read<AppState>().api.cancelSchedule(schedule.id);
      await _load();
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
    }
  }

  Future<void> _selectDate() async {
    final today = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? today,
      firstDate: DateTime(today.year, today.month, today.day),
      lastDate: DateTime(today.year + 1, today.month, today.day),
      helpText: 'Pilih tanggal penggunaan',
    );
    if (date != null && mounted) {
      setState(() => _selectedDate = date);
      await _load();
    }
  }

  Future<void> _selectTime({required bool start}) async {
    final initial = start
        ? _selectedStartTime ?? TimeOfDay.now()
        : _selectedEndTime ?? TimeOfDay(hour: (TimeOfDay.now().hour + 1) % 24, minute: TimeOfDay.now().minute);
    final time = await showTimePicker(
      context: context,
      initialTime: initial,
      helpText: start ? 'Pilih jam mulai' : 'Pilih jam selesai',
    );
    if (time != null && mounted) {
      setState(() {
        if (start) {
          _selectedStartTime = time;
        } else {
          _selectedEndTime = time;
        }
      });
      await _load();
    }
  }

  Future<void> _logout() async {
    await context.read<AppState>().api.logout();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
  }

  String _formatTime(TimeOfDay time) => '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

  bool get _validRange => _selectedStartTime != null &&
      _selectedEndTime != null &&
      (_selectedEndTime!.hour * 60 + _selectedEndTime!.minute) >
          (_selectedStartTime!.hour * 60 + _selectedStartTime!.minute);

  bool get _validFutureSchedule {
    if (_selectedDate == null || _selectedStartTime == null) return false;
    final startsAt = DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      _selectedStartTime!.hour,
      _selectedStartTime!.minute,
    );
    return startsAt.isAfter(DateTime.now());
  }

  String _dateString(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  String _dateLabel(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

  Future<void> _bookedSchedules() async {
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final user = _user ?? const AppUser(id: 0, name: 'Pengguna', identifier: '', email: '', role: 'user');
    final filtersReady = _selectedDate != null && _selectedStartTime != null && _selectedEndTime != null;
    return Scaffold(
      drawer: AppDrawer(
        user: user,
        selected: 'schedules',
        onRooms: () => Navigator.of(context).pop(),
        onSchedules: () => Navigator.of(context).pop(),
        onCourseSchedules: () {
          Navigator.of(context).pop();
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => CourseScheduleScreen(user: user),
            ),
          );
        },
        onProfile: () => Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => ProfileScreen(user: user))),
        onLogout: _logout,
      ),
      appBar: AppBar(
        title: const Row(
          children: [
            CampusLogo(size: 38),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Jadwal Pengganti',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(onPressed: _load, tooltip: 'Refresh', icon: const Icon(Icons.refresh)),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text('Halo, ${user.name}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF17355E))),
            const Text('Cari ruangan kosong untuk mata kuliah yang tertunda'),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('1. Tentukan waktu penggunaan', style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF17355E))),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: _selectDate,
                      icon: const Icon(Icons.calendar_month_outlined),
                      label: Text(_selectedDate == null ? 'Pilih tanggal' : _dateLabel(_selectedDate!)),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () => _selectTime(start: true),
                          icon: const Icon(Icons.play_arrow),
                          label: Text(_selectedStartTime == null ? 'Jam mulai' : _formatTime(_selectedStartTime!)),
                        ),
                        OutlinedButton.icon(
                          onPressed: () => _selectTime(start: false),
                          icon: const Icon(Icons.stop),
                          label: Text(_selectedEndTime == null ? 'Jam selesai' : _formatTime(_selectedEndTime!)),
                        ),
                      ],
                    ),
                    if (_selectedStartTime != null && _selectedEndTime != null && !_validRange)
                      const Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: Text('Jam selesai harus lebih besar dari jam mulai.', style: TextStyle(color: Color(0xFFB74D3E))),
                      ),
                    if (_selectedDate != null && _selectedStartTime != null && !_validFutureSchedule)
                      const Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: Text('Tanggal dan jam mulai harus berada di masa depan.', style: TextStyle(color: Color(0xFFB74D3E))),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Expanded(child: Text('Jadwal saya', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Color(0xFF17355E)))),
                IconButton(onPressed: _bookedSchedules, tooltip: 'Perbarui jadwal', icon: const Icon(Icons.refresh)),
              ],
            ),
            if (_schedules.isEmpty)
              const Padding(padding: EdgeInsets.only(bottom: 12), child: Text('Belum ada jadwal pengganti.')),
            ..._schedules.map((schedule) => RoomScheduleCard(
              schedule: schedule,
              onVerify: () => _verifySchedule(schedule),
              onCancel: schedule.isPending ? () => _cancelSchedule(schedule) : null,
            )),
            const SizedBox(height: 8),
            Text(filtersReady && !_validRange ? 'Periksa kembali rentang jam.' : '2. Pilih ruangan yang tersedia', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Color(0xFF17355E))),
            const SizedBox(height: 10),
            TextField(
              decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Cari ruangan atau gedung'),
              onChanged: (value) {
                _search = value;
                _load();
              },
            ),
            if (_loading)
              const Padding(padding: EdgeInsets.all(40), child: Center(child: CircularProgressIndicator()))
            else if (!filtersReady)
              const Padding(padding: EdgeInsets.all(24), child: Center(child: Text('Pilih tanggal, jam mulai, dan jam selesai untuk melihat ketersediaan.')))
            else if (!_validRange)
              const Padding(padding: EdgeInsets.all(24), child: Center(child: Text('Rentang jam tidak valid.')))
            else if (!_validFutureSchedule)
              const Padding(padding: EdgeInsets.all(24), child: Center(child: Text('Pilih tanggal dan waktu mulai di masa depan.')))
            else if (_allRooms.isEmpty)
              const Padding(padding: EdgeInsets.all(40), child: Center(child: Text('Tidak ada ruangan kosong pada waktu tersebut.')))
            else
              ..._allRooms.map((room) => RoomCard(room: room, currentUser: user, actionLabel: 'Jadwalkan Pengganti', onUse: () => _useRoom(room), onRelease: () {})),
          ],
        ),
      ),
    );
  }
}
