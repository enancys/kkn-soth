// models/growth_record_model.dart
import 'package:intl/intl.dart';

class GrowthRecordModel {
  final int id;
  final int childId;
  final double height;
  final double weight;
  final double? headCircumference;
  final DateTime createdAt;
  final DateTime updatedAt;

  GrowthRecordModel({
    required this.id,
    required this.childId,
    required this.height,
    required this.weight,
    this.headCircumference,
    required this.createdAt,
    required this.updatedAt,
  });

  // Helper function untuk konversi aman ke int
  static int safeParseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) {
      return int.tryParse(value) ?? 0;
    }
    return 0;
  }

  // Helper function untuk konversi aman ke double
  static double safeParseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    if (value is String) {
      return double.tryParse(value) ?? 0.0;
    }
    return 0.0;
  }

  // Helper function untuk konversi nullable double
  static double? safeParseNullableDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    if (value is String) {
      return double.tryParse(value);
    }
    return null;
  }

  // Factory method untuk parse dari string
  factory GrowthRecordModel.fromJson(Map<String, dynamic> json) {
    print('\n🔍 DEBUG MODEL PARSING');
    print('Raw JSON keys: ${json.keys.toList()}');
    print('Raw JSON: $json');

    // Debug setiap field
    print('\nField checks:');
    print('  id: ${json['id']} (type: ${json['id']?.runtimeType})');
    print('  child_id: ${json['child_id']} (type: ${json['child_id']?.runtimeType})');
    print('  height: ${json['height']} (type: ${json['height']?.runtimeType})');
    print('  weight: ${json['weight']} (type: ${json['weight']?.runtimeType})');
    print('  head_circumference: ${json['head_circumference']} (type: ${json['head_circumference']?.runtimeType})');
    print('  created_at: ${json['created_at']} (type: ${json['created_at']?.runtimeType})');
    print('  date: ${json['date']} (type: ${json['date']?.runtimeType})');
    print('  updated_at: ${json['updated_at']} (type: ${json['updated_at']?.runtimeType})');

    // Parse tanggal - pilih antara date atau created_at
    DateTime parseDateTime() {
      try {
        // Prioritaskan field 'date' karena itu tanggal pengukuran
        if (json['date'] != null) {
          final dateStr = json['date'].toString();
          print('  ✅ Using date field: $dateStr');
          // Jika hanya tanggal tanpa waktu, tambahkan waktu default
          if (dateStr.length == 10) {
            return DateTime.parse('${dateStr}T00:00:00Z');
          }
          return DateTime.parse(dateStr);
        } else if (json['created_at'] != null) {
          final dateStr = json['created_at'].toString();
          print('  ✅ Using created_at field: $dateStr');
          return DateTime.parse(dateStr);
        }
      } catch (e) {
        print('  ❌ Date parse error: $e');
        print('  Raw value: ${json['date'] ?? json['created_at']}');
      }
      print('  ⚠️ No valid date field found, using now()');
      return DateTime.now();
    }

    DateTime parsedCreatedAt = parseDateTime();
    
    DateTime parseUpdatedAt() {
      try {
        if (json['updated_at'] != null) {
          final dateStr = json['updated_at'].toString();
          print('  ✅ Parsing updated_at: $dateStr');
          return DateTime.parse(dateStr);
        }
      } catch (e) {
        print('  ❌ Updated_at parse error: $e');
      }
      return parsedCreatedAt;
    }

    final model = GrowthRecordModel(
      id: safeParseInt(json['id']),
      childId: safeParseInt(json['child_id']), // Ini akan handle String "1"
      height: safeParseDouble(json['height']), // Ini akan handle String "85.2"
      weight: safeParseDouble(json['weight']), // Ini akan handle String "12.5"
      headCircumference: safeParseNullableDouble(json['head_circumference']),
      createdAt: parsedCreatedAt,
      updatedAt: parseUpdatedAt(),
    );

    print('\n✅ Parsed Model:');
    print('  id: ${model.id} (${model.id.runtimeType})');
    print('  childId: ${model.childId} (${model.childId.runtimeType})');
    print('  height: ${model.height} (${model.height.runtimeType})');
    print('  weight: ${model.weight} (${model.weight.runtimeType})');
    print('  headCircumference: ${model.headCircumference}');
    print('  createdAt: ${model.createdAt}');
    print('  updatedAt: ${model.updatedAt}');

    return model;
  }

  // Getter untuk date string format
  String get formattedDate => DateFormat('dd MMM yyyy').format(createdAt);
  String get formattedTime => DateFormat('HH:mm').format(createdAt);
  String get fullFormattedDate => DateFormat('EEEE, dd MMM yyyy', 'id_ID').format(createdAt);

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'child_id': childId,
      'height': height,
      'weight': weight,
      'head_circumference': headCircumference,
      'date': DateFormat('yyyy-MM-dd').format(createdAt),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  // Untuk keperluan display
  Map<String, dynamic> toDisplayJson() {
    return {
      'Tanggal': formattedDate,
      'Tinggi': '${height.toStringAsFixed(1)} cm',
      'Berat': '${weight.toStringAsFixed(1)} kg',
      'Lingkar Kepala': headCircumference != null ? '${headCircumference!.toStringAsFixed(1)} cm' : '-',
    };
  }

  @override
  String toString() {
    return 'GrowthRecordModel{id: $id, childId: $childId, height: $height, weight: $weight, date: $formattedDate}';
  }
}