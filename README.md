# Smart Water Purifier

A cross-platform Flutter application for **IoT Water Quality Monitoring** that connects to an ESP32-based water purifier over Bluetooth Low Energy (BLE), displays real-time water quality metrics, and syncs/analyzes historical sensor data with Firebase Realtime Database.

## Features

- **Live Dashboard**: Displays overall water quality status, quality score, and real-time sensor readings (pH Level, TDS IN, TDS OUT, Temperature, Dissolved Oxygen, Quality Score, and Quality classification).
- **ESP32 BLE Connectivity**: Scans, connects, and listens to live sensor notifications from the `PWP-ESP-32` device using `flutter_blue_plus`.
- **Firebase Realtime Database Sync**: Uploads live readings and retrieves historical records from `sensor_history`.
- **Sensor History Charts**: Interactive `fl_chart` line graphs for pH, TDS, Temperature, and Dissolved Oxygen history.
- **Water Analytics**: Computes and displays average pH, TDS, Temperature, and Dissolved Oxygen values from recorded history.
- **Responsive UI**: Modern blue-and-white interface that adapts across mobile phones, tablets, laptops, and desktops.

## Tech Stack

- **Framework**: Flutter (Dart SDK `^3.9.2`)
- **State Management**: `provider`
- **Bluetooth Low Energy**: `flutter_blue_plus`, `permission_handler`
- **Backend**: `firebase_core`, `firebase_database`
- **Charts & Typography**: `fl_chart`, `google_fonts`

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) installed and on your `PATH`
- A configured Firebase project (`lib/firebase_options.dart` and `android/app/google-services.json`)
- An Android device with Bluetooth enabled (for ESP32 BLE features)

### Run Locally

```bash
flutter pub get
flutter run
```

To target a specific platform:

```bash
flutter run -d windows
flutter run -d chrome
flutter run -d <android-device-id>
```

### Static Analysis

```bash
flutter analyze
```
