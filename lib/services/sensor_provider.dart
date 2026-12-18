import 'package:flutter/material.dart';

import '../models/sensor_data.dart';

enum BleConnectionStatus {
  disconnected,
  connecting,
  connected,
  reconnecting,
}

class SensorProvider extends ChangeNotifier {
  SensorData? _sensor;
  BleConnectionStatus _connectionStatus = BleConnectionStatus.disconnected;
  DateTime _lastUpdatedAt = DateTime.fromMillisecondsSinceEpoch(0);

  SensorData? get sensor => _sensor;
  BleConnectionStatus get connectionStatus => _connectionStatus;
  DateTime get lastUpdatedAt => _lastUpdatedAt;

  bool get isConnected => _connectionStatus == BleConnectionStatus.connected;
  bool get isConnecting => _connectionStatus == BleConnectionStatus.connecting;
  bool get isReconnecting => _connectionStatus == BleConnectionStatus.reconnecting;

  String get connectionStatusText {
    switch (_connectionStatus) {
      case BleConnectionStatus.disconnected:
        return 'Disconnected';
      case BleConnectionStatus.connecting:
        return 'Connecting...';
      case BleConnectionStatus.connected:
        return 'Connected';
      case BleConnectionStatus.reconnecting:
        return 'Reconnecting...';
    }
  }

  void updateConnectionStatus(BleConnectionStatus status) {
    if (_connectionStatus == status) {
      return;
    }

    _connectionStatus = status;
    notifyListeners();
  }

  void updateSensor(SensorData data) {
    _sensor = data;
    _lastUpdatedAt = DateTime.now();
    debugPrint('PROVIDER UPDATED -> PH:${data.ph}, TDS OUT:${data.tdsOut}');
    notifyListeners();
  }

  String get lastUpdatedText {
    if (_lastUpdatedAt.millisecondsSinceEpoch == 0) {
      return 'Waiting for ESP32 publish';
    }

    final now = DateTime.now();
    final diff = now.difference(_lastUpdatedAt);

    if (diff.inSeconds < 1) {
      return 'Live update just now';
    }

    return 'Last update ${diff.inSeconds}s ago';
  }

  String get waterQualityText {
    if (_sensor == null) {
      return '--';
    }

    return _sensor!.qualityText;
  }

  String get qualityScoreText {
    if (_sensor == null) {
      return '--';
    }

    return '${_sensor!.qualityScore.toStringAsFixed(0)} / 100';
  }

  Color get waterQualityColor {
    switch (waterQualityText.toUpperCase()) {
      case 'EXCELLENT':
        return Colors.green;
      case 'GOOD':
        return Colors.lightGreen;
      case 'FAIR':
        return Colors.orange;
      default:
        return Colors.red;
    }
  }
}