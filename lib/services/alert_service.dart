import 'package:flutter/material.dart';
import '../models/sensor_data.dart';

class AlertService {

  static bool alertShown = false;

  static void checkWaterSafety(
      BuildContext context,
      SensorData sensor,
      ) {

    bool unsafe =
        sensor.ph < 6.5 ||
        sensor.ph > 8.5 ||
        sensor.tds > 500 ||
        sensor.dissolvedOxygen < 5;

    if (unsafe && !alertShown) {

      alertShown = true;

      showDialog(
        context: context,
        builder: (_) => AlertDialog(

          title: const Text("⚠ Water Quality Alert"),

          content: Text(
              "Water is unsafe to drink.\n\n"
              "pH: ${sensor.ph}\n"
              "TDS: ${sensor.tds}\n"
              "Temperature: ${sensor.temperature}\n"
              "Dissolved Oxygen: ${sensor.dissolvedOxygen}"
          ),

          actions: [

            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("OK"),
            )

          ],
        ),
      );
    }

    if (!unsafe) {
      alertShown = false;
    }
  }
}