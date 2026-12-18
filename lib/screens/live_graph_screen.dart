import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:fl_chart/fl_chart.dart';

class LiveGraphScreen extends StatefulWidget {
  const LiveGraphScreen({super.key});

  @override
  State<LiveGraphScreen> createState() => _LiveGraphScreenState();
}

class _LiveGraphScreenState extends State<LiveGraphScreen> {

  final DatabaseReference db =
      FirebaseDatabase.instance.ref("sensor_history");

  List<FlSpot> phData = [];
  int index = 0;

  @override
  void initState() {
    super.initState();
    listenToFirebase();
  }

  void listenToFirebase() {

    db.onChildAdded.listen((event) {

      final data = event.snapshot.value as Map;

      double ph = (data["ph"] ?? 0).toDouble();

      phData.add(
        FlSpot(index.toDouble(), ph),
      );

      index++;

      setState(() {});
    });

  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Live Sensor Graph"),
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
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 960),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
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
                child: LineChart(
                  LineChartData(
                    gridData: FlGridData(
                      show: true,
                      getDrawingHorizontalLine: (_) => const FlLine(
                        color: Color(0xFFEAF3FC),
                        strokeWidth: 1,
                      ),
                      getDrawingVerticalLine: (_) => const FlLine(
                        color: Color(0xFFEAF3FC),
                        strokeWidth: 1,
                      ),
                    ),
                    borderData: FlBorderData(
                      show: true,
                      border: Border.all(color: const Color(0xFFDCECFB)),
                    ),
                    lineBarsData: [
                      LineChartBarData(
                        spots: phData,
                        isCurved: true,
                        color: const Color(0xFF0077E6),
                        barWidth: 3,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),

    );

  }
}