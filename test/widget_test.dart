import 'package:flutter_test/flutter_test.dart';
import 'package:kelolah_ruang_kampus_pendidikan/models/room_model.dart';
import 'package:kelolah_ruang_kampus_pendidikan/models/user_model.dart';

void main() {
  test('room availability follows status', () {
    const available = RoomModel(
      id: 1,
      roomCode: 'R-101',
      roomName: 'Ruang A',
      building: 'Gedung A',
      floor: '1',
      capacity: 20,
      facilities: ['AC'],
      status: 'kosong',
    );
    const occupied = RoomModel(
      id: 2,
      roomCode: 'R-102',
      roomName: 'Ruang B',
      building: 'Gedung A',
      floor: '1',
      capacity: 20,
      facilities: ['AC'],
      status: 'digunakan',
    );
    expect(available.isAvailable, isTrue);
    expect(occupied.isAvailable, isFalse);
  });

  test('user role identifies administrator', () {
    const admin = AppUser(
      id: 1,
      name: 'Admin',
      identifier: 'ADMIN001',
      email: 'admin@uhn.ac.id',
      role: 'admin',
    );
    expect(admin.isAdmin, isTrue);
  });

  test('room model keeps start and end time', () {
    const room = RoomModel(
      id: 1,
      roomCode: 'R-101',
      roomName: 'Ruang A',
      building: 'Gedung A',
      floor: '1',
      capacity: 20,
      facilities: ['AC'],
      status: 'digunakan',
      startedAt: '08:00',
      estimatedEndAt: '10:00',
    );
    expect(room.startedAt, '08:00');
    expect(room.estimatedEndAt, '10:00');
  });

  test('room model reads KPA category and floor data', () {
    final room = RoomModel.fromJson({
      'id': 21,
      'room_code': 'LAB KPA 121',
      'room_name': 'Laboratorium KPA 121',
      'category': 'laboratory',
      'building': 'Gedung KPA',
      'floor': '1',
      'capacity': 0,
      'facilities': [],
      'status': 'digunakan',
    });

    expect(room.category, 'laboratory');
    expect(room.floor, '1');
    expect(room.status, 'digunakan');
  });
}
