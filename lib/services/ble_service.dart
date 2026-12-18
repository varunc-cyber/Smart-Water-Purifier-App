import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';

import '../models/sensor_data.dart';

class BleService {
  static const String esp32DeviceName = 'PWP-ESP-32';
  static const String serviceUuid = '12345678-1234-1234-1234-1234567890ab';
  static const String characteristicUuid =
      'abcd1234-5678-1234-5678-abcdef123456';

  static final BleService _instance = BleService._internal();

  factory BleService() => _instance;

  BleService._internal();

  BluetoothDevice? connectedDevice;
  StreamSubscription<List<ScanResult>>? scanSub;
  StreamSubscription<BluetoothConnectionState>? connectionSub;
  StreamSubscription<List<int>>? notificationSub;
  BluetoothCharacteristic? notifyCharacteristic;

  bool _isConnecting = false;
  bool _isReconnecting = false;
  Timer? _reconnectTimer;
  List<ScanResult> _lastScanResults = [];

  List<ScanResult> get lastScanResults => List.unmodifiable(_lastScanResults);

  bool get isConnected => connectedDevice != null && notifyCharacteristic != null;

  Future<void> startScan(
    Function(List<ScanResult>) onResult, {
    Future<void> Function(BluetoothDevice device)? onDeviceFound,
  }) async {
    await FlutterBluePlus.stopScan();
    scanSub?.cancel();

    scanSub = FlutterBluePlus.scanResults.listen((results) {
      final filtered = results.toList();

      _lastScanResults = filtered;
      onResult(filtered);

      if (filtered.isEmpty || _isConnecting || _isReconnecting || isConnected) {
        return;
      }

      final device = filtered.first.device;
      if (onDeviceFound != null) {
        unawaited(onDeviceFound(device));
      }
    });

    await FlutterBluePlus.startScan(
      timeout: const Duration(seconds: 15),
      withServices: [Guid(serviceUuid)],
      androidUsesFineLocation: true,
    );
  }

  Future<void> connect(
    BluetoothDevice device, {
    Future<void> Function(SensorData sensor)? onSensorData,
    void Function(String status)? onStatusChange,
  }) async {
    if (_isConnecting) {
      return;
    }

    _isConnecting = true;
    onStatusChange?.call('Connecting...');

    try {
      await FlutterBluePlus.stopScan();
      await device.connect(timeout: const Duration(seconds: 10));

      connectedDevice = device;
      onStatusChange?.call('Connected');

      connectionSub?.cancel();
      connectionSub = device.connectionState.listen((state) {
        if (state == BluetoothConnectionState.disconnected) {
          onStatusChange?.call('Disconnected');
        }
      });

      await _subscribeToNotifications(
        onSensorData: onSensorData,
      );
    } catch (e) {
      debugPrint('BLE connect error: $e');
      onStatusChange?.call('Disconnected');
      rethrow;
    } finally {
      _isConnecting = false;
    }
  }

  Future<void> _subscribeToNotifications({
    Future<void> Function(SensorData sensor)? onSensorData,
  }) async {
    if (connectedDevice == null) {
      return;
    }

    final services = await connectedDevice!.discoverServices();
    BluetoothService? service;

    for (final item in services) {
      if (item.uuid == Guid(serviceUuid)) {
        service = item;
        break;
      }
    }

    if (service == null) {
      throw StateError('Service not found');
    }

    BluetoothCharacteristic? characteristic;

    for (final item in service.characteristics) {
      if (item.uuid == Guid(characteristicUuid)) {
        characteristic = item;
        break;
      }
    }

    if (characteristic == null) {
      throw StateError('Characteristic not found');
    }

    notifyCharacteristic = characteristic;
    await characteristic.setNotifyValue(true);

    notificationSub?.cancel();
    notificationSub = characteristic.lastValueStream.listen((value) {
      if (value.isEmpty) {
        return;
      }

      try {
        final packet = String.fromCharCodes(value).trim();
        if (packet.isEmpty) {
          return;
        }

        final sensor = SensorData.fromString(packet);
        if (onSensorData != null) {
          unawaited(onSensorData(sensor));
        }
      } catch (e) {
        debugPrint('Ignoring invalid BLE packet: $e');
      }
    });
  }

  Future<void> stopScan() async {
    scanSub?.cancel();
    scanSub = null;
    await FlutterBluePlus.stopScan();
  }

  Future<void> disconnect() async {
    _reconnectTimer?.cancel();
    connectionSub?.cancel();
    connectionSub = null;
    notificationSub?.cancel();
    notificationSub = null;

    if (notifyCharacteristic != null) {
      try {
        await notifyCharacteristic!.setNotifyValue(false);
      } catch (e) {
        debugPrint('BLE notify disable error: $e');
      }
    }

    if (connectedDevice != null) {
      await connectedDevice!.disconnect();
    }

    connectedDevice = null;
    notifyCharacteristic = null;
    _isReconnecting = false;
  }

  Future<void> dispose() async {
    _reconnectTimer?.cancel();
    notificationSub?.cancel();
    connectionSub?.cancel();
    await stopScan();
  }
}