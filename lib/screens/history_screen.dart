import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:fl_chart/fl_chart.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {

  final DatabaseReference db =
      FirebaseDatabase.instance.ref("sensor_history");

  List<FlSpot> phData = [];
  List<FlSpot> tdsData = [];
  List<FlSpot> tempData = [];
  List<FlSpot> doData = [];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  void loadData() async {

    final snapshot = await db.get();

    if (!snapshot.exists) return;

    Map data = snapshot.value as Map;

    int index = 0;

    data.forEach((key, value) {

      double ph = (value["ph"] ?? 0).toDouble();
      double tds = (value["tds"] ?? 0).toDouble();
      double temp = (value["temperature"] ?? 0).toDouble();
      double doValue = (value["dissolved_oxygen"] ?? 0).toDouble();

      phData.add(FlSpot(index.toDouble(), ph));
      tdsData.add(FlSpot(index.toDouble(), tds));
      tempData.add(FlSpot(index.toDouble(), temp));
      doData.add(FlSpot(index.toDouble(), doValue));

      index++;
    });

    setState(() {});
  }

  Widget buildChart(String title, List<FlSpot> data, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFDCECFB), width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x120066CC),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0A2540),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 210,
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
                  titlesData: const FlTitlesData(show: true),
                  borderData: FlBorderData(
                    show: true,
                    border: Border.all(color: const Color(0xFFDCECFB)),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: data,
                      isCurved: true,
                      color: color,
                      barWidth: 3,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final charts = [
      buildChart("pH History", phData, const Color(0xFF0077E6)),
      buildChart("TDS History", tdsData, Colors.orange),
      buildChart("Temperature History", tempData, Colors.redAccent),
      buildChart("Dissolved Oxygen History", doData, Colors.teal),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Sensor History"),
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
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 780;
            final horizontalPadding = constraints.maxWidth >= 960
                ? 32.0
                : constraints.maxWidth >= 600
                    ? 24.0
                    : 16.0;

            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: 20,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1120),
                  child: isWide
                      ? Column(
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: charts[0]),
                                const SizedBox(width: 16),
                                Expanded(child: charts[1]),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(child: charts[2]),
                                const SizedBox(width: 16),
                                Expanded(child: charts[3]),
                              ],
                            ),
                          ],
                        )
                      : Column(
                          children: [
                            for (int i = 0; i < charts.length; i++) ...[
                              charts[i],
                              if (i < charts.length - 1)
                                const SizedBox(height: 16),
                            ],
                          ],
                        ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}