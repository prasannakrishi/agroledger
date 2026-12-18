/// Stable catalogue IDs for agricultural activities.
/// These IDs are independent of translated display labels and version-safe.
abstract class ActivityCatalogue {
  /// Crop Production category
  static const String cropProduction = 'crop_production';
  /// Livestock & Animal Husbandry category
  static const String livestock = 'livestock';
  /// Dairy & Poultry category
  static const String dairyPoultry = 'dairy_poultry';
  /// Aquaculture category
  static const String aquaculture = 'aquaculture';
  /// Horticulture & Nursery category
  static const String horticultureNursery = 'horticulture_nursery';
  /// Agricultural Services category
  static const String agriculturalServices = 'agricultural_services';
  /// Other / user-defined
  static const String other = 'other';

  /// All catalogue IDs, ordered by category for UI rendering.
  static List<String> get all => [
        cropProduction,
        livestock,
        dairyPoultry,
        aquaculture,
        horticultureNursery,
        agriculturalServices,
        other,
      ];
}

/// A single agricultural activity selection.
class Activity {
  const Activity({
    required this.id,
    required this.name,
    this.category,
    this.description,
  });

  final String id;
  final String name;
  final String? category;
  final String? description;

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'category': category,
        'description': description,
      };

  factory Activity.fromMap(Map<String, dynamic> map) => Activity(
        id: map['id'] as String,
        name: map['name'] as String,
        category: map['category'] as String?,
        description: map['description'] as String?,
      );

  @override
  bool operator ==(Object other) =>
      identical(other, this) || other is Activity && id == other.id;
  @override
  int get hashCode => id.hashCode;

  /// Human-readable category label, translated per locale.
  String getCategoryLabel() {
    final categories = {
      ActivityCatalogue.cropProduction: 'Crop Production',
      ActivityCatalogue.livestock: 'Livestock & Animal Husbandry',
      ActivityCatalogue.dairyPoultry: 'Dairy & Poultry',
      ActivityCatalogue.aquaculture: 'Aquaculture',
      ActivityCatalogue.horticultureNursery: 'Horticulture & Nursery',
      ActivityCatalogue.agriculturalServices: 'Agricultural Services',
      ActivityCatalogue.other: 'Other',
    };
    return categories[id] ?? id;
  }

  /// Measurement unit for this activity, if applicable to farm configuration.
  String? get measurementUnit {
    return null; // Activities don't have measurement units at the catalogue level
  }

  /// All activity IDs within a given category.
  static List<String> getIdsByCategory(String category) {
    return _categoryMap()[category] ?? [];
  }

  static Map<String, List<String>> _categoryMap() {
    return {
      ActivityCatalogue.cropProduction: [
        'cereal_crops',
        'pulses_legumes',
        'oilseeds',
        'vegetables',
        'fruits',
        'spices_plantation',
        'cash_crops',
        'seed_production',
      ],
      ActivityCatalogue.livestock: [
        'cattle',
        'buffalo',
        'goat',
        'sheep',
        'pig',
        'rabbit',
      ],
      ActivityCatalogue.dairyPoultry: [
        'dairy',
        'milk_collection',
        'poultry',
        'broiler',
        'layer',
        'duck',
      ],
      ActivityCatalogue.aquaculture: [
        'fish',
        'prawn',
        'integrated_aquaculture',
      ],
      ActivityCatalogue.horticultureNursery: [
        'plant_nursery',
        'floriculture',
        'mushroom',
        'beekeeping',
        'landscape_gardening',
      ],
      ActivityCatalogue.agriculturalServices: [
        'farm_machinery_services',
        'land_preparation',
        'irrigation',
        'harvesting',
        'transportation',
        'agro_processing',
        'agricultural_trading',
      ],
      ActivityCatalogue.other: [],
    };
  }
}

/// Domain entities for each activity type with its specific configuration.
abstract class ActivityEntity {
  const ActivityEntity({required this.activityId});
  final String activityId;
}

/// Crop-specific configuration
class CropActivityConfig extends ActivityEntity {
  const CropActivityConfig({
    required super.activityId,
    this.cropType,
    this.variety,
    this.plantingDate,
    this.harvestDate,
    this.areaUnit,
    this.totalArea,
  });

  final String? cropType;
  final String? variety;
  final DateTime? plantingDate;
  final DateTime? harvestDate;
  final String? areaUnit;
  final double? totalArea;

  CropActivityConfig copyWith({
    String? cropType,
    String? variety,
    DateTime? plantingDate,
    DateTime? harvestDate,
    String? areaUnit,
    double? totalArea,
  }) =>
      CropActivityConfig(
        activityId: activityId,
        cropType: cropType ?? this.cropType,
        variety: variety ?? this.variety,
        plantingDate: plantingDate ?? this.plantingDate,
        harvestDate: harvestDate ?? this.harvestDate,
        areaUnit: areaUnit ?? this.areaUnit,
        totalArea: totalArea ?? this.totalArea,
      );
}

/// Livestock-specific configuration
class LivestockActivityConfig extends ActivityEntity {
  const LivestockActivityConfig({
    required super.activityId,
    this.animalType,
    this.breed,
    this.count,
    this.startDate,
    this.endDate,
  });

  final String? animalType;
  final String? breed;
  final int? count;
  final DateTime? startDate;
  final DateTime? endDate;

  LivestockActivityConfig copyWith({
    String? animalType,
    String? breed,
    int? count,
    DateTime? startDate,
    DateTime? endDate,
  }) =>
      LivestockActivityConfig(
        activityId: activityId,
        animalType: animalType ?? this.animalType,
        breed: breed ?? this.breed,
        count: count ?? this.count,
        startDate: startDate ?? this.startDate,
        endDate: endDate ?? this.endDate,
      );
}

/// Dairy-specific configuration
class DairyActivityConfig extends ActivityEntity {
  const DairyActivityConfig({
    required super.activityId,
    this.operationType,
    this.milkType,
    this.herdSize,
    this.dailyMilkYield,
    this.areaUnit,
    this.totalArea,
  });

  final String? operationType;
  final String? milkType;
  final int? herdSize;
  final double? dailyMilkYield;
  final String? areaUnit;
  final double? totalArea;

  DairyActivityConfig copyWith({
    String? operationType,
    String? milkType,
    int? herdSize,
    double? dailyMilkYield,
    String? areaUnit,
    double? totalArea,
  }) =>
      DairyActivityConfig(
        activityId: activityId,
        operationType: operationType ?? this.operationType,
        milkType: milkType ?? this.milkType,
        herdSize: herdSize ?? this.herdSize,
        dailyMilkYield: dailyMilkYield ?? this.dailyMilkYield,
        areaUnit: areaUnit ?? this.areaUnit,
        totalArea: totalArea ?? this.totalArea,
      );
}

/// Aquaculture-specific configuration
class AquacultureActivityConfig extends ActivityEntity {
  const AquacultureActivityConfig({
    required super.activityId,
    this.aquacultureType,
    this.species,
    this.stockingDensity,
    this.areaUnit,
    this.totalArea,
  });

  final String? aquacultureType;
  final String? species;
  final double? stockingDensity;
  final String? areaUnit;
  final double? totalArea;

  AquacultureActivityConfig copyWith({
    String? aquacultureType,
    String? species,
    double? stockingDensity,
    String? areaUnit,
    double? totalArea,
  }) =>
      AquacultureActivityConfig(
        activityId: activityId,
        aquacultureType: aquacultureType ?? this.aquacultureType,
        species: species ?? this.species,
        stockingDensity: stockingDensity ?? this.stockingDensity,
        areaUnit: areaUnit ?? this.areaUnit,
        totalArea: totalArea ?? this.totalArea,
      );
}

/// Horticulture & Nursery-specific configuration
class HorticultureNurseryActivityConfig extends ActivityEntity {
  const HorticultureNurseryActivityConfig({
    required super.activityId,
    this.nurseryType,
    this.cropType,
    this.areaUnit,
    this.totalArea,
    this.plantingDensity,
  });

  final String? nurseryType;
  final String? cropType;
  final String? areaUnit;
  final double? totalArea;
  final double? plantingDensity;

  HorticultureNurseryActivityConfig copyWith({
    String? nurseryType,
    String? cropType,
    String? areaUnit,
    double? totalArea,
    double? plantingDensity,
  }) =>
      HorticultureNurseryActivityConfig(
        activityId: activityId,
        nurseryType: nurseryType ?? this.nurseryType,
        cropType: cropType ?? this.cropType,
        areaUnit: areaUnit ?? this.areaUnit,
        totalArea: totalArea ?? this.totalArea,
        plantingDensity: plantingDensity ?? this.plantingDensity,
      );
}

/// Agricultural Services-specific configuration
class AgriculturalServicesActivityConfig extends ActivityEntity {
  const AgriculturalServicesActivityConfig({
    required super.activityId,
    this.serviceType,
    this.equipmentType,
    this.areaUnit,
    this.totalArea,
    this.durationDays,
  });

  final String? serviceType;
  final String? equipmentType;
  final String? areaUnit;
  final double? totalArea;
  final int? durationDays;

  AgriculturalServicesActivityConfig copyWith({
    String? serviceType,
    String? equipmentType,
    String? areaUnit,
    double? totalArea,
    int? durationDays,
  }) =>
      AgriculturalServicesActivityConfig(
        activityId: activityId,
        serviceType: serviceType ?? this.serviceType,
        equipmentType: equipmentType ?? this.equipmentType,
        areaUnit: areaUnit ?? this.areaUnit,
        totalArea: totalArea ?? this.totalArea,
        durationDays: durationDays ?? this.durationDays,
      );
}

/// Other / user-defined activity configuration
class OtherActivityConfig extends ActivityEntity {
  const OtherActivityConfig({
    required super.activityId,
    required this.description,
  });

  final String description;

  OtherActivityConfig copyWith({
    String? description,
  }) => OtherActivityConfig(
        activityId: activityId,
        description: description ?? this.description,
      );
}