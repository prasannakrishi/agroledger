import '../../domain/entities/measurement.dart';
import '../../domain/entities/unit_catalogue.dart';

/// Local measurement data source with bundled Nepal-relevant unit catalogue.
/// Each measurement retains its own unit code as required by the spec.
class MeasurementLocalDataSource {
  MeasurementLocalDataSource();

  /// Create a measurement from a value and unit code.
  Measurement createMeasurement({
    required double value,
    required String unit, // unit code from UnitCatalogue
    double? normalizedSquareMetres,
  }) {
    return Measurement(
      value: value,
      unit: unit,
      normalizedSquareMetres: normalizedSquareMetres,
    );
  }

  /// Get all land area unit codes.
  List<String> getLandAreaUnits() => UnitCatalogue.landAreaUnits;

  /// Get label for a unit code.
  String getUnitLabel(String unitCode) => UnitCatalogue.getLabel(unitCode);

  /// Get conversion factor to square metres.
  double getConversionToSquareMetres(String unitCode) =>
      UnitCatalogue.getConversionToSquareMetres(unitCode);

  /// Parse a human-readable unit label into its code.
  String? parseUnitFromLabel(String label) => UnitCatalogue.parseFromLabel(label);

  /// Validate a measurement entry.
  String? validateMeasurement(Measurement measurement) {
    if (measurement.value <= 0) {
      return 'Value must be greater than 0.';
    }
    if (measurement.unit.isEmpty) {
      return 'Unit is required for measurement.';
    }
    if (!UnitCatalogue.landAreaUnits.contains(measurement.unit) &&
        measurement.unit != UnitCatalogue.squareMetre) {
      return 'Unsupported unit: ${measurement.unit}';
    }
    return null;
  }
}