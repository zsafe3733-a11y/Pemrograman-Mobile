import 'room_model.dart';

class RoomSchedule {
  final int id;
  final int userId;
  final RoomModel room;
  final String activityNote;
  final DateTime startsAt;
  final DateTime endsAt;
  final String status;
  final DateTime? verifiedAt;
  final String? studentName;

  const RoomSchedule({
    required this.id,
    required this.userId,
    required this.room,
    required this.activityNote,
    required this.startsAt,
    required this.endsAt,
    required this.status,
    this.verifiedAt,
    this.studentName,
  });

  bool get isPending => status == 'pending_verification';
  bool get isVerified => status == 'verified';
  bool get canVerify {
    final now = DateTime.now();
    return isPending &&
        !now.isBefore(startsAt) &&
        !now.isAfter(startsAt.add(const Duration(minutes: 15)));
  }

  factory RoomSchedule.fromJson(Map<String, dynamic> json) => RoomSchedule(
    id: json['id'] is int ? json['id'] as int : int.tryParse('${json['id']}') ?? 0,
    userId: json['user_id'] is int ? json['user_id'] as int : int.tryParse('${json['user_id']}') ?? 0,
    room: RoomModel.fromJson(Map<String, dynamic>.from(json['room'] as Map)),
    activityNote: json['activity_note']?.toString() ?? '',
    startsAt: DateTime.parse(json['starts_at'].toString()).toLocal(),
    endsAt: DateTime.parse(json['ends_at'].toString()).toLocal(),
    status: json['status']?.toString() ?? 'pending_verification',
    verifiedAt: json['verified_at'] == null ? null : DateTime.parse(json['verified_at'].toString()).toLocal(),
    studentName: (json['user'] as Map?)?['name']?.toString(),
  );
}
