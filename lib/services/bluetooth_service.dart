import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class BluetoothService {

  void startScan() {

    FlutterBluePlus.startScan(
      timeout: const Duration(seconds: 5),
    );

  }

  Stream<List<ScanResult>> scanResults() {

    return FlutterBluePlus.scanResults;

  }

}