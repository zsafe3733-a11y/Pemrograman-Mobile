import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../main.dart';
import '../models/course_schedule_model.dart';
import '../models/room_model.dart';
import '../models/user_model.dart';

class CourseScheduleScreen extends StatefulWidget {
  final AppUser user;

  const CourseScheduleScreen({super.key, required this.user});

  @override
  State<CourseScheduleScreen> createState() => _CourseScheduleScreenState();
}

class _CourseScheduleScreenState extends State<CourseScheduleScreen> {
  static const _days = {
    1: 'Senin',
    2: 'Selasa',
    3: 'Rabu',
    4: 'Kamis',
    5: 'Jumat',
    6: 'Sabtu',
    7: 'Minggu',
  };

  List<CourseScheduleModel> _schedules = [];
  List<RoomModel> _rooms = [];
  bool _loading = true;
  bool _saving = false;

  bool get _canManage =>
      !widget.user.isAdmin && widget.user.isProgramRepresentative;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final api = context.read<AppState>().api;
      final schedules = await api.getCourseSchedules();
      final rooms = await api.getRooms();
      if (mounted) {
        setState(() {
          _schedules = schedules;
          _rooms = rooms;
        });
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _createSchedule() async {
    if (!_canManage || _rooms.isEmpty) return;

    final courseName = TextEditingController();
    final className = TextEditingController(text: widget.user.className);
    final lecturerName = TextEditingController();
    final courseUrl = TextEditingController();
    final formKey = GlobalKey<FormState>();
    var dayOfWeek = 1;
    int? roomId = _rooms.first.id;
    var startTime = const TimeOfDay(hour: 8, minute: 0);
    var endTime = const TimeOfDay(hour: 10, minute: 0);
    final semesterStart =
        _schedules.isNotEmpty
            ? DateTime.tryParse(_schedules.first.semesterStartsOn)
            : null;
    final semesterEnd =
        _schedules.isNotEmpty
            ? DateTime.tryParse(_schedules.first.semesterEndsOn)
            : null;
    var startsOn = semesterStart ?? DateTime.now();
    var endsOn = semesterEnd ?? DateTime.now().add(const Duration(days: 120));

    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Tambah Jadwal Mata Kuliah'),
          content: SizedBox(
            width: 440,
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: courseName,
                      decoration: const InputDecoration(labelText: 'Nama MK'),
                      validator: _required,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: className,
                      decoration: const InputDecoration(labelText: 'Kelas'),
                      validator: _required,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: lecturerName,
                      decoration: const InputDecoration(labelText: 'Nama dosen'),
                      validator: _required,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: courseUrl,
                      decoration: const InputDecoration(
                        labelText: 'Link mata kuliah (opsional)',
                      ),
                      keyboardType: TextInputType.url,
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<int>(
                      initialValue: dayOfWeek,
                      decoration: const InputDecoration(labelText: 'Hari'),
                      items: _days.entries
                          .map(
                            (entry) => DropdownMenuItem(
                              value: entry.key,
                              child: Text(entry.value),
                            ),
                          )
                          .toList(),
                      onChanged: (value) =>
                          setDialogState(() => dayOfWeek = value ?? 1),
                    ),
                    const SizedBox(height: 10),
                    DropdownButtonFormField<int>(
                      initialValue: roomId,
                      decoration: const InputDecoration(
                        labelText: 'Kode ruangan',
                      ),
                      items: _rooms
                          .map(
                            (room) => DropdownMenuItem(
                              value: room.id,
                              child: Text(room.roomCode),
                            ),
                          )
                          .toList(),
                      validator: (value) =>
                          value == null ? 'Pilih ruangan.' : null,
                      onChanged: (value) =>
                          setDialogState(() => roomId = value),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () async {
                            final picked = await showTimePicker(
                              context: dialogContext,
                              initialTime: startTime,
                            );
                            if (picked != null) {
                              setDialogState(() => startTime = picked);
                            }
                          },
                          icon: const Icon(Icons.play_arrow),
                          label: Text('Mulai ${_formatTime(startTime)}'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () async {
                            final picked = await showTimePicker(
                              context: dialogContext,
                              initialTime: endTime,
                            );
                            if (picked != null) {
                              setDialogState(() => endTime = picked);
                            }
                          },
                          icon: const Icon(Icons.stop),
                          label: Text('Selesai ${_formatTime(endTime)}'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: dialogContext,
                              initialDate: startsOn,
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2035),
                            );
                            if (picked != null) {
                              setDialogState(() => startsOn = picked);
                            }
                          },
                          icon: const Icon(Icons.calendar_today_outlined),
                          label: Text('Mulai ${_dateLabel(startsOn)}'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: dialogContext,
                              initialDate: endsOn,
                              firstDate: DateTime(2020),
                              lastDate: DateTime(2035),
                            );
                            if (picked != null) {
                              setDialogState(() => endsOn = picked);
                            }
                          },
                          icon: const Icon(Icons.event_outlined),
                          label: Text('Selesai ${_dateLabel(endsOn)}'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                if (_minutes(endTime) <= _minutes(startTime)) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    const SnackBar(
                      content: Text('Jam selesai harus lebih besar dari jam mulai.'),
                    ),
                  );
                  return;
                }
                if (endsOn.isBefore(startsOn)) {
                  ScaffoldMessenger.of(dialogContext).showSnackBar(
                    const SnackBar(
                      content: Text('Tanggal semester tidak valid.'),
                    ),
                  );
                  return;
                }
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );

    if (result != true || roomId == null || !mounted) return;
    setState(() => _saving = true);
    try {
      await context.read<AppState>().api.createCourseSchedule({
        'class_name': className.text.trim(),
        'course_name': courseName.text.trim(),
        'course_url': courseUrl.text.trim().isEmpty
            ? null
            : courseUrl.text.trim(),
        'lecturer_name': lecturerName.text.trim(),
        'room_id': roomId,
        'day_of_week': dayOfWeek,
        'start_time': _formatTime(startTime),
        'end_time': _formatTime(endTime),
        'semester_starts_on': _dateIso(startsOn),
        'semester_ends_on': _dateIso(endsOn),
      });
      await _load();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _deleteSchedule(CourseScheduleModel schedule) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus jadwal?'),
        content: Text('Hapus ${schedule.courseName} dari jadwal prodi?'),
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
    if (confirmed != true || !mounted) return;
    final api = context.read<AppState>().api;
    try {
      await api.deleteCourseSchedule(schedule.id);
      await _load();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }

  String? _required(String? value) =>
      value == null || value.trim().isEmpty ? 'Wajib diisi.' : null;

  int _minutes(TimeOfDay time) => time.hour * 60 + time.minute;

  String _formatTime(TimeOfDay time) =>
      '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';

  String _dateIso(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  String _dateLabel(DateTime date) =>
      '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Jadwal Prodi'),
        actions: [
          IconButton(
            onPressed: _loading ? null : _load,
            tooltip: 'Perbarui',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      floatingActionButton: _canManage
          ? FloatingActionButton.extended(
              onPressed: _saving ? null : _createSchedule,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.add),
              label: const Text('Tambah Jadwal'),
            )
          : null,
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    widget.user.isAdmin
                        ? 'Jadwal mata kuliah seluruh program studi'
                        : '${widget.user.studyProgram} • Kelas ${widget.user.className}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF17355E),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _canManage
                        ? 'Anda adalah perwakilan prodi. Jadwal ini dipakai untuk mencegah pemesanan ruangan saat kuliah berlangsung.'
                        : 'Jadwal dikelola oleh satu perwakilan untuk setiap program studi.',
                    style: const TextStyle(color: Color(0xFF68758A)),
                  ),
                  const SizedBox(height: 14),
                  if (_schedules.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(child: Text('Belum ada jadwal mata kuliah.')),
                    )
                  else
                    ..._schedules.map(_scheduleCard),
                  if (_canManage && _rooms.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(top: 12),
                      child: Text(
                        'Tidak ada ruangan yang dapat dipilih. Periksa data ruangan terlebih dahulu.',
                      ),
                    ),
                ],
              ),
            ),
    );
  }

  Widget _scheduleCard(CourseScheduleModel schedule) {
    final start = _timeLabel(schedule.startTime);
    final end = _timeLabel(schedule.endTime);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    schedule.courseName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF17355E),
                    ),
                  ),
                ),
                if (_canManage)
                  IconButton(
                    onPressed: () => _deleteSchedule(schedule),
                    tooltip: 'Hapus jadwal',
                    icon: const Icon(Icons.delete_outline),
                    color: const Color(0xFFB74D3E),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            _ScheduleDetail(
              icon: Icons.calendar_month_outlined,
              text: '${schedule.dayName}, $start–$end WIB',
            ),
            _ScheduleDetail(
              icon: Icons.meeting_room_outlined,
              text: '${schedule.room.roomCode} • Kelas ${schedule.className}',
            ),
            _ScheduleDetail(
              icon: Icons.person_outline,
              text: schedule.lecturerName,
            ),
            _ScheduleDetail(
              icon: Icons.date_range_outlined,
              text:
                  '${schedule.semesterStartsOn} – ${schedule.semesterEndsOn}',
            ),
            if (schedule.courseUrl?.isNotEmpty == true)
              SelectableText(
                schedule.courseUrl!,
                style: const TextStyle(
                  color: Color(0xFF1E5AAF),
                  fontSize: 12,
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _timeLabel(String value) =>
      value.length >= 5 ? value.substring(0, 5) : value;
}

class _ScheduleDetail extends StatelessWidget {
  final IconData icon;
  final String text;

  const _ScheduleDetail({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(
      children: [
        Icon(icon, size: 17, color: const Color(0xFF68758A)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(color: Color(0xFF68758A)),
          ),
        ),
      ],
    ),
  );
}
