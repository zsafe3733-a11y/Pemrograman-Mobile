import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/room_model.dart';
import '../models/course_schedule_model.dart';
import '../models/room_schedule_model.dart';
import '../models/user_model.dart';

class ApiException implements Exception {
  final int statusCode;
  final String message;
  const ApiException(this.statusCode, this.message);

  @override
  String toString() => message;
}

class ApiService {
  static const maxProfilePhotoBytes = 1024 * 1024;
  static bool mockMode = const bool.fromEnvironment(
    'MOCK_API',
    defaultValue: true,
  );
  static String baseUrlOverride = const String.fromEnvironment('API_BASE_URL');

  static final List<AppUser> _mockUsers = [
    const AppUser(
      id: 1,
      name: 'Administrator UHN',
      identifier: 'ADMIN001',
      email: 'admin@uhn.ac.id',
      role: 'admin',
    ),
    const AppUser(
      id: 2,
      name: 'Pascal Alshipa',
      identifier: '25170024',
      email: 'pascalalshipa@gmail.com',
      role: 'user',
      className: '3A',
      studyProgram: 'S1 Teknik Informatika',
      faculty: 'Sains Dan teknologi',
      isProgramRepresentative: true,
    ),
  ];

  static final List<RoomModel> _mockRooms = _buildMockRooms();
  static final List<RoomSchedule> _mockSchedules = [];
  static final List<CourseScheduleModel> _mockCourseSchedules =
      _buildMockCourseSchedules();

  static List<RoomModel> _buildMockRooms() {
    final rooms = <RoomModel>[];

    void addRoom(String code, int floor, String category, String name) {
      rooms.add(
        RoomModel(
          id: rooms.length + 1,
          roomCode: code,
          roomName: name,
          category: category,
          building: 'Gedung KPA',
          floor: 'Lantai $floor',
          capacity: 0,
          facilities: const [],
          status: 'kosong',
        ),
      );
    }

    for (var number = 101; number <= 120; number++) {
      final code = 'KPA $number';
      addRoom(code, 1, 'classroom', 'Ruang Kelas $code');
    }
    for (var number = 121; number <= 124; number++) {
      final code = 'LAB KPA $number';
      addRoom(code, 1, 'laboratory', 'Laboratorium KPA $number');
    }
    for (var number = 201; number <= 220; number++) {
      final code = 'KPA $number';
      addRoom(code, 2, 'classroom', 'Ruang Kelas $code');
    }
    addRoom('AULA', 2, 'hall', 'Aula Kampus Pendidikan');
    return rooms;
  }

  static List<CourseScheduleModel> _buildMockCourseSchedules() {
    const semesterStartsOn = '2026-08-21';
    const semesterEndsOn = '2027-01-22';
    final entries = [
      ('PEMROGRAMAN WEB LANJUT', 'https://edlink.id/panel/classes/2208534/', 'ZAENUL ARIF', 'LAB KPA 124', 5, '13:00', '15:30'),
      ('PEMROGRAMAN MOBILE LANJUT', 'https://edlink.id/panel/classes/2208442/', 'EKO BUDIHARTONO', 'LAB KPA 124', 5, '08:00', '10:30'),
      ('SISTEM BASIS DATA LANJUT', 'https://edlink.id/panel/classes/2208391/', 'AANG ALIM MURTOPO', 'LAB KPA 124', 4, '08:00', '10:30'),
      ('KALKULUS', 'https://edlink.id/panel/classes/2208363/', 'Nursiwi Awalia Novi, S.Si., S.Pd., M.Pd.', 'KPA 209', 3, '13:00', '15:30'),
      ('STRUKTUR DATA', 'https://edlink.id/panel/classes/2208305/', 'ULIL ALBAB', 'LAB KPA 123', 3, '10:00', '12:45'),
      ('LOGIKA INFORMATIKA', 'https://edlink.id/panel/classes/2208248/', 'Nursiwi Awalia Novi, S.Si., S.Pd., M.Pd.', 'KPA 109', 2, '13:00', '14:45'),
      ('BAHASA INGGRIS LANJUT', 'https://edlink.id/panel/classes/2208207/', 'SYAEFANI ARIF ROMADHON', 'KPA 110', 2, '10:30', '13:00'),
      ('DASAR JARINGAN KOMPUTER DAN LAN', 'https://edlink.id/panel/classes/2208163/', 'ZAENUL ARIF', 'LAB KPA 123', 1, '08:00', '10:30'),
    ];

    return [
      for (var index = 0; index < entries.length; index++)
        CourseScheduleModel(
          id: index + 1,
          studyProgram: 'S1 Teknik Informatika',
          className: '3A',
          courseName: entries[index].$1,
          courseUrl: entries[index].$2,
          lecturerName: entries[index].$3,
          room: _mockRooms.firstWhere(
            (room) => room.roomCode == entries[index].$4,
          ),
          dayOfWeek: entries[index].$5,
          startTime: entries[index].$6,
          endTime: entries[index].$7,
          semesterStartsOn: semesterStartsOn,
          semesterEndsOn: semesterEndsOn,
        ),
    ];
  }

  static RoomModel _mockRoomAtCurrentTime(RoomModel room) {
    final now = DateTime.now();
    final date =
        '${now.year.toString().padLeft(4, '0')}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final time =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    final course = _mockCourseSchedules.where((schedule) {
      return schedule.room.id == room.id &&
          schedule.dayOfWeek == now.weekday &&
          schedule.semesterStartsOn.compareTo(date) <= 0 &&
          schedule.semesterEndsOn.compareTo(date) >= 0 &&
          schedule.startTime.compareTo(time) <= 0 &&
          schedule.endTime.compareTo(time) > 0;
    }).firstOrNull;
    final replacementIsVerified = _mockSchedules.any(
      (schedule) =>
          schedule.room.id == room.id &&
          schedule.isVerified &&
          !schedule.startsAt.isAfter(now) &&
          schedule.endsAt.isAfter(now),
    );
    if (room.status != 'kosong' || (course == null && !replacementIsVerified)) {
      return room;
    }

    return RoomModel(
      id: room.id,
      roomCode: room.roomCode,
      roomName: room.roomName,
      category: room.category,
      building: room.building,
      floor: room.floor,
      capacity: room.capacity,
      facilities: room.facilities,
      status: 'digunakan',
      currentUser: room.currentUser,
      activityNote: room.activityNote ?? course?.courseName,
      startedAt: room.startedAt,
      estimatedEndAt: room.estimatedEndAt,
    );
  }

  String get baseUrl {
    if (baseUrlOverride.isNotEmpty) return baseUrlOverride;
    if (kIsWeb) return 'http://localhost:8000/api';
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return 'http://10.0.2.2:8000/api';
      default:
        return 'http://localhost:8000/api';
    }
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  Future<void> saveSession(String token, AppUser user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
    await prefs.setString('auth_user', jsonEncode(user.toJson()));
  }

  Future<AppUser?> getSavedUser() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('auth_user');
    if (raw == null) return null;
    return AppUser.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<AppUser> login(String login, String password) async {
    if (mockMode) {
      await Future<void>.delayed(const Duration(milliseconds: 450));
      final normalized = login.trim().toLowerCase();
      AppUser? user;
      for (final candidate in _mockUsers) {
        if (candidate.email.toLowerCase() == normalized ||
            candidate.identifier.toLowerCase() == normalized) {
          user = candidate;
          break;
        }
      }
      if (user == null || password != 'pascalisroot') {
        throw const ApiException(
          401,
          'Email/NIM/NIDN atau kata sandi tidak valid.',
        );
      }
      await saveSession('mock-token-${user.id}', user);
      return user;
    }
    final response = await _post('/login', {
      'login': login,
      'password': password,
    });
    final data = response['data'] is Map
        ? response['data'] as Map<String, dynamic>
        : response;
    final userData = data['user'] as Map<String, dynamic>;
    await saveSession(data['token'].toString(), AppUser.fromJson(userData));
    return AppUser.fromJson(userData);
  }

  Future<AppUser> getMe() async {
    if (mockMode) {
      final saved = await getSavedUser();
      if (saved == null) throw const ApiException(401, 'Sesi tidak valid.');
      final current = _mockUsers.where((user) => user.id == saved.id).firstOrNull;
      if (current == null) throw const ApiException(401, 'Sesi tidak valid.');
      final token = await getToken();
      if (token != null) await saveSession(token, current);
      return current;
    }
    final response = await _get('/me');
    final data = response['data'] is Map
        ? response['data'] as Map<String, dynamic>
        : response;
    final user = AppUser.fromJson(
      data['user'] is Map
          ? Map<String, dynamic>.from(data['user'] as Map)
          : data,
    );
    final token = await getToken();
    if (token != null) await saveSession(token, user);
    return user;
  }

  String profilePhotoUrl(String path) {
    final normalizedPath = path
        .replaceAll('\\', '/')
        .replaceFirst(RegExp(r'^/+'), '');
    return Uri.parse(baseUrl)
        .replace(
          path: '/storage/$normalizedPath',
          query: null,
          fragment: null,
        )
        .toString();
  }

  void _ensureMockProgramRepresentativeIsUnique({
    required bool isRepresentative,
    required String role,
    required String studyProgram,
    int? exceptUserId,
  }) {
    if (!isRepresentative) return;
    if (role != 'user' || studyProgram.trim().isEmpty) {
      throw const ApiException(
        422,
        'Perwakilan harus memiliki role Mahasiswa dan program studi.',
      );
    }
    final duplicate = _mockUsers.any(
      (user) =>
          user.id != exceptUserId &&
          user.isProgramRepresentative &&
          user.studyProgram == studyProgram,
    );
    if (duplicate) {
      throw const ApiException(
        422,
        'Program studi ini sudah memiliki perwakilan.',
      );
    }
  }

  Future<AppUser> uploadProfilePhoto(
    List<int> bytes,
    String filename,
  ) async {
    if (bytes.length > maxProfilePhotoBytes) {
      throw const ApiException(413, 'Ukuran foto maksimal 1 MB.');
    }

    if (mockMode) {
      final current = await getSavedUser();
      if (current == null) {
        throw const ApiException(401, 'Sesi tidak valid.');
      }
      final index = _mockUsers.indexWhere((user) => user.id == current.id);
      if (index < 0) {
        throw const ApiException(401, 'Sesi tidak valid.');
      }
      final user = _mockUsers[index];
      final updated = AppUser(
        id: user.id,
        name: user.name,
        identifier: user.identifier,
        email: user.email,
        role: user.role,
        className: user.className,
        studyProgram: user.studyProgram,
        faculty: user.faculty,
        profilePhotoBase64: base64Encode(bytes),
      );
      _mockUsers[index] = updated;
      final token = await getToken();
      if (token != null) await saveSession(token, updated);
      return updated;
    }

    final request = http.MultipartRequest(
      'POST',
      Uri.parse('$baseUrl/me/profile-photo'),
    )..files.add(
        http.MultipartFile.fromBytes(
          'photo',
          bytes,
          filename: filename,
        ),
      );
    final response = await _send(request);
    final updated = AppUser.fromJson(
      Map<String, dynamic>.from(response['data'] as Map),
    );
    final token = await getToken();
    if (token != null) await saveSession(token, updated);
    return updated;
  }

  Future<List<CourseScheduleModel>> getCourseSchedules() async {
    if (mockMode) {
      final user = await getSavedUser();
      if (user?.isAdmin == true) {
        return List.unmodifiable(_mockCourseSchedules);
      }
      if (user == null || user.studyProgram.isEmpty) return const [];
      return _mockCourseSchedules
          .where(
            (schedule) =>
                schedule.studyProgram == user.studyProgram &&
                schedule.className == user.className,
          )
          .toList(growable: false);
    }

    final response = await _get('/course-schedules');
    final schedules = response['data'] as List;
    return schedules
        .map(
          (item) => CourseScheduleModel.fromJson(
            Map<String, dynamic>.from(item as Map),
          ),
        )
        .toList();
  }

  Future<CourseScheduleModel> createCourseSchedule(
    Map<String, dynamic> payload,
  ) async {
    if (mockMode) {
      final user = await getSavedUser();
      if (user == null ||
          (!user.isAdmin && !user.isProgramRepresentative)) {
        throw const ApiException(
          403,
          'Hanya perwakilan program studi yang dapat mengelola jadwal kuliah.',
        );
      }
      final program = user.isAdmin
          ? payload['study_program'].toString()
          : user.studyProgram;
      final day = int.parse(payload['day_of_week'].toString());
      final start = payload['start_time'].toString();
      final end = payload['end_time'].toString();
      if (end.compareTo(start) <= 0) {
        throw const ApiException(
          422,
          'Jam selesai harus lebih besar dari jam mulai.',
        );
      }
      final semesterStart = payload['semester_starts_on'].toString();
      final semesterEnd = payload['semester_ends_on'].toString();
      if (semesterEnd.compareTo(semesterStart) < 0) {
        throw const ApiException(
          422,
          'Tanggal selesai semester harus setelah tanggal mulai.',
        );
      }
      final room = _mockRooms.firstWhere(
        (item) => item.id == int.parse(payload['room_id'].toString()),
        orElse: () =>
            throw const ApiException(404, 'Ruangan tidak ditemukan.'),
      );
      final conflict = _mockCourseSchedules.any(
        (schedule) =>
            schedule.room.id == room.id &&
            schedule.dayOfWeek == day &&
            schedule.semesterStartsOn.compareTo(semesterEnd) <= 0 &&
            schedule.semesterEndsOn.compareTo(semesterStart) >= 0 &&
            schedule.startTime.compareTo(end) < 0 &&
            schedule.endTime.compareTo(start) > 0,
      );
      if (conflict) {
        throw const ApiException(
          409,
          'Ruangan sudah memiliki jadwal mata kuliah yang bertabrakan.',
        );
      }

      final schedule = CourseScheduleModel(
        id: _mockCourseSchedules.isEmpty
            ? 1
            : _mockCourseSchedules
                    .map((item) => item.id)
                    .reduce((a, b) => a > b ? a : b) +
                1,
        studyProgram: program,
        className: payload['class_name'].toString(),
        courseName: payload['course_name'].toString(),
        courseUrl: payload['course_url']?.toString(),
        lecturerName: payload['lecturer_name'].toString(),
        room: room,
        dayOfWeek: day,
        startTime: start,
        endTime: end,
        semesterStartsOn: semesterStart,
        semesterEndsOn: semesterEnd,
      );
      _mockCourseSchedules.add(schedule);
      return schedule;
    }

    final response = await _post('/course-schedules', payload);
    return CourseScheduleModel.fromJson(
      Map<String, dynamic>.from(response['data'] as Map),
    );
  }

  Future<void> deleteCourseSchedule(int id) async {
    if (mockMode) {
      final user = await getSavedUser();
      final index = _mockCourseSchedules.indexWhere(
        (schedule) => schedule.id == id,
      );
      if (user == null || index < 0) {
        throw const ApiException(404, 'Jadwal mata kuliah tidak ditemukan.');
      }
      final schedule = _mockCourseSchedules[index];
      if (!user.isAdmin &&
          (!user.isProgramRepresentative ||
              schedule.studyProgram != user.studyProgram)) {
        throw const ApiException(
          403,
          'Anda tidak dapat menghapus jadwal program studi ini.',
        );
      }
      _mockCourseSchedules.removeAt(index);
      return;
    }

    await _delete('/course-schedules/$id');
  }

  Future<void> logout() async {
    if (!mockMode) {
      try {
        await _post('/logout', {});
      } catch (_) {}
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('auth_user');
  }

  Future<List<RoomModel>> getRooms({String? status, String? search}) async {
    if (mockMode) {
      await Future<void>.delayed(const Duration(milliseconds: 180));
      final user = await getSavedUser();
      final rooms = user?.isAdmin == true
          ? _mockRooms.map(_mockRoomAtCurrentTime)
          : _mockRooms;
      return rooms.where((room) {
            final visibleToUser =
                user?.isAdmin != false ||
                room.isAvailable ||
                (room.status == 'digunakan' &&
                    room.currentUser?.id == user?.id);
            final matchesStatus =
                status == null || status == 'all' || room.status == status;
            final query = (search ?? '').toLowerCase();
            final matchesSearch =
                query.isEmpty ||
                room.roomName.toLowerCase().contains(query) ||
                room.roomCode.toLowerCase().contains(query) ||
                room.building.toLowerCase().contains(query);
            return visibleToUser && matchesStatus && matchesSearch;
          })
          .toList(growable: false);
    }

    final query = <String, String>{};
    if (status != null && status != 'all') query['status'] = status;
    if (search != null && search.isNotEmpty) query['search'] = search;
    final response = await _get('/rooms', query);
    final raw = response['data'] is List
        ? response['data'] as List
        : response['rooms'] as List;
    return raw
        .map(
          (item) => RoomModel.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
  }

    Future<List<RoomModel>> getAvailableRooms({
      required String date,
      required String startTime,
      required String endTime,
    }) async {
      if (mockMode) {
        _expireMockSchedules();
        final start = DateTime.parse('${date}T$startTime');
        final end = DateTime.parse('${date}T$endTime');
        return _mockRooms.where((room) {
          if (!room.isAvailable) return false;
          final requestedDate = date;
          final courseConflict = _mockCourseSchedules.any(
            (schedule) =>
                schedule.room.id == room.id &&
                schedule.dayOfWeek == start.weekday &&
                schedule.semesterStartsOn.compareTo(requestedDate) <= 0 &&
                schedule.semesterEndsOn.compareTo(requestedDate) >= 0 &&
                schedule.startTime.compareTo(endTime) < 0 &&
                schedule.endTime.compareTo(startTime) > 0,
          );
          if (courseConflict) return false;
          return !_mockSchedules.any(
            (schedule) =>
                schedule.room.id == room.id &&
                (schedule.isPending || schedule.isVerified) &&
                schedule.startsAt.isBefore(end) &&
                schedule.endsAt.isAfter(start),
          );
        }).toList(growable: false);
      }
      final response = await _get('/rooms/available', {
        'date': date,
        'start_time': startTime,
        'end_time': endTime,
      });
      final rooms = response['data'] as List;
      return rooms
          .map((item) => RoomModel.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList();
    }

    Future<List<RoomSchedule>> getSchedules({String? date}) async {
      if (mockMode) {
        _expireMockSchedules();
        final user = await getSavedUser();
        return _mockSchedules
            .where(
              (schedule) =>
                  user?.isAdmin == true || schedule.userId == user?.id,
            )
            .where(
              (schedule) =>
                  date == null ||
                  _formatDate(schedule.startsAt) == date,
            )
            .toList(growable: false);
      }
      final query = <String, String>{};
      if (date != null) query['date'] = date;
      final response = await _get('/schedules', query);
      final schedules = response['data'] as List;
      return schedules
          .map(
            (item) => RoomSchedule.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList();
    }

    Future<RoomSchedule> createSchedule({
      required int roomId,
      required String date,
      required String startTime,
      required String endTime,
      required String activityNote,
    }) async {
      if (mockMode) {
        _expireMockSchedules();
        final user = await getSavedUser();
        if (user == null || user.isAdmin) {
          throw const ApiException(403, 'Jadwal hanya dapat dibuat oleh mahasiswa.');
        }
        final room = _mockRooms.firstWhere(
          (item) => item.id == roomId,
          orElse: () => throw const ApiException(404, 'Ruangan tidak ditemukan.'),
        );
        final startsAt = DateTime.parse('${date}T$startTime');
        final endsAt = DateTime.parse('${date}T$endTime');
        if (!endsAt.isAfter(startsAt)) {
          throw const ApiException(422, 'Jam selesai harus lebih besar dari jam mulai.');
        }
        if (!startsAt.isAfter(DateTime.now())) {
          throw const ApiException(422, 'Jadwal harus dimulai pada waktu yang akan datang.');
        }
        final courseConflict = _mockCourseSchedules.any(
          (schedule) =>
              schedule.room.id == roomId &&
              schedule.dayOfWeek == startsAt.weekday &&
              schedule.semesterStartsOn.compareTo(date) <= 0 &&
              schedule.semesterEndsOn.compareTo(date) >= 0 &&
              schedule.startTime.compareTo(endTime) < 0 &&
              schedule.endTime.compareTo(startTime) > 0,
        );
        if (courseConflict) {
          throw const ApiException(
            409,
            'Ruangan memiliki jadwal mata kuliah pada waktu tersebut.',
          );
        }
        if (!room.isAvailable ||
            _mockSchedules.any(
              (schedule) =>
                  (schedule.isPending || schedule.isVerified) &&
                  schedule.startsAt.isBefore(endsAt) &&
                  schedule.endsAt.isAfter(startsAt) &&
                  (schedule.room.id == roomId || schedule.userId == user.id),
            )) {
          throw const ApiException(409, 'Ruangan atau waktu ini sudah dijadwalkan.');
        }
        final schedule = RoomSchedule(
          id: _mockSchedules.isEmpty
              ? 1
              : _mockSchedules.map((item) => item.id).reduce((a, b) => a > b ? a : b) + 1,
          userId: user.id,
          room: room,
          activityNote: activityNote,
          startsAt: startsAt,
          endsAt: endsAt,
          status: 'pending_verification',
          studentName: user.name,
        );
        _mockSchedules.add(schedule);
        return schedule;
      }
      final response = await _post('/rooms/$roomId/schedules', {
        'date': date,
        'start_time': startTime,
        'end_time': endTime,
        'activity_note': activityNote,
      });
      return RoomSchedule.fromJson(
        Map<String, dynamic>.from(response['data'] as Map),
      );
    }

    Future<RoomSchedule> verifySchedule(int scheduleId) async {
      if (mockMode) {
        _expireMockSchedules();
        final index = _mockSchedules.indexWhere((item) => item.id == scheduleId);
        if (index < 0) throw const ApiException(404, 'Jadwal tidak ditemukan.');
        final user = await getSavedUser();
        final schedule = _mockSchedules[index];
        if (user?.isAdmin != true && schedule.userId != user?.id) {
          throw const ApiException(403, 'Verifikasi hanya untuk pemesan atau Admin.');
        }
        if (!schedule.canVerify) {
          throw const ApiException(409, 'Verifikasi hanya tersedia selama 15 menit sejak jadwal dimulai.');
        }
        final verified = RoomSchedule(
          id: schedule.id,
          userId: schedule.userId,
          room: schedule.room,
          activityNote: schedule.activityNote,
          startsAt: schedule.startsAt,
          endsAt: schedule.endsAt,
          status: 'verified',
          verifiedAt: DateTime.now(),
          studentName: schedule.studentName,
        );
        _mockSchedules[index] = verified;
        return verified;
      }
      final response = await _post('/schedules/$scheduleId/verify', {});
      return RoomSchedule.fromJson(
        Map<String, dynamic>.from(response['data'] as Map),
      );
    }

    Future<void> cancelSchedule(int scheduleId) async {
      if (mockMode) {
        final index = _mockSchedules.indexWhere((item) => item.id == scheduleId);
        if (index < 0) throw const ApiException(404, 'Jadwal tidak ditemukan.');
        final schedule = _mockSchedules[index];
        final updated = RoomSchedule(
          id: schedule.id,
          userId: schedule.userId,
          room: schedule.room,
          activityNote: schedule.activityNote,
          startsAt: schedule.startsAt,
          endsAt: schedule.endsAt,
          status: 'cancelled',
          studentName: schedule.studentName,
        );
        _mockSchedules[index] = updated;
        return;
      }
      await _patch('/schedules/$scheduleId/cancel', {});
    }

    void _expireMockSchedules() {
      final now = DateTime.now();
      for (var i = 0; i < _mockSchedules.length; i++) {
        final schedule = _mockSchedules[i];
        var newStatus = schedule.status;
        if (schedule.isPending &&
            (now.isAfter(schedule.endsAt) ||
                !now.isBefore(
                  schedule.startsAt.add(const Duration(minutes: 15)),
                ))) {
          newStatus = 'expired';
        } else if (schedule.isVerified && !now.isBefore(schedule.endsAt)) {
          newStatus = 'completed';
        }
        if (newStatus != schedule.status) {
          _mockSchedules[i] = RoomSchedule(
            id: schedule.id,
            userId: schedule.userId,
            room: schedule.room,
            activityNote: schedule.activityNote,
            startsAt: schedule.startsAt,
            endsAt: schedule.endsAt,
            status: newStatus,
            verifiedAt: schedule.verifiedAt,
            studentName: schedule.studentName,
          );
        }
      }
    }

    String _formatDate(DateTime date) =>
        '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  Future<RoomModel> useRoom(
    int roomId,
    String activityNote,
    String startedAt,
    String estimatedEndAt,
  ) async {
    if (mockMode) {
      final index = _mockRooms.indexWhere((room) => room.id == roomId);
      if (index < 0) {
        throw const ApiException(404, 'Ruangan tidak ditemukan.');
      }
      if (!_mockRooms[index].isAvailable) {
        throw const ApiException(409, 'Ruangan sudah digunakan.');
      }
      final user = await getSavedUser();
      if (user == null) throw const ApiException(401, 'Sesi tidak valid.');
      if (_mockRooms.any(
        (room) => room.status == 'digunakan' && room.currentUser?.id == user.id,
      )) {
        throw const ApiException(
          409,
          'Anda masih menggunakan ruangan lain. Selesaikan penggunaan terlebih dahulu.',
        );
      }
      _mockRooms[index] = RoomModel(
        id: _mockRooms[index].id,
        roomCode: _mockRooms[index].roomCode,
        roomName: _mockRooms[index].roomName,
        category: _mockRooms[index].category,
        building: _mockRooms[index].building,
        floor: _mockRooms[index].floor,
        capacity: _mockRooms[index].capacity,
        facilities: _mockRooms[index].facilities,
        status: 'digunakan',
        currentUser: user,
        activityNote: activityNote,
        startedAt: startedAt,
        estimatedEndAt: estimatedEndAt,
      );
      return _mockRooms[index];
    }
    final response = await _patch('/rooms/$roomId/use', {
      'activity_note': activityNote,
      'started_at': startedAt,
      'estimated_end_at': estimatedEndAt,
    });
    final data = response['data'] is Map ? response['data'] as Map : response;
    return RoomModel.fromJson(Map<String, dynamic>.from(data));
  }

  Future<RoomModel> releaseRoom(int roomId) async {
    if (mockMode) {
      final index = _mockRooms.indexWhere((room) => room.id == roomId);
      if (index < 0) throw const ApiException(404, 'Ruangan tidak ditemukan.');
      _mockRooms[index] = RoomModel(
        id: _mockRooms[index].id,
        roomCode: _mockRooms[index].roomCode,
        roomName: _mockRooms[index].roomName,
        category: _mockRooms[index].category,
        building: _mockRooms[index].building,
        floor: _mockRooms[index].floor,
        capacity: _mockRooms[index].capacity,
        facilities: _mockRooms[index].facilities,
        status: 'kosong',
      );
      return _mockRooms[index];
    }
    final response = await _patch('/rooms/$roomId/release', {});
    final data = response['data'] is Map ? response['data'] as Map : response;
    return RoomModel.fromJson(Map<String, dynamic>.from(data));
  }

  Future<RoomModel> createRoom(Map<String, dynamic> payload) async {
    if (mockMode) {
      final room = RoomModel(
        id: _mockRooms.isEmpty
            ? 1
            : _mockRooms.map((r) => r.id).reduce((a, b) => a > b ? a : b) + 1,
        roomCode: payload['room_code'].toString(),
        roomName: payload['room_name'].toString(),
        category: payload['category']?.toString() ?? 'classroom',
        building: payload['building'].toString(),
        floor: payload['floor'].toString(),
        capacity: payload['capacity'] as int,
        facilities: (payload['facilities'] as List)
            .map((e) => e.toString())
            .toList(),
        status: 'kosong',
      );
      _mockRooms.add(room);
      return room;
    }
    final response = await _post('/rooms', payload);
    final data = response['data'] is Map ? response['data'] as Map : response;
    return RoomModel.fromJson(Map<String, dynamic>.from(data));
  }

  Future<RoomModel> updateRoom(int id, Map<String, dynamic> payload) async {
    if (mockMode) {
      final index = _mockRooms.indexWhere((room) => room.id == id);
      if (index < 0) throw const ApiException(404, 'Ruangan tidak ditemukan.');
      final old = _mockRooms[index];
      final updated = RoomModel(
        id: old.id,
        roomCode: payload['room_code'].toString(),
        roomName: payload['room_name'].toString(),
        category: payload['category']?.toString() ?? old.category,
        building: payload['building'].toString(),
        floor: payload['floor'].toString(),
        capacity: payload['capacity'] as int,
        facilities: (payload['facilities'] as List)
            .map((e) => e.toString())
            .toList(),
        status: payload['status']?.toString() ?? old.status,
        currentUser: old.currentUser,
        activityNote: old.activityNote,
        startedAt: old.startedAt,
        estimatedEndAt: old.estimatedEndAt,
      );
      _mockRooms[index] = updated;
      return updated;
    }
    final response = await _put('/rooms/$id', payload);
    final data = response['data'] is Map ? response['data'] as Map : response;
    return RoomModel.fromJson(Map<String, dynamic>.from(data));
  }

  Future<void> deleteRoom(int id) async {
    if (mockMode) {
      _mockRooms.removeWhere((room) => room.id == id);
      return;
    }
    await _delete('/rooms/$id');
  }

  Future<List<AppUser>> getUsers() async {
    if (mockMode) return List.unmodifiable(_mockUsers);
    final response = await _get('/users');
    final raw = response['data'] is List
        ? response['data'] as List
        : response['users'] as List;
    return raw
        .map((item) => AppUser.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
  }

  Future<AppUser> createUser(Map<String, dynamic> payload) async {
    if (mockMode) {
      final id = _mockUsers.isEmpty
          ? 1
          : _mockUsers.map((u) => u.id).reduce((a, b) => a > b ? a : b) + 1;
      final studyProgram = payload['study_program']?.toString() ?? '';
      final isRepresentative =
          payload['is_program_representative'] as bool? ?? false;
      _ensureMockProgramRepresentativeIsUnique(
        isRepresentative: isRepresentative,
        role: payload['role'].toString(),
        studyProgram: studyProgram,
      );
      final user = AppUser(
        id: id,
        name: payload['name'].toString(),
        identifier: payload['identifier'].toString(),
        email: payload['email'].toString(),
        role: payload['role'].toString(),
        className: payload['class_name']?.toString() ?? '',
        studyProgram: studyProgram,
        faculty: payload['faculty']?.toString() ?? '',
        isProgramRepresentative:
            payload['is_program_representative'] as bool? ?? false,
      );
      _mockUsers.add(user);
      return user;
    }
    final response = await _post('/users', payload);
    final data = response['data'] is Map ? response['data'] as Map : response;
    return AppUser.fromJson(Map<String, dynamic>.from(data));
  }

  Future<AppUser> updateUser(int id, Map<String, dynamic> payload) async {
    if (mockMode) {
      final index = _mockUsers.indexWhere((user) => user.id == id);
      if (index < 0) throw const ApiException(404, 'Pengguna tidak ditemukan.');
      final studyProgram = payload.containsKey('study_program')
          ? payload['study_program']?.toString() ?? ''
          : _mockUsers[index].studyProgram;
      final isRepresentative =
          payload['is_program_representative'] as bool? ??
          _mockUsers[index].isProgramRepresentative;
      _ensureMockProgramRepresentativeIsUnique(
        isRepresentative: isRepresentative,
        role: payload['role'].toString(),
        studyProgram: studyProgram,
        exceptUserId: id,
      );
      final updated = AppUser(
        id: id,
        name: payload['name'].toString(),
        identifier: payload['identifier'].toString(),
        email: payload['email'].toString(),
        role: payload['role'].toString(),
        className: payload.containsKey('class_name')
            ? payload['class_name']?.toString() ?? ''
            : _mockUsers[index].className,
        studyProgram: studyProgram,
        faculty: payload.containsKey('faculty')
            ? payload['faculty']?.toString() ?? ''
            : _mockUsers[index].faculty,
        profilePhotoPath: payload['profile_photo_path']?.toString() ??
            _mockUsers[index].profilePhotoPath,
        profilePhotoBase64: payload['profile_photo_base64']?.toString() ??
            _mockUsers[index].profilePhotoBase64,
        isProgramRepresentative: isRepresentative,
      );
      _mockUsers[index] = updated;
      return updated;
    }
    final response = await _put('/users/$id', payload);
    final data = response['data'] is Map ? response['data'] as Map : response;
    return AppUser.fromJson(Map<String, dynamic>.from(data));
  }

  Future<void> deleteUser(int id) async {
    if (mockMode) {
      _mockUsers.removeWhere((user) => user.id == id);
      for (var i = 0; i < _mockRooms.length; i++) {
        if (_mockRooms[i].currentUser?.id == id) {
          _mockRooms[i] = RoomModel(
            id: _mockRooms[i].id,
            roomCode: _mockRooms[i].roomCode,
            roomName: _mockRooms[i].roomName,
            category: _mockRooms[i].category,
            building: _mockRooms[i].building,
            floor: _mockRooms[i].floor,
            capacity: _mockRooms[i].capacity,
            facilities: _mockRooms[i].facilities,
            status: 'kosong',
          );
        }
      }
      return;
    }
    await _delete('/users/$id');
  }

  Future<Map<String, dynamic>> _get(
    String path, [
    Map<String, String>? query,
  ]) async => _send(
    http.Request(
      'GET',
      Uri.parse('$baseUrl$path').replace(queryParameters: query),
    ),
  );
  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, dynamic> body,
  ) async => _send(
    http.Request('POST', Uri.parse('$baseUrl$path'))
      ..headers['Content-Type'] = 'application/json'
      ..body = jsonEncode(body),
  );
  Future<Map<String, dynamic>> _put(
    String path,
    Map<String, dynamic> body,
  ) async => _send(
    http.Request('PUT', Uri.parse('$baseUrl$path'))
      ..headers['Content-Type'] = 'application/json'
      ..body = jsonEncode(body),
  );
  Future<Map<String, dynamic>> _patch(
    String path,
    Map<String, dynamic> body,
  ) async => _send(
    http.Request('PATCH', Uri.parse('$baseUrl$path'))
      ..headers['Content-Type'] = 'application/json'
      ..body = jsonEncode(body),
  );
  Future<Map<String, dynamic>> _delete(String path) async =>
      _send(http.Request('DELETE', Uri.parse('$baseUrl$path')));

  Future<Map<String, dynamic>> _send(http.BaseRequest request) async {
    final token = await getToken();
    request.headers['Accept'] = 'application/json';
    if (token != null) request.headers['Authorization'] = 'Bearer $token';
    try {
      final streamed = await request.send();
      final response = await http.Response.fromStream(streamed);
      Map<String, dynamic> body = {};
      if (response.body.isNotEmpty) {
        body = jsonDecode(response.body) as Map<String, dynamic>;
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ApiException(
          response.statusCode,
          body['message']?.toString() ?? 'Permintaan gagal.',
        );
      }
      return body;
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException(
        503,
        'Tidak dapat terhubung ke REST API. Aktifkan Mock API atau jalankan Laravel.',
      );
    }
  }
}
