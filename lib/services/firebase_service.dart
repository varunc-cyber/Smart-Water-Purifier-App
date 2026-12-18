import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/foundation.dart';

import '../models/sensor_data.dart';

class FirebaseService {
  final DatabaseReference db = FirebaseDatabase.instance.ref('sensor_history');

  DateTime? _lastUploadTime;

  Future<void> uploadSensorData(SensorData sensor) async {
    final now = DateTime.now();

    if (_lastUploadTime != null &&
        now.difference(_lastUploadTime!).inSeconds < 10) {
      debugPrint('Skipped Firebase upload (10s interval not reached)');
      return;
    }

    _lastUploadTime = now;

    try {
      await db.push().set({
        'temperature': sensor.temperature,
        'tds_in': sensor.tdsIn,
        'tds_out': sensor.tdsOut,
        'ph': sensor.ph,
        'dissolved_oxygen': sensor.dissolvedOxygen,
        'efficiency': sensor.efficiency,
        'quality_score': sensor.qualityScore,
        'quality_text': sensor.qualityText,
        'timestamp': now.toIso8601String(),
      });

      debugPrint('Firebase history record stored (10s interval)');
    } catch (e) {
      debugPrint('Firebase upload error: $e');
    }
  }
}