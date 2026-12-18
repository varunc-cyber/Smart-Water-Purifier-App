import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {

  final DatabaseReference db =
      FirebaseDatabase.instance.ref("sensor_history");

  double avgPH = 0;
  double avgTDS = 0;
  double avgTemp = 0;
  double avgDO = 0;

  int count = 0;

  @override
  void initState() {
    super.initState();
    loadAnalytics();
  }

  void loadAnalytics() async {

    final snapshot = await db.get();

    if (!snapshot.exists) return;

    Map data = snapshot.value as Map;

    double totalPH = 0;
    double totalTDS = 0;
    double totalTemp = 0;
    double totalDO = 0;

    data.forEach((key, value) {

      totalPH += (value["ph"] ?? 0);
      totalTDS += (value["tds"] ?? 0);
      totalTemp += (value["temperature"] ?? 0);
      totalDO += (value["dissolved_oxygen"] ?? 0);

      count++;

    });

    if (count > 0) {

      avgPH = totalPH / count;
      avgTDS = totalTDS / count;
      avgTemp = totalTemp / count;
      avgDO = totalDO / count;

    }

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final metricCards = [
      _buildAnalyticsCard(
        title: "Average pH",
        value: avgPH.toStringAsFixed(2),
        icon: Icons.science_outlined,
      ),
      _buildAnalyticsCard(
        title: "Average TDS",
        value: avgTDS.toStringAsFixed(2),
        icon: Icons.water_drop_outlined,
      ),
      _buildAnalyticsCard(
        title: "Average Temperature",
        value: "${avgTemp.toStringAsFixed(2)} °C",
        icon: Icons.thermostat_rounded,
      ),
      _buildAnalyticsCard(
        title: "Average Dissolved Oxygen",
        value: "${avgDO.toStringAsFixed(2)} mg/L",
        icon: Icons.bubble_chart_rounded,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text("Water Analytics"),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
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
            final isWide = constraints.maxWidth >= 680;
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
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Average Sensor Values",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0A2540),
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        "Computed from recorded sensor history",
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF4A6580),
                        ),
                      ),
                      const SizedBox(height: 20),
                      if (isWide)
                        Column(
                          children: [
                            Row(
                              children: [
                                Expanded(child: metricCards[0]),
                                const SizedBox(width: 16),
                                Expanded(child: metricCards[1]),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(child: metricCards[2]),
                                const SizedBox(width: 16),
                                Expanded(child: metricCards[3]),
                              ],
                            ),
                          ],
                        )
                      else
                        Column(
                          children: [
                            for (int i = 0; i < metricCards.length; i++) ...[
                              metricCards[i],
                              if (i < metricCards.length - 1)
                                const SizedBox(height: 14),
                            ],
                          ],
                        ),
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

  Widget _buildAnalyticsCard({
    required String title,
    required String value,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFDCECFB), width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x120066CC),
            blurRadius: 16,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFEAF4FF),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              icon,
              color: const Color(0xFF0077E6),
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF4A6580),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0A2540),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}