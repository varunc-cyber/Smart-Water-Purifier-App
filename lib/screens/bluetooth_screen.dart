import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../services/ble_service.dart';
import '../services/firebase_service.dart';
import '../services/sensor_provider.dart';

class BluetoothScreen extends StatefulWidget {
  const BluetoothScreen({super.key});

  @override
  State<BluetoothScreen> createState() => _BluetoothScreenState();
}

class _BluetoothScreenState extends State<BluetoothScreen> {
  final BleService ble = BleService();
  final FirebaseService firebaseService = FirebaseService();

  List<ScanResult> devices = [];
  bool _isScanning = false;
  bool _permissionDenied = false;
  String _statusText = 'Disconnected';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _startScanFlow();
    });
  }

  Future<bool> _requestBluetoothPermissions() async {
    if (!Platform.isAndroid) {
      return true;
    }

    final scanStatus = await Permission.bluetoothScan.request();
    final connectStatus = await Permission.bluetoothConnect.request();
    final locationStatus = await Permission.locationWhenInUse.request();

    final permissionGranted = scanStatus.isGranted &&
        connectStatus.isGranted &&
        locationStatus.isGranted;

    if (!permissionGranted) {
      if (!mounted) return false;

      setState(() {
        _permissionDenied = true;
        _isScanning = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Bluetooth and location permissions are required to scan for the ESP32.',
          ),
        ),
      );
    }

    return permissionGranted;
  }

  Future<void> _startScanFlow() async {
    final permissionsGranted = await _requestBluetoothPermissions();

    if (!permissionsGranted || !mounted) {
      return;
    }

    await _startScan();
  }

  Future<void> _startScan() async {
    if (!mounted) return;

    setState(() {
      _isScanning = true;
      _permissionDenied = false;
      devices = [];
      _statusText = 'Scanning for PWP-ESP-32...';
    });

    await FlutterBluePlus.turnOn();
    await FlutterBluePlus.adapterState.firstWhere(
      (state) => state == BluetoothAdapterState.on,
    );

    await ble.startScan(
      (results) {
        if (!mounted) return;

        setState(() {
          devices = results
              .map((result) => result)
              .toList();
          _isScanning = false;
          _statusText = devices.isEmpty ? 'ESP32 not found' : 'Device found. Connecting...';
        });
      },
      onDeviceFound: (device) async {
        await connectDevice(device);
      },
    );
  }

  Future<void> connectDevice(BluetoothDevice device) async {
    if (!mounted) return;

    final provider = context.read<SensorProvider>();
    provider.updateConnectionStatus(BleConnectionStatus.connecting);

    try {
      await ble.connect(
        device,
        onSensorData: (sensor) async {
          provider.updateSensor(sensor);
          unawaited(firebaseService.uploadSensorData(sensor));
        },
        onStatusChange: (status) {
          final providerStatus = _mapStatus(status);
          provider.updateConnectionStatus(providerStatus);

          if (!mounted) return;

          setState(() {
            _statusText = status;
          });
        },
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Connected to ${device.platformName}')),
      );
      Navigator.pop(context);
    } catch (e) {
      provider.updateConnectionStatus(BleConnectionStatus.disconnected);
      debugPrint('Connection error: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to connect to ${device.platformName}: $e')),
      );
    }
  }

  BleConnectionStatus _mapStatus(String status) {
    switch (status) {
      case 'Connecting...':
        return BleConnectionStatus.connecting;
      case 'Connected':
        return BleConnectionStatus.connected;
      case 'Reconnecting...':
        return BleConnectionStatus.reconnecting;
      default:
        return BleConnectionStatus.disconnected;
    }
  }

  Future<void> disconnectDevice() async {
    await ble.disconnect();

    if (!mounted) return;

    context.read<SensorProvider>().updateConnectionStatus(BleConnectionStatus.disconnected);

    setState(() {
      _statusText = 'Disconnected';
    });
    await _startScan();
  }

  @override
  void dispose() {
    unawaited(ble.stopScan());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SensorProvider>(
      builder: (context, provider, child) {
        final isConnected = provider.isConnected;

        return Scaffold(
          appBar: AppBar(
            title: Text(isConnected ? 'ESP32 Connected' : 'Connect ESP32'),
            actions: [
              IconButton(
                onPressed: _startScanFlow,
                icon: const Icon(Icons.refresh_rounded),
              ),
            ],
          ),
          body: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0xFFEAF4FE),
                  Color(0xFFF6FAFF),
                  Colors.white,
                ],
              ),
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Column(
                  children: [
                    Container(
                      margin: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: const Color(0xFFDCECFB),
                          width: 1.2,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x120066CC),
                            blurRadius: 16,
                            offset: Offset(0, 6),
                          ),
                        ],
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 8,
                        ),
                        leading: Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: isConnected
                                ? const Color(0xFFE6F7ED)
                                : const Color(0xFFEAF4FF),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            isConnected
                                ? Icons.bluetooth_connected_rounded
                                : Icons.bluetooth_rounded,
                            color: isConnected
                                ? const Color(0xFF0F7B42)
                                : const Color(0xFF0077E6),
                          ),
                        ),
                        title: Text(
                          isConnected
                              ? (ble.connectedDevice?.platformName ??
                                  BleService.esp32DeviceName)
                              : BleService.esp32DeviceName,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF0A2540),
                          ),
                        ),
                        subtitle: Text(
                          'Status: $_statusText',
                          style: const TextStyle(color: Color(0xFF4A6580)),
                        ),
                        trailing: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: isConnected
                                ? const Color(0xFFD92D20)
                                : const Color(0xFF0077E6),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: isConnected ? disconnectDevice : null,
                          child: Text(isConnected ? 'Disconnect' : 'Connect'),
                        ),
                      ),
                    ),
                    if (_isScanning)
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                        child: LinearProgressIndicator(
                          color: Color(0xFF0077E6),
                          backgroundColor: Color(0xFFDCECFB),
                        ),
                      ),
                    const Divider(color: Color(0xFFDCECFB), height: 1),
                    Expanded(
                      child: devices.isEmpty
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 76,
                                      height: 76,
                                      decoration: const BoxDecoration(
                                        color: Color(0xFFEAF4FF),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.bluetooth_searching_rounded,
                                        size: 40,
                                        color: Color(0xFF0077E6),
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    Text(
                                      _permissionDenied
                                          ? 'Permission denied. Please allow Bluetooth and location access.'
                                          : _statusText,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF334E68),
                                      ),
                                    ),
                                    const SizedBox(height: 18),
                                    ElevatedButton.icon(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFF0077E6),
                                        foregroundColor: Colors.white,
                                        elevation: 0,
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 20,
                                          vertical: 14,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(14),
                                        ),
                                      ),
                                      onPressed: _startScanFlow,
                                      icon: const Icon(Icons.refresh_rounded),
                                      label: const Text('Scan Again'),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.all(16),
                              itemCount: devices.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                final device = devices[index].device;
                                final scanResult = devices[index];

                                return Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: const Color(0xFFDCECFB),
                                    ),
                                  ),
                                  child: ListTile(
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 6,
                                    ),
                                    leading: Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFEAF4FF),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: const Icon(
                                        Icons.memory_rounded,
                                        color: Color(0xFF0077E6),
                                      ),
                                    ),
                                    title: Text(
                                      device.platformName.isEmpty
                                          ? 'Unknown Device'
                                          : device.platformName,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF0A2540),
                                      ),
                                    ),
                                    subtitle: Text(
                                      '${device.remoteId}\nRSSI: ${scanResult.rssi}',
                                      style: const TextStyle(
                                        color: Color(0xFF4A6580),
                                      ),
                                    ),
                                    trailing: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFF0077E6),
                                        foregroundColor: Colors.white,
                                        elevation: 0,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                      ),
                                      onPressed: () => connectDevice(device),
                                      child: const Text('Connect'),
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
