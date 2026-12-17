/// Nepal-relevant measurement units as specified in APP_SETUP_SPEC.md.
/// Each measurement entry retains its own unit code; no global unit preference is required.
///
/// Supported units: Bigha, Kattha, Ropani, Aana, Paisa, Daam, Dhur, Acre, Hectare, square metre
abstract class UnitCatalogue {
  /// Land area units
  static const String bigha = 'bigha';
  static const String kattha = 'kattha';
  static const String ropani = 'ropani';
  static const String aana = 'aana';
  static const String paisa = 'paisa';
  static const String daam = 'daam';
  static const String dhur = 'dhur';
  static const String acre = 'acre';
  static const String hectare = 'hectare';
  static const String squareMetre = 'square_metre';

  /// All land area unit codes.
  static List<String> get landAreaUnits => [
        bigha,
        kattha,
        ropani,
        aana,
        paisa,
        daam,
        dhur,
        acre,
        hectare,
        squareMetre,
      ];

  /// Get human-readable label for a land area unit.
  static String getLabel(String unitCode) {
    final labels = {
      bigha: 'Bigha',
      kattha: 'Kattha',
      ropani: 'Ropani',
      aana: 'Aana',
      paisa: 'Paisa',
      daam: 'Daam',
      dhur: 'Dhur',
      acre: 'Acre',
      hectare: 'Hectare',
      squareMetre: 'Square Metre',
    };
    return labels[unitCode] ?? unitCode;
  }

  /// Get conversion factor to square metres (1.0 = square metre).
  /// Original values and units are preserved; this is only for normalized calculations.
  static double getConversionToSquareMetres(String unitCode) {
    final factors = {
      bigha: 6772.74,     // 1 Bigha ≈ 6772.74 m² (varies by region)
      kattha: 338.64,     // 1 Kattha ≈ 338.64 m²
      ropani: 508.72,     // 1 Ropani ≈ 508.72 m²
      aana: 31.80,        // 1 Aana ≈ 31.80 m² (1/16 Ropani)
      paisa: 3.18,        // 1 Paisa ≈ 3.18 m² (1/160 Ropani)
      daam: 0.318,        // 1 Daam ≈ 0.318 m² (1/1600 Ropani)
      dhur: 67.73,        // 1 Dhur ≈ 67.73 m² (varies)
      acre: 4046.86,      // 1 Acre = 4046.86 m²
      hectare: 10000.0,   // 1 Hectare = 10000 m²
      squareMetre: 1.0,   // 1 m² = 1 m²
    };
    return factors[unitCode] ?? 1.0;
  }

  /// Parse a human-readable unit string into its code.
  static String? parseFromLabel(String label) {
    final reverse = {
      'bigha': bigha,
      'kattha': kattha,
      'ropani': ropani,
      'aana': aana,
      'paisa': paisa,
      'daam': daam,
      'dhur': dhur,
      'acre': acre,
      'hectare': hectare,
      'square metre': squareMetre,
      'square_metre': squareMetre,
      'sq m': squareMetre,
    };
    return reverse[label.toLowerCase()];
  }
}

/// A measurement entry with its own unit, as required by the spec.
// ignore: must_be_immutable
class Measurement {
  Measurement({
    required this.value,
    required this.unit,
    this.normalizedSquareMetres,
  }) : assert(unit != null && unit.isNotEmpty);

  final double value;
  final String unit; // unit code from UnitCatalogue
  final double? normalizedSquareMetres; // calculated, not stored as replacement

  Measurement copyWith({
    double? value,
    String? unit,
    double? normalizedSquareMetres,
  }) =>
      Measurement(
        value: value ?? this.value,
        unit: unit ?? this.unit,
        normalizedSquareMetres: normalizedSquareMetres ?? this.normalizedSquareMetres,
      );

  /// Convert this measurement to square metres (normalized, original preserved).
  double toSquareMetres() {
    if (normalizedSquareMetres != null) return normalizedSquareMetres!;
    final factor = UnitCatalogue.getConversionToSquareMetres(unit);
    return value * factor;
  }

  @override
  bool operator ==(Object other) =>
      identical(other, this) ||
      other is Measurement && value == other.value && unit == other.unit;

  @override
  int get hashCode => Object.hash(value, unit);

  @override
  String toString() => '$value $unit';
}