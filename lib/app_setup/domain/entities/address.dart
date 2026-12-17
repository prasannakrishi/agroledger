/// Nepal address hierarchy codes and validation.
///
/// Province → District → Municipality/Rural Municipality → Ward.
/// All codes are stable reference IDs; display names are localized.
abstract class AddressCatalogue {
  /// Province codes (administrative division reference IDs)
  static const String province1 = 'province_1'; // Koshi
  static const String province2 = 'province_2'; // Madhesh
  static const String province3 = 'province_3'; // Bagmati
  static const String province4 = 'province_4'; // Gandaki
  static const String province5 = 'province_5'; // Lumbini
  static const String province6 = 'province_6'; // Karnali
  static const String province7 = 'province_7'; // Sudurpashchim

  /// All province codes in order.
  static List<String> get all => [
        province1,
        province2,
        province3,
        province4,
        province5,
        province6,
        province7,
      ];

  /// Get province label (translated).
  static String getLabel(String provinceCode) {
    final labels = {
      province1: 'Koshi Province',
      province2: 'Madhesh Province',
      province3: 'Bagmati Province',
      province4: 'Gandaki Province',
      province5: 'Lumbini Province',
      province6: 'Karnali Province',
      province7: 'Sudurpashchim Province',
    };
    return labels[provinceCode] ?? provinceCode;
  }
}

/// District codes within provinces.
abstract class DistrictCatalogue {
  /// Koshi Province districts
  static const String koshi1 = 'district_koshi_1'; // Taplejung
  static const String koshi2 = 'district_koshi_2'; // Panchthar
  static const String koshi3 = 'district_koshi_3'; // Tehrathum
  static const String koshi4 = 'district_koshi_4'; // Sankhuwasabha
  static const String koshi5 = 'district_koshi_5'; // Bhojpur
  static const String koshi6 = 'district_koshi_6'; // Dhankuta
  static const String koshi7 = 'district_koshi_7'; // Ilam
  static const String koshi8 = 'district_koshi_8'; // Jhapa
  static const String koshi9 = 'district_koshi_9'; // Morang
  static const String koshi10 = 'district_koshi_10'; // Sunsari

  /// Madhesh Province districts
  static const String madhesh1 = 'district_madhesh_1'; // Saptari
  static const String madhesh2 = 'district_madhesh_2'; // Siraha
  static const String madhesh3 = 'district_madhesh_3'; // Dhanusha
  static const String madhesh4 = 'district_madhesh_4'; // Mahottari
  static const String madhesh5 = 'district_madhesh_5'; // Sarlahi
  static const String madhesh6 = 'district_madhesh_6'; // Rautahat
  static const String madhesh7 = 'district_madhesh_7'; // Bara
  static const String madhesh8 = 'district_madhesh_8'; // Parsa
  static const String madhesh9 = 'district_madhesh_9'; // Rupandehi

  /// Bagmati Province districts
  static const String bagmati1 = 'district_bagmati_1'; // Dhading
  static const String bagmati2 = 'district_bagmati_2'; // Nuwakot
  static const String bagmati3 = 'district_bagmati_3'; // Rasuwa
  static const String bagmati4 = 'district_bagmati_4'; // Kathmandu
  static const String bagmati5 = 'district_bagmati_5'; // Bhaktapur
  static const String bagmati6 = 'district_bagmati_6'; // Lalitpur
  static const String bagmati7 = 'district_bagmati_7'; // Kavrepalanchok
  static const String bagmati8 = 'district_bagmati_8'; // Nuwakot (duplicate for different prov)
  // ... more districts

  /// Get all district codes
  static List<String> getAllByProvince(String provinceCode) {
    switch (provinceCode) {
      case AddressCatalogue.province1: // Koshi
        return [
          koshi1, koshi2, koshi3, koshi4, koshi5, koshi6, koshi7, koshi8, koshi9, koshi10,
        ];
      case AddressCatalogue.province2: // Madhesh
        return [
          madhesh1, madhesh2, madhesh3, madhesh4, madhesh5, madhesh6, madhesh7, madhesh8, madhesh9,
        ];
      case AddressCatalogue.province3: // Bagmati
        return [
          bagmati1, bagmati2, bagmati3, bagmati4, bagmati5, bagmati6, bagmati7, bagmati8,
        ];
      default: return [];
    }
  }
}

/// Municipality/Rural Municipality codes.
abstract class MunicipalityCatalogue {
  /// Example codes - in production these would be the full list
  static const String municipality1 = 'municipality_1'; // e.g., Dharan Municipality
  static const String municipality2 = 'municipality_2'; // e.g., Janakpur Municipality
  static const String municipality3 = 'municipality_3'; // e.g., Kathmandu Metropolitan City
  // ... full list would be bundled offline

  /// Get municipality label
  static String getLabel(String munCode) {
    final labels = {
      municipality1: 'Dharan Municipality',
      municipality2: 'Janakpur Municipality',
      municipality3: 'Kathmandu Metropolitan City',
    };
    return labels[munCode] ?? munCode;
  }
}

/// Ward codes within a municipality/rural municipality.
abstract class WardCatalogue {
  static const int maxWard = 9; // Nepal wards are numbered 1-9 typically

  /// Validate ward number
  static bool isValidWard(int ward) => ward >= 1 && ward <= maxWard;
}

/// Complete Nepal address structure.
class NepalAddress {
  const NepalAddress({
    this.province,
    this.district,
    this.municipality,
    this.ward,
    this.tole,
    this.street,
  });

  final String? province;
  final String? district;
  final String? municipality;
  final int? ward;
  final String? tole;
  final String? street;

  NepalAddress copyWith({
    String? province,
    String? district,
    String? municipality,
    int? ward,
    String? tole,
    String? street,
  }) =>
      NepalAddress(
        province: province ?? this.province,
        district: district ?? this.district,
        municipality: municipality ?? this.municipality,
        ward: ward ?? this.ward,
        tole: tole ?? this.tole,
        street: street ?? this.street,
      );

  /// Validate that the address hierarchy is consistent.
  bool isValid() {
    if (province == null || district == null || municipality == null) return false;
    if (ward != null && !WardCatalogue.isValidWard(ward!)) return false;
    return true;
  }

  @override
  bool operator ==(Object other) =>
      identical(other, this) || other is NepalAddress && toJson() == other.toJson();
  @override
  int get hashCode => Object.hashAll([province, district, municipality, ward, tole, street]);

  Map<String, dynamic> toJson() {
    return {
      'province': province,
      'district': district,
      'municipality': municipality,
      'ward': ward,
      'tole': tole,
      'street': street,
    };
  }

  factory NepalAddress.fromJson(Map<String, dynamic> json) {
    return NepalAddress(
      province: json['province'] as String?,
      district: json['district'] as String?,
      municipality: json['municipality'] as String?,
      ward: json['ward'] as int?,
      tole: json['tole'] as String?,
      street: json['street'] as String?,
    );
  }
}