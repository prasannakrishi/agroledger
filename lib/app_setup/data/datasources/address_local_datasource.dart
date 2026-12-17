import '../../domain/entities/address.dart';
import '../../domain/repositories/activity_repository.dart';

/// Local address data source with bundled Nepal administrative division catalogue.
/// Works offline with stable reference codes.
class AddressLocalDataSource {
  AddressLocalDataSource();

  /// Get all province codes.
  List<String> getProvinces() => AddressCatalogue.all;

  /// Get province label for a code.
  String getProvinceLabel(String provinceCode) =>
      AddressCatalogue.getLabel(provinceCode);

  /// Get district codes for a given province.
  List<String> getDistrictsForProvince(String provinceCode) =>
      DistrictCatalogue.getAllByProvince(provinceCode);

  /// Get district label (needs lookup by code - simplified here).
  String getDistrictLabel(String districtCode) {
    // In a full implementation, this would map district codes to labels
    return districtCode; // placeholder
  }

  /// Get municipality codes for a district (simplified).
  List<String> getMunicipalitiesForDistrict(String districtCode) {
    // Full catalogue would be bundled offline
    return []; // placeholder
  }

  /// Get municipality label.
  String getMunicipalityLabel(String munCode) =>
      MunicipalityCatalogue.getLabel(munCode);

  /// Validate ward number.
  bool isValidWard(int ward) => WardCatalogue.isValidWard(ward);

  /// Create a NepalAddress from selected values.
  NepalAddress createAddress({
    String? province,
    String? district,
    String? municipality,
    int? ward,
    String? tole,
    String? street,
  }) {
    return NepalAddress(
      province: province,
      district: district,
      municipality: municipality,
      ward: ward,
      tole: tole,
      street: street,
    );
  }

  /// Validate that the address hierarchy is consistent.
  bool isValidAddress(NepalAddress address) {
    if (address.province == null || address.district == null ||
        address.municipality == null) return false;
    if (address.ward != null && !WardCatalogue.isValidWard(address.ward!)) return false;
    return true;
  }
}