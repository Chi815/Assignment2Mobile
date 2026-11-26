import 'package:flutter/material.dart';

/// Pickup schedule defining operating windows and slot capacity.
class PickupSchedule {
  final String id;
  final int? dayOfWeek; // 0-6 (Sunday=0)
  final DateTime? specificDate;
  final TimeOfDay openTime;
  final TimeOfDay closeTime;
  final int slotMinutes; // 30 or 60
  final int maxOrdersPerSlot;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;

  PickupSchedule({
    required this.id,
    this.dayOfWeek,
    this.specificDate,
    required this.openTime,
    required this.closeTime,
    required this.slotMinutes,
    required this.maxOrdersPerSlot,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  factory PickupSchedule.fromJson(Map<String, dynamic> json) {
    return PickupSchedule(
      id: json['id'] as String,
      dayOfWeek: json['day_of_week'] != null
          ? (json['day_of_week'] as num).toInt()
          : null,
      specificDate: json['specific_date'] != null
          ? DateTime.parse(json['specific_date'] as String)
          : null,
      openTime: _parseTimeOfDay(json['open_time'] as String),
      closeTime: _parseTimeOfDay(json['close_time'] as String),
      slotMinutes: (json['slot_minutes'] as num).toInt(),
      maxOrdersPerSlot: (json['max_orders_per_slot'] as num).toInt(),
      isActive: json['is_active'] as bool,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'day_of_week': dayOfWeek,
      'specific_date': specificDate?.toIso8601String(),
      'open_time': '${openTime.hour.toString().padLeft(2, '0')}:${openTime.minute.toString().padLeft(2, '0')}',
      'close_time': '${closeTime.hour.toString().padLeft(2, '0')}:${closeTime.minute.toString().padLeft(2, '0')}',
      'slot_minutes': slotMinutes,
      'max_orders_per_slot': maxOrdersPerSlot,
      'is_active': isActive,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  static TimeOfDay _parseTimeOfDay(String time) {
    final parts = time.split(':');
    return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
  }

  /// Generates slot labels (e.g., "16:00–16:30") within the operating window.
  List<String> generateSlotLabels() {
    final labels = <String>[];
    int currentHour = openTime.hour;
    int currentMinute = openTime.minute;
    final closeHour = closeTime.hour;
    final closeMinute = closeTime.minute;

    while (true) {
      int slotEndHour = currentHour;
      int slotEndMinute = currentMinute + slotMinutes;

      if (slotEndMinute >= 60) {
        slotEndHour += slotEndMinute ~/ 60;
        slotEndMinute = slotEndMinute % 60;
      }

      // Stop if slot would exceed close time
      final slotEndMinutes = slotEndHour * 60 + slotEndMinute;
      final closeMinutes = closeHour * 60 + closeMinute;
      if (slotEndMinutes > closeMinutes) break;

      final startLabel = '${currentHour.toString().padLeft(2, '0')}:${currentMinute.toString().padLeft(2, '0')}';
      final endLabel = '${slotEndHour.toString().padLeft(2, '0')}:${slotEndMinute.toString().padLeft(2, '0')}';
      labels.add('$startLabel–$endLabel');

      currentHour = slotEndHour;
      currentMinute = slotEndMinute;
    }

    return labels;
  }
}
