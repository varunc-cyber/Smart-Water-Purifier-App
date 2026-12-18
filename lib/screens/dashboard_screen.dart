import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/ble_service.dart';
import '../services/sensor_provider.dart';
import '../widgets/sensor_card.dart';
import 'analytics_screen.dart';
import 'bluetooth_screen.dart';
import 'history_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFE3F2FD),
              Color(0xFFF3F8FE),
              Color(0xFFFFFFFF),
            ],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: 0,
              right: 0,
              left: 0,
              height: 180,
              child: CustomPaint(
                painter: _TopHeaderWavePainter(),
              ),
            ),
            SafeArea(
              child: Consumer<SensorProvider>(
                builder: (context, provider, child) {
                  final sensor = provider.sensor;
                  final isConnected = provider.isConnected;

                  final sensorCards = [
                    SensorCard(
                      title: 'pH Level',
                      value: sensor?.ph.toStringAsFixed(2) ?? '--',
                      icon: Icons.science_outlined,
                    ),
                    SensorCard(
                      title: 'TDS IN',
                      value: '${sensor?.tdsIn.toStringAsFixed(0) ?? '--'} ppm',
                      icon: Icons.arrow_circle_down_rounded,
                    ),
                    SensorCard(
                      title: 'TDS OUT',
                      value: '${sensor?.tdsOut.toStringAsFixed(0) ?? '--'} ppm',
                      icon: Icons.arrow_circle_up_rounded,
                    ),
                    SensorCard(
                      title: 'Temperature',
                      value: '${sensor?.temperature.toStringAsFixed(1) ?? '--'} °C',
                      icon: Icons.thermostat_rounded,
                    ),
                    SensorCard(
                      title: 'Dissolved Oxygen',
                      value: '${sensor?.dissolvedOxygen.toStringAsFixed(2) ?? '--'} mg/L',
                      icon: Icons.bubble_chart_rounded,
                    ),
                    SensorCard(
                      title: 'Quality Score',
                      value: '${sensor?.qualityScore.toStringAsFixed(0) ?? '--'} / 100',
                      icon: Icons.verified_rounded,
                    ),
                    SensorCard(
                      title: 'Quality',
                      value: sensor?.qualityText ?? '--',
                      icon: Icons.health_and_safety_rounded,
                    ),
                  ];

                  return LayoutBuilder(
                    builder: (context, constraints) {
                      final width = constraints.maxWidth;
                      final isDesktop = width >= 960;
                      final isTablet = width >= 600 && width < 960;
                      final horizontalPadding = isDesktop
                          ? 32.0
                          : isTablet
                              ? 24.0
                              : 16.0;

                      final crossAxisCount = isDesktop
                          ? 3
                          : (isTablet || width >= 480)
                              ? 2
                              : 1;

                      return SingleChildScrollView(
                        padding: EdgeInsets.symmetric(
                          horizontal: horizontalPadding,
                          vertical: 16,
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 1120),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildHeader(isCompact: width < 420),
                                const SizedBox(height: 20),
                                _buildWaterQualityCard(
                                  provider: provider,
                                  isConnected: isConnected,
                                  isCompact: width < 600,
                                ),
                                const SizedBox(height: 24),
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFE1F0FF),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Icon(
                                        Icons.layers_rounded,
                                        color: Color(0xFF005BBB),
                                        size: 18,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    const Text(
                                      'Sensor Readings',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF0A2540),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                _buildResponsiveGrid(
                                  items: sensorCards,
                                  crossAxisCount: crossAxisCount,
                                  spacing: 14,
                                ),
                                const SizedBox(height: 20),
                                _buildActionCard(
                                  context: context,
                                  provider: provider,
                                  isConnected: isConnected,
                                  isWide: width >= 680,
                                ),
                                const SizedBox(height: 16),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader({required bool isCompact}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Row(
            children: [
              Container(
                width: isCompact ? 42 : 48,
                height: isCompact ? 42 : 48,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF29B6F6),
                      Color(0xFF0077E6),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x330077E6),
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.water_drop_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Smart Water Purifier',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: isCompact ? 20 : 24,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF0A2540),
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'IoT Water Quality Monitoring',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: isCompact ? 12 : 13.5,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF4A6580),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.9),
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFDCECFB)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x140066CC),
                blurRadius: 10,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: const Icon(
            Icons.water_drop_outlined,
            color: Color(0xFF0077E6),
            size: 20,
          ),
        ),
      ],
    );
  }

  Widget _buildWaterQualityCard({
    required SensorProvider provider,
    required bool isConnected,
    required bool isCompact,
  }) {
    final isExcellent = provider.waterQualityText == 'EXCELLENT';

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFCFE6FA), width: 1.4),
        boxShadow: const [
          BoxShadow(
            color: Color(0x160066CC),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _HeroWavePainter(),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(isCompact ? 18 : 24),
              child: isCompact
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            _buildConnectionPill(
                              isConnected: isConnected,
                              statusText: isConnected
                                  ? 'Connected'
                                  : provider.connectionStatusText,
                            ),
                            Icon(
                              isExcellent
                                  ? Icons.verified_rounded
                                  : Icons.warning_amber_rounded,
                              size: 32,
                              color: provider.waterQualityColor,
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        _buildQualityInfo(provider),
                      ],
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: _buildQualityInfo(provider),
                        ),
                        const SizedBox(width: 16),
                        Container(
                          height: 48,
                          width: 1,
                          color: const Color(0xFFDCECFB),
                        ),
                        const SizedBox(width: 24),
                        _buildConnectionPill(
                          isConnected: isConnected,
                          statusText: isConnected
                              ? 'Connected'
                              : provider.connectionStatusText,
                        ),
                        const SizedBox(width: 24),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: provider.waterQualityColor.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            isExcellent
                                ? Icons.verified_rounded
                                : Icons.warning_amber_rounded,
                            size: 34,
                            color: provider.waterQualityColor,
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQualityInfo(SensorProvider provider) {
    return Row(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF29B6F6),
                Color(0xFF0077E6),
              ],
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(
                color: Color(0x2E0077E6),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: const Icon(
            Icons.shield_rounded,
            color: Colors.white,
            size: 28,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Water Quality',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF4A6580),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                provider.waterQualityText,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: provider.waterQualityColor,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                provider.qualityScoreText,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF5A738E),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildConnectionPill({
    required bool isConnected,
    required String statusText,
  }) {
    final pillColor = isConnected
        ? const Color(0xFFE6F7ED)
        : const Color(0xFFEAF3FC);
    final textColor = isConnected
        ? const Color(0xFF0F7B42)
        : const Color(0xFF2E4A66);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: pillColor,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: isConnected
              ? const Color(0xFFB7E4C7)
              : const Color(0xFFD0E4F7),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isConnected
                ? Icons.bluetooth_connected_rounded
                : Icons.bluetooth_disabled_rounded,
            size: 16,
            color: textColor,
          ),
          const SizedBox(width: 6),
          Text(
            statusText == 'Disconnected' ? 'Not Connected' : statusText,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResponsiveGrid({
    required List<Widget> items,
    required int crossAxisCount,
    required double spacing,
  }) {
    if (crossAxisCount == 1) {
      return Column(
        children: [
          for (int i = 0; i < items.length; i++) ...[
            items[i],
            if (i < items.length - 1) SizedBox(height: spacing),
          ],
        ],
      );
    }

    final rows = <Widget>[];
    for (int i = 0; i < items.length; i += crossAxisCount) {
      final rowChildren = <Widget>[];
      for (int j = 0; j < crossAxisCount; j++) {
        final index = i + j;
        if (index < items.length) {
          rowChildren.add(Expanded(child: items[index]));
        } else {
          rowChildren.add(const Expanded(child: SizedBox.shrink()));
        }
        if (j < crossAxisCount - 1) {
          rowChildren.add(SizedBox(width: spacing));
        }
      }
      rows.add(
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: rowChildren,
        ),
      );
      if (i + crossAxisCount < items.length) {
        rows.add(SizedBox(height: spacing));
      }
    }

    return Column(children: rows);
  }

  Widget _buildActionCard({
    required BuildContext context,
    required SensorProvider provider,
    required bool isConnected,
    required bool isWide,
  }) {
    final statusInfo = Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: isConnected
                ? const Color(0xFFE6F7ED)
                : const Color(0xFFEAF4FF),
            shape: BoxShape.circle,
          ),
          child: Icon(
            isConnected
                ? Icons.bluetooth_connected_rounded
                : Icons.bluetooth_disabled_rounded,
            color: isConnected
                ? const Color(0xFF0F7B42)
                : const Color(0xFF0077E6),
            size: 22,
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                provider.connectionStatusText,
                style: const TextStyle(
                  fontSize: 15,
                  color: Color(0xFF0A2540),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                provider.lastUpdatedText,
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF5A738E),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );

    final connectButton = ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor:
            isConnected ? const Color(0xFFD92D20) : const Color(0xFF0077E6),
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      icon: const Icon(Icons.bluetooth_rounded, size: 20),
      label: Text(
        isConnected ? 'Disconnect' : 'Connect ESP32',
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
      ),
      onPressed: () async {
        if (isConnected) {
          await BleService().disconnect();
          provider.updateConnectionStatus(BleConnectionStatus.disconnected);
          return;
        }

        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const BluetoothScreen(),
          ),
        );
      },
    );

    final historyButton = OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        foregroundColor: const Color(0xFF0A2540),
        backgroundColor: const Color(0xFFF6FAFF),
        side: const BorderSide(color: Color(0xFFC2DDF7), width: 1.4),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      icon: const Icon(
        Icons.history_rounded,
        color: Color(0xFF0077E6),
        size: 20,
      ),
      label: const Text(
        'View Sensor History',
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
      ),
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const HistoryScreen(),
          ),
        );
      },
    );

    final analyticsButton = ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF0088FF),
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      icon: const Icon(Icons.analytics_outlined, size: 20),
      label: const Text(
        'Water Analytics',
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
      ),
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const AnalyticsScreen(),
          ),
        );
      },
    );

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isWide ? 22 : 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFDCECFB), width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x140066CC),
            blurRadius: 20,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          if (isWide)
            Row(
              children: [
                Expanded(child: statusInfo),
                const SizedBox(width: 16),
                SizedBox(
                  width: 260,
                  child: connectButton,
                ),
              ],
            )
          else ...[
            statusInfo,
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: connectButton,
            ),
          ],
          const SizedBox(height: 14),
          if (isWide)
            Row(
              children: [
                Expanded(child: historyButton),
                const SizedBox(width: 14),
                Expanded(child: analyticsButton),
              ],
            )
          else ...[
            SizedBox(
              width: double.infinity,
              child: historyButton,
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: analyticsButton,
            ),
          ],
        ],
      ),
    );
  }
}

class _TopHeaderWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
        colors: [
          Color(0x4D29B6F6),
          Color(0x1A0077E6),
          Color(0x00FFFFFF),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final path = Path()
      ..moveTo(size.width * 0.35, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height * 0.82)
      ..quadraticBezierTo(
        size.width * 0.78,
        size.height * 0.45,
        size.width * 0.52,
        size.height * 0.62,
      )
      ..quadraticBezierTo(
        size.width * 0.40,
        size.height * 0.70,
        size.width * 0.35,
        0,
      )
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _HeroWavePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFEAF5FF)
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(0, size.height * 0.75)
      ..quadraticBezierTo(
        size.width * 0.25,
        size.height * 0.55,
        size.width * 0.52,
        size.height * 0.78,
      )
      ..quadraticBezierTo(
        size.width * 0.78,
        size.height * 0.96,
        size.width,
        size.height * 0.68,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
