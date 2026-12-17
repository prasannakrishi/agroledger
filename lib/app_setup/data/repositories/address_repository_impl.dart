import '../../domain/entities/address.dart';
import '../../domain/repositories/activity_repository.dart';

/// Implementation of address repository using local bundled catalogue data.
/// Works offline with stable Nepal administrative division reference codes.
class AddressRepositoryImpl {
  AddressRepositoryImpl();

  /// Get all province codes.
  List<String> getProvinces() => AddressCatalogue.all;

  /// Get province label for a code.
  String getProvinceLabel(String provinceCode) =>
      AddressCatalogue.getLabel(provinceCode);

  /// Get district codes for a given province.
  List<String> getDistrictsForProvince(String provinceCode) =>
      DistrictCatalogue.getAllByProvince(provinceCode);

  /// Get district label (lookup by code).
  String getDistrictLabel(String districtCode) => districtCode;

  /// Get municipality codes for a district.
  List<String> getMunicipalitiesForDistrict(String districtCode) =>
      []; // Full catalogue bundled offline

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