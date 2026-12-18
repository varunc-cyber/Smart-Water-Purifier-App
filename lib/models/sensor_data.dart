class SensorData {
  final double temperature;
  final double tdsIn;
  final double tdsOut;
  final double ph;
  final double dissolvedOxygen;
  final double efficiency;
  final double qualityScore;
  final String qualityText;

  const SensorData({
    required this.temperature,
    required this.tdsIn,
    required this.tdsOut,
    required this.ph,
    required this.dissolvedOxygen,
    required this.efficiency,
    required this.qualityScore,
    required this.qualityText,
  });

  double get tds => tdsOut;

  factory SensorData.fromString(String data) {
    final packet = data.trim();

    if (packet.isEmpty) {
      throw const FormatException('Empty BLE packet');
    }

    final parts = packet.split(',');

    if (parts.length != 8) {
      throw const FormatException('Invalid BLE packet: expected 8 CSV values');
    }

    final normalizedValues = parts.map((part) => part.trim()).toList();

    final temperature = _parseDouble(normalizedValues[0], 'temperature');
    final tdsIn = _parseDouble(normalizedValues[1], 'tdsIn');
    final tdsOut = _parseDouble(normalizedValues[2], 'tdsOut');
    final ph = _parseDouble(normalizedValues[3], 'pH');
    final dissolvedOxygen = _parseDouble(normalizedValues[4], 'dissolvedOxygen');
    final efficiency = _parseDouble(normalizedValues[5], 'efficiency');
    final qualityScore = _parseDouble(normalizedValues[6], 'qualityScore');
    final qualityText = normalizedValues[7].toUpperCase();

    return SensorData(
      temperature: temperature,
      tdsIn: tdsIn,
      tdsOut: tdsOut,
      ph: ph,
      dissolvedOxygen: dissolvedOxygen,
      efficiency: efficiency,
      qualityScore: qualityScore,
      qualityText: qualityText,
    );
  }

  static double _parseDouble(String value, String fieldName) {
    final parsed = double.tryParse(value);

    if (parsed == null) {
      throw FormatException('Invalid $fieldName value: $value');
    }

    return parsed;
  }
}