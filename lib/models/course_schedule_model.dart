import 'room_model.dart';

class CourseScheduleModel {
  final int id;
  final String studyProgram;
  final String className;
  final String courseName;
  final String? courseUrl;
  final String lecturerName;
  final RoomModel room;
  final int dayOfWeek;
  final String startTime;
  final String endTime;
  final String semesterStartsOn;
  final String semesterEndsOn;

  const CourseScheduleModel({
    required this.id,
    required this.studyProgram,
    required this.className,
    required this.courseName,
    required this.courseUrl,
    required this.lecturerName,
    required this.room,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    required this.semesterStartsOn,
    required this.semesterEndsOn,
  });

  String get dayName => switch (dayOfWeek) {
    1 => 'Senin',
    2 => 'Selasa',
    3 => 'Rabu',
    4 => 'Kamis',
    5 => 'Jumat',
    6 => 'Sabtu',
    7 => 'Minggu',
    _ => '-',
  };

  factory CourseScheduleModel.fromJson(Map<String, dynamic> json) =>
      CourseScheduleModel(
        id: json['id'] is int
            ? json['id'] as int
            : int.tryParse('${json['id']}') ?? 0,
        studyProgram: json['study_program']?.toString() ?? '',
        className: json['class_name']?.toString() ?? '',
        courseName: json['course_name']?.toString() ?? '',
        courseUrl: json['course_url']?.toString(),
        lecturerName: json['lecturer_name']?.toString() ?? '',
        room: RoomModel.fromJson(
          Map<String, dynamic>.from(json['room'] as Map),
        ),
        dayOfWeek: json['day_of_week'] is int
            ? json['day_of_week'] as int
            : int.tryParse('${json['day_of_week']}') ?? 0,
        startTime: json['start_time']?.toString() ?? '',
        endTime: json['end_time']?.toString() ?? '',
        semesterStartsOn: json['semester_starts_on']?.toString() ?? '',
        semesterEndsOn: json['semester_ends_on']?.toString() ?? '',
      );
}
