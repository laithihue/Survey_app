// import 'package:nylo_framework/nylo_framework.dart';

// class SurveyResult extends Model {
//   static StorageKey key = "survey_result";
//   SurveyResult() : super(key: key);

//   SurveyResult.fromJson(data) : super(key: key) {

//   }

//   @override
//   toJson() {
//     return {};
//   }
// }

import 'dart:convert';

/// Survey Result Model
/// Represents a survey/investigation record collected in the field
class SurveyResult {
  /// Local SQLite ID (auto-increment)
  int? oid;

  /// Server ID (null if not yet synced to server)
  int? id;

  /// Dynamic form data as JSON string
  String? rawData;

  /// Username of the person who created this record
  String? username;

  /// Investigation plan ID
  int? planId;

  /// Project ID
  int? projectId;

  /// Investigation object ID
  int? objectId;

  /// Sync status: 0 = not synced, 1 = synced
  int isSynced;

  /// List of photo file paths
  List<String> photos;

  /// Created timestamp
  DateTime? createdAt;

  /// Updated timestamp
  DateTime? updatedAt;
  DateTime? syncedAt;
  String? labelColumn;
  String? keyColumn;
  String? geom;
  int? formId;
  String? deviceId;
  String? objectColor;

  ///Plan name, add later
  String? planName;

  ///Object name, add later
  String? objectName;

  SurveyResult({
    this.oid,
    this.id,
    this.rawData,
    this.username,
    this.planId,
    this.projectId,
    this.objectId,
    this.isSynced = 0,
    this.photos = const [],
    this.createdAt,
    this.updatedAt,
    this.syncedAt,
    this.labelColumn,
    this.keyColumn,
    this.geom,
    this.formId,
    this.deviceId,
    this.objectColor,
    this.planName,
    this.objectName,
  });

  /// Get parsed raw data as Map
  Map<String, dynamic>? get parsedData {
    if (rawData == null || rawData!.isEmpty) return null;
    try {
      return jsonDecode(rawData!) as Map<String, dynamic>;
    } catch (e) {
      return null;
    }
  }

  /// Check if record is synced
  bool get synced => isSynced == 1;

  /// Convert to SQLite Map
  Map<String, dynamic> toMap() {
    return {
      'oid': oid,
      'id': id,
      'raw_data': rawData,
      'username': username,
      'plan_id': planId,
      'project_id': projectId,
      'object_id': objectId,
      'is_synced': isSynced,
      'photos': photos.isNotEmpty ? jsonEncode(photos) : null,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'synced_at': syncedAt?.toIso8601String(),
      'label_column': labelColumn,
      'key_column': keyColumn,
      'geom': geom,
      'form_id': formId,
      'device_id': deviceId,
      'object_color': objectColor,
      'plan_name': planName,
      'object_name': objectName,
    };
  }

  /// Create from SQLite Map
  factory SurveyResult.fromMap(Map<String, dynamic> map) {
    // Try to extract ID from raw_data if not set
    int? extractedId = map['id'] as int?;
    if (extractedId == null && map['raw_data'] != null) {
      try {
        final data = jsonDecode(map['raw_data'] as String);
        if (data is Map && data.containsKey('id')) {
          extractedId = data['id'] as int?;
        }
      } catch (e) {
        // Ignore parsing errors
      }
    }

    return SurveyResult(
      oid: map['oid'] as int?,
      id: extractedId,
      rawData: map['raw_data'] as String?,
      username: map['username'] as String?,
      planId: map['plan_id'] as int?,
      projectId: map['project_id'] as int?,
      objectId: map['object_id'] as int?,
      isSynced: (map['is_synced'] as int?) ?? 0,
      photos: map['photos'] != null
          ? List<String>.from(jsonDecode(map['photos'] as String))
          : [],
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'] as String)
          : null,
      updatedAt: map['updated_at'] != null
          ? DateTime.parse(map['updated_at'] as String)
          : null,
      syncedAt: map['synced_at'] != null
          ? DateTime.parse(map['synced_at'] as String)
          : null,
      keyColumn: map['key_column'] as String?,
      labelColumn: map['label_column'] as String?,
      geom: map['geom'] as String?,
      formId: map['form_id'] as int?,
      deviceId: map['device_id'] as String?,
      objectColor: map['object_color'] as String?,
      planName: map['plan_name'] as String?,
      objectName: map['object_name'] as String?,
    );
  }

  /// Create from JSON (for API response)
  factory SurveyResult.fromJson(Map<String, dynamic> json) {
    return SurveyResult(
      oid: json['oid'] as int?,
      id: json['id'] as int?,
      rawData: json['raw_data'] != null ? jsonEncode(json['raw_data']) : null,
      username: json['username'] as String?,
      planId: json['plan_id'] as int?,
      projectId: json['project_id'] as int?,
      objectId: json['object_id'] as int?,
      isSynced: 1, // From server means synced
      photos: json['photos'] != null
          ? List<String>.from(json['photos'] as List)
          : [],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
      syncedAt: json['synced_at'] != null
          ? DateTime.parse(json['synced_at'] as String)
          : null,
      keyColumn: json['key_column'] as String?,
      labelColumn: json['label_column'] as String?,
      geom: json['geom'] as String?,
      formId: json['form_id'] as int?,
      deviceId: json['device_id'] as String?,
      objectColor: json['object_color'] as String?,
      planName: json['plan_name'] as String?,
      objectName: json['object_name'] as String?,
    );
  }
  Map<String, dynamic>? get parsedGeom {
    if (geom == null || geom!.isEmpty) return null;
    try {
      return jsonDecode(geom!) as Map<String, dynamic>;
    } catch (e) {
      return null;
    }
  }

  /// Convert to JSON (for API request)
  Map<String, dynamic> toJson() {
    return {
      'oid': oid,
      if (id != null) 'id': id,
      'raw_data': parsedData,
      'username': username,
      'plan_id': planId,
      'project_id': projectId,
      'object_id': objectId,
      'photos': photos,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'synced_at': syncedAt?.toIso8601String(),
      'label_column': labelColumn,
      'key_column': keyColumn,
      'geom': parsedGeom,
      'form_id': formId,
      'device_id': deviceId,
      'plan_name': planName,
      'object_name': objectName,
    };
  }

  /// Copy with method
  SurveyResult copyWith({
    int? oid,
    int? id,
    String? rawData,
    String? username,
    int? planId,
    int? projectId,
    int? objectId,
    int? isSynced,
    List<String>? photos,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? keyColumn,
    String? labelColumn,
    String? geom,
    int? formId,
    String? deviceId,
    String? objectColor,
    String? planName,
    String? objectName,
  }) {
    return SurveyResult(
      oid: oid ?? this.oid,
      id: id ?? this.id,
      rawData: rawData ?? this.rawData,
      username: username ?? this.username,
      planId: planId ?? this.planId,
      projectId: projectId ?? this.projectId,
      objectId: objectId ?? this.objectId,
      isSynced: isSynced ?? this.isSynced,
      photos: photos ?? this.photos,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncedAt: syncedAt ?? this.syncedAt,
      keyColumn: keyColumn ?? this.keyColumn,
      labelColumn: labelColumn ?? this.labelColumn,
      geom: geom ?? this.geom,
      formId: formId ?? this.formId,
      deviceId: deviceId ?? this.deviceId,
      objectColor: objectColor,
      planName: planName ?? this.planName,
      objectName: objectName ?? this.objectName,
    );
  }
}
