import '../../../domain/entities/workspace.dart';
import 'activity.dart';
import 'measurement.dart';

/// The complete configured workspace resulting from the App Setup Wizard.
/// This entity represents the fully configured state after all 8 steps are completed.
class SetupWorkspace {
  const SetupWorkspace({
    required this.workspace,
    required this.workspaceType,
    required this.selectedActivities,
    this.areaConfiguration,
    this.financialConfiguration,
    this.regionalPreferences,
    required this.schemaVersion,
  });

  final Workspace workspace;
  final String workspaceType; // 'personal_farm' or 'organization'
  final List<Activity> selectedActivities;
  final FarmAreaConfiguration? areaConfiguration;
  final FinancialConfiguration? financialConfiguration;
  final RegionalPreferences? regionalPreferences;
  final String schemaVersion; // e.g., '1.0.0'

  SetupWorkspace copyWith({
    Workspace? workspace,
    String? workspaceType,
    List<Activity>? selectedActivities,
    FarmAreaConfiguration? areaConfiguration,
    FinancialConfiguration? financialConfiguration,
    RegionalPreferences? regionalPreferences,
    String? schemaVersion,
  }) =>
      SetupWorkspace(
        workspace: workspace ?? this.workspace,
        workspaceType: workspaceType ?? this.workspaceType,
        selectedActivities: selectedActivities ?? this.selectedActivities,
        areaConfiguration: areaConfiguration ?? this.areaConfiguration,
        financialConfiguration: financialConfiguration ?? this.financialConfiguration,
        regionalPreferences: regionalPreferences ?? this.regionalPreferences,
        schemaVersion: schemaVersion ?? this.schemaVersion,
      );

  Map<String, dynamic> toMap() {
    return {
      'workspace': workspace.toMap(),
      'workspaceType': workspaceType,
      'selectedActivities': selectedActivities.map((a) => a.toMap()).toList(),
      'schemaVersion': schemaVersion,
      if (areaConfiguration != null) 'areaConfiguration': areaConfiguration!.toMap(),
      if (financialConfiguration != null) 'financialConfiguration': financialConfiguration!.toMap(),
      if (regionalPreferences != null) 'regionalPreferences': regionalPreferences!.toMap(),
    };
  }

  factory SetupWorkspace.fromMap(Map<String, dynamic> map) {
    final workspace = Workspace.fromMap(map['workspace']);
    final workspaceType = map['workspaceType'] as String;
    final selectedActivities = (map['selectedActivities'] as List)
        .map((a) => Activity.fromMap(a as Map<String, dynamic>))
        .toList();
    final areaConfiguration = map['areaConfiguration'] != null
        ? FarmAreaConfiguration.fromMap(map['areaConfiguration'] as Map<String, dynamic>)
        : null;
    final financialConfiguration = map['financialConfiguration'] != null
        ? FinancialConfiguration.fromMap(map['financialConfiguration'] as Map<String, dynamic>)
        : null;
    final regionalPreferences = map['regionalPreferences'] != null
        ? RegionalPreferences.fromMap(map['regionalPreferences'] as Map<String, dynamic>)
        : null;
    return SetupWorkspace(
      workspace: workspace,
      workspaceType: workspaceType,
      selectedActivities: selectedActivities,
      areaConfiguration: areaConfiguration,
      financialConfiguration: financialConfiguration,
      regionalPreferences: regionalPreferences,
      schemaVersion: map['schemaVersion'] as String,
    );
  }
}

/// Farm area configuration collected during setup.
class FarmAreaConfiguration {
  const FarmAreaConfiguration({
    required this.totalArea,
    required this.totalAreaUnit,
    this.farmLocation,
    this.numFields,
  });

  final Measurement totalArea;
  final String totalAreaUnit; // unit code from UnitCatalogue
  final String? farmLocation;
  final int? numFields;

  FarmAreaConfiguration copyWith({
    Measurement? totalArea,
    String? totalAreaUnit,
    String? farmLocation,
    int? numFields,
  }) =>
      FarmAreaConfiguration(
        totalArea: totalArea ?? this.totalArea,
        totalAreaUnit: totalAreaUnit ?? this.totalAreaUnit,
        farmLocation: farmLocation ?? this.farmLocation,
        numFields: numFields ?? this.numFields,
      );

  Map<String, dynamic> toMap() {
    return {
      'totalArea': totalArea.value,
      'totalAreaUnit': totalArea.unit,
      'farmLocation': farmLocation,
      'numFields': numFields,
    };
  }

  factory FarmAreaConfiguration.fromMap(Map<String, dynamic> map) {
    return FarmAreaConfiguration(
      totalArea: Measurement(
        value: (map['totalArea'] as num).toDouble(),
        unit: map['totalAreaUnit'] as String,
      ),
      totalAreaUnit: map['totalAreaUnit'] as String? ?? UnitCatalogue.squareMetre,
      farmLocation: map['farmLocation'] as String?,
      numFields: map['numFields'] as int?,
    );
  }
}

/// Financial configuration collected during setup.
class FinancialConfiguration {
  const FinancialConfiguration({
    this.currency,
    this.fiscalYearStart,
    this.fiscalYearEnd,
    required this.paymentMethods,
  });

  final String? currency; // ISO currency code, defaults to NPR
  final DateTime? fiscalYearStart;
  final DateTime? fiscalYearEnd;
  final List<String> paymentMethods; // codes from payment method catalogue

  FinancialConfiguration copyWith({
    String? currency,
    DateTime? fiscalYearStart,
    DateTime? fiscalYearEnd,
    List<String>? paymentMethods,
  }) =>
      FinancialConfiguration(
        currency: currency ?? this.currency,
        fiscalYearStart: fiscalYearStart ?? this.fiscalYearStart,
        fiscalYearEnd: fiscalYearEnd ?? this.fiscalYearEnd,
        paymentMethods: paymentMethods ?? this.paymentMethods,
      );

  static const List<String> defaultPaymentMethods = [
    'cash',
    'bank_transfer',
    'cheque',
    'mobile_banking',
    'digital_wallet',
    'qr_payment',
    'other',
  ];

  Map<String, dynamic> toMap() {
    return {
      'currency': currency,
      'fiscalYearStart': fiscalYearStart?.toIso8601String(),
      'fiscalYearEnd': fiscalYearEnd?.toIso8601String(),
      'paymentMethods': paymentMethods,
    };
  }

  factory FinancialConfiguration.fromMap(Map<String, dynamic> map) {
    final startDate = map['fiscalYearStart'] != null
        ? DateTime.parse(map['fiscalYearStart'] as String)
        : null;
    final endDate = map['fiscalYearEnd'] != null
        ? DateTime.parse(map['fiscalYearEnd'] as String)
        : null;
    final methods = map['paymentMethods'] as List<dynamic>?;
    return FinancialConfiguration(
      currency: map['currency'] as String?,
      fiscalYearStart: startDate,
      fiscalYearEnd: endDate,
      paymentMethods: methods != null
          ? methods.map((m) => m as String).toList()
          : List<String>.from(FinancialConfiguration.defaultPaymentMethods),
    );
  }
}

/// Regional preferences collected during setup.
class RegionalPreferences {
  const RegionalPreferences({
    this.language,
    required this.timeZone,
  });

  final String? language; // e.g., 'en', 'ne' for Nepali
  final String timeZone; // e.g., 'Asia/Kathmandu'

  RegionalPreferences copyWith({
    String? language,
    String? timeZone,
  }) =>
      RegionalPreferences(
        language: language ?? this.language,
        timeZone: timeZone ?? this.timeZone,
      );

  Map<String, dynamic> toMap() {
    return {
      'language': language,
      'timeZone': timeZone,
    };
  }

  factory RegionalPreferences.fromMap(Map<String, dynamic> map) {
    return RegionalPreferences(
      language: map['language'] as String?,
      timeZone: map['timeZone'] as String? ?? 'Asia/Kathmandu',
    );
  }
}