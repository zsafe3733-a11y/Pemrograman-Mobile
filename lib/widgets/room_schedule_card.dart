import 'package:flutter/material.dart';

import '../models/room_schedule_model.dart';

class RoomScheduleCard extends StatelessWidget {
  final RoomSchedule schedule;
  final bool showStudent;
  final VoidCallback? onVerify;
  final VoidCallback? onCancel;

  const RoomScheduleCard({
    super.key,
    required this.schedule,
    this.showStudent = false,
    this.onVerify,
    this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    final (label, color, icon) = switch (schedule.status) {
      'pending_verification' => (
        'MENUNGGU VERIFIKASI',
        const Color(0xFFE39A20),
        Icons.pending_actions,
      ),
      'verified' => (
        'TERVERIFIKASI DIGUNAKAN',
        const Color(0xFFE05D50),
        Icons.verified,
      ),
      'expired' => (
        'KOSONG • OTOMATIS',
        const Color(0xFF2AAE7D),
        Icons.event_busy,
      ),
      'completed' => (
        'SELESAI',
        const Color(0xFF64748B),
        Icons.task_alt,
      ),
      _ => (
        'DIBATALKAN',
        const Color(0xFF64748B),
        Icons.cancel_outlined,
      ),
    };
    final start = schedule.startsAt;
    final end = schedule.endsAt;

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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        schedule.room.roomName,
                        style: const TextStyle(
                          color: Color(0xFF17355E),
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${schedule.room.roomCode} • ${schedule.room.building}, Lantai ${schedule.room.floor}',
                        style: const TextStyle(color: Color(0xFF68758A)),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(icon, size: 15, color: color),
                      const SizedBox(width: 5),
                      Text(
                        label,
                        style: TextStyle(
                          color: color,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                _ScheduleInfo(
                  Icons.calendar_today_outlined,
                  '${start.day.toString().padLeft(2, '0')}/${start.month.toString().padLeft(2, '0')}/${start.year}',
                ),
                _ScheduleInfo(
                  Icons.schedule,
                  '${_time(start)} – ${_time(end)}',
                ),
              ],
            ),
            const SizedBox(height: 8),
            _ScheduleInfo(Icons.menu_book_outlined, schedule.activityNote),
            if (showStudent && schedule.studentName != null) ...[
              const SizedBox(height: 8),
              _ScheduleInfo(Icons.person_outline, schedule.studentName!),
            ],
            if (schedule.isPending) ...[
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: schedule.canVerify ? onVerify : null,
                  icon: const Icon(Icons.fact_check_outlined),
                  label: Text(
                    schedule.canVerify
                        ? 'Konfirmasi Perkuliahan Berlangsung'
                        : 'Verifikasi tersedia saat jam mulai',
                  ),
                ),
              ),
              if (onCancel != null)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: onCancel,
                    icon: const Icon(Icons.event_busy),
                    label: const Text('Batalkan jadwal'),
                  ),
                ),
            ],
            if (schedule.isVerified) ...[
              const SizedBox(height: 8),
              const Text(
                'Status akan otomatis menjadi selesai pada jam akhir jadwal.',
                style: TextStyle(color: Color(0xFF68758A), fontSize: 12),
              ),
            ],
            if (schedule.status == 'expired') ...[
              const SizedBox(height: 8),
              const Text(
                'Tidak ada konfirmasi dalam 15 menit; ruangan tersedia kembali.',
                style: TextStyle(color: Color(0xFF68758A), fontSize: 12),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

String _time(DateTime value) =>
    '${value.hour.toString().padLeft(2, '0')}:${value.minute.toString().padLeft(2, '0')}';

class _ScheduleInfo extends StatelessWidget {
  final IconData icon;
  final String text;

  const _ScheduleInfo(this.icon, this.text);

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 16, color: const Color(0xFF68758A)),
      const SizedBox(width: 6),
      Flexible(
        child: Text(
          text,
          style: const TextStyle(color: Color(0xFF526176), fontSize: 13),
        ),
      ),
    ],
  );
}
