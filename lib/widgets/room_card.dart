import 'package:flutter/material.dart';

import '../models/room_model.dart';
import '../models/user_model.dart';

class RoomCard extends StatelessWidget {
  final RoomModel room;
  final AppUser currentUser;
  final VoidCallback onUse;
  final VoidCallback onRelease;
  final VoidCallback? onReset;
  final bool canUse;
  final String actionLabel;

  const RoomCard({
    super.key,
    required this.room,
    required this.currentUser,
    required this.onUse,
    required this.onRelease,
    this.onReset,
    this.canUse = true,
    this.actionLabel = 'Gunakan Ruangan',
  });

  @override
  Widget build(BuildContext context) {
    final occupied = !room.isAvailable;
    final mine = room.currentUser?.id == currentUser.id;
    final statusColor = occupied
        ? const Color(0xFFE06B57)
        : const Color(0xFF2AAE7D);

    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        room.roomName,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF17355E),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        room.roomCode,
                        style: const TextStyle(
                          color: Color(0xFF7A8799),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    occupied ? 'DIGUNAKAN' : 'KOSONG',
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 14,
              runSpacing: 8,
              children: [
                _Info(
                  Icons.location_on_outlined,
                  '${room.building}, Lantai ${room.floor}',
                ),
                _Info(Icons.category_outlined, _categoryLabel(room.category)),
                if (room.capacity > 0)
                  _Info(Icons.groups_outlined, '${room.capacity} orang'),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: room.facilities
                  .map(
                    (facility) => Chip(
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      label: Text(
                        facility,
                        style: const TextStyle(fontSize: 11),
                      ),
                      side: BorderSide.none,
                      backgroundColor: const Color(0xFFF0F3F8),
                    ),
                  )
                  .toList(),
            ),
            if (occupied) ...[
              const Divider(height: 24),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF7F5),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Info(
                      Icons.person_outline,
                      room.currentUser?.name ?? 'Pengguna',
                    ),
                    const SizedBox(height: 5),
                    _Info(Icons.description_outlined, room.activityNote ?? '-'),
                    const SizedBox(height: 5),
                    _Info(
                      Icons.play_circle_outline,
                      'Mulai ${_formatTime(room.startedAt)}',
                    ),
                    const SizedBox(height: 5),
                    _Info(
                      Icons.schedule_outlined,
                      'Estimasi selesai ${room.estimatedEndAt ?? '-'}',
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 44,
              child: currentUser.isAdmin
                  ? FilledButton.icon(
                      onPressed: occupied ? (onReset ?? onRelease) : null,
                      icon: const Icon(Icons.restart_alt),
                      label: Text(occupied ? 'Reset Status' : 'Status Kosong'),
                    )
                  : occupied
                  ? FilledButton.icon(
                      onPressed: mine ? onRelease : null,
                      icon: Icon(
                        mine ? Icons.check_circle_outline : Icons.lock_outline,
                      ),
                      label: Text(
                        mine ? 'Selesai Menggunakan' : 'Sedang Digunakan',
                      ),
                    )
                  : FilledButton.icon(
                      onPressed: canUse ? onUse : null,
                      icon: const Icon(Icons.meeting_room_outlined),
                      label: Text(
                        canUse ? actionLabel : 'Selesaikan Ruangan Aktif',
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

String _categoryLabel(String category) => switch (category) {
  'laboratory' => 'Laboratorium',
  'hall' => 'Aula',
  _ => 'Ruang Kelas',
};

String _formatTime(String? value) {
  if (value == null || value.isEmpty) return '-';
  final parsed = DateTime.tryParse(value);
  if (parsed == null) return value;
  return '${parsed.hour.toString().padLeft(2, '0')}:${parsed.minute.toString().padLeft(2, '0')}';
}

class _Info extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Info(this.icon, this.text);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 17, color: const Color(0xFF68758A)),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            text,
            style: const TextStyle(color: Color(0xFF68758A), fontSize: 13),
          ),
        ),
      ],
    );
  }
}
