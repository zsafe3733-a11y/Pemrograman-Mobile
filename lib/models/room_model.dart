import 'user_model.dart';

class RoomModel {
  final int id;
  final String roomCode;
  final String roomName;
  final String category;
  final String building;
  final String floor;
  final int capacity;
  final List<String> facilities;
  final String status;
  final AppUser? currentUser;
  final String? activityNote;
  final String? startedAt;
  final String? estimatedEndAt;

  const RoomModel({
    required this.id,
    required this.roomCode,
    required this.roomName,
    this.category = 'classroom',
    required this.building,
    required this.floor,
    required this.capacity,
    required this.facilities,
    required this.status,
    this.currentUser,
    this.activityNote,
    this.startedAt,
    this.estimatedEndAt,
  });

  bool get isAvailable => status == 'kosong';

  factory RoomModel.fromJson(Map<String, dynamic> json) => RoomModel(
    id: json['id'] is int
        ? json['id'] as int
        : int.tryParse('${json['id']}') ?? 0,
    roomCode: json['room_code']?.toString() ?? '',
    roomName: json['room_name']?.toString() ?? '',
    category: json['category']?.toString() ?? 'classroom',
    building: json['building']?.toString() ?? '',
    floor: json['floor']?.toString() ?? '',
    capacity: json['capacity'] is int
        ? json['capacity'] as int
        : int.tryParse('${json['capacity']}') ?? 0,
    facilities: (json['facilities'] is List)
        ? (json['facilities'] as List).map((item) => item.toString()).toList()
        : const [],
    status: json['status']?.toString() ?? 'kosong',
    currentUser: json['current_user'] is Map
        ? AppUser.fromJson(
            Map<String, dynamic>.from(json['current_user'] as Map),
          )
        : null,
    activityNote: json['activity_note']?.toString(),
    startedAt: json['started_at']?.toString(),
    estimatedEndAt: json['estimated_end_at']?.toString(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'room_code': roomCode,
    'room_name': roomName,
    'category': category,
    'building': building,
    'floor': floor,
    'capacity': capacity,
    'facilities': facilities,
    'status': status,
    'activity_note': activityNote,
    'started_at': startedAt,
    'estimated_end_at': estimatedEndAt,
  };
}
