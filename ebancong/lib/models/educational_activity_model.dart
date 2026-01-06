// models/educational_activity_model.dart
class EducationalActivity {
  final int id;
  final int childId;
  final String title;
  final String? description;
  final DateTime date;
  final String? location;
  final String? photo;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final Map<String, dynamic>? child;

  EducationalActivity({
    required this.id,
    required this.childId,
    required this.title,
    this.description,
    required this.date,
    this.location,
    this.photo,
    this.createdAt,
    this.updatedAt,
    this.child,
  });

  factory EducationalActivity.fromJson(Map<String, dynamic> json) {
    try {
      print('📋 Parsing EducationalActivity JSON keys: ${json.keys}');

      // Safe parsing untuk int
      final dynamic idValue = json['id'];
      final int parsedId = _parseIntSafely(idValue, 'id');

      final dynamic childIdValue = json['child_id'];
      final int parsedChildId = _parseIntSafely(childIdValue, 'child_id');

      // Safe parsing untuk tanggal
      final DateTime parsedDate = _parseDateSafely(json['date'], 'date');

      DateTime? parsedCreatedAt;
      if (json['created_at'] != null) {
        parsedCreatedAt = _parseDateSafely(json['created_at'], 'created_at');
      }

      DateTime? parsedUpdatedAt;
      if (json['updated_at'] != null) {
        parsedUpdatedAt = _parseDateSafely(json['updated_at'], 'updated_at');
      }

      // Parse child data jika ada
      Map<String, dynamic>? parsedChild;
      if (json['child'] != null && json['child'] is Map) {
        parsedChild = Map<String, dynamic>.from(json['child']);
      }

      return EducationalActivity(
        id: parsedId,
        childId: parsedChildId,
        title: _parseStringSafely(json['title'], 'title'),
        description: json['description']?.toString(),
        date: parsedDate,
        location: json['location']?.toString(),
        photo: json['photo']?.toString(),
        createdAt: parsedCreatedAt,
        updatedAt: parsedUpdatedAt,
        child: parsedChild,
      );
    } catch (e) {
      print('❌ Error parsing EducationalActivity: $e');
      print('❌ Problematic JSON: $json');
      rethrow;
    }
  }

  // Helper method untuk parsing int dengan aman
  static int _parseIntSafely(dynamic value, String fieldName) {
    print('🔄 Parsing $fieldName: $value (type: ${value.runtimeType})');

    if (value == null) {
      print('⚠️ Warning: $fieldName is null, returning 0');
      return 0;
    }

    if (value is int) {
      return value;
    }

    if (value is String) {
      final trimmed = value.trim();
      if (trimmed.isEmpty) {
        print('⚠️ Warning: $fieldName is empty string, returning 0');
        return 0;
      }

      final parsed = int.tryParse(trimmed);
      if (parsed != null) {
        return parsed;
      } else {
        print(
          '⚠️ Warning: Cannot parse string "$value" to int for $fieldName, returning 0',
        );
        return 0;
      }
    }

    if (value is double) {
      return value.toInt();
    }

    print(
      '⚠️ Warning: Unexpected type ${value.runtimeType} for $fieldName, returning 0',
    );
    return 0;
  }

  // Helper method untuk parsing string dengan aman
  static String _parseStringSafely(dynamic value, String fieldName) {
    if (value == null) {
      print('⚠️ Warning: $fieldName is null, returning empty string');
      return '';
    }

    final result = value.toString().trim();
    if (result.isEmpty) {
      print('⚠️ Warning: $fieldName is empty after trimming');
    }

    return result;
  }

  // Helper method untuk parsing date dengan aman
  static DateTime _parseDateSafely(dynamic value, String fieldName) {
    try {
      if (value == null) {
        print('⚠️ Warning: $fieldName is null, returning current date');
        return DateTime.now();
      }

      if (value is DateTime) {
        return value;
      }

      if (value is String) {
        final trimmed = value.trim();

        // Coba parse sebagai ISO 8601
        try {
          return DateTime.parse(trimmed);
        } catch (_) {}

        // Coba format YYYY-MM-DD
        if (RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(trimmed)) {
          return DateTime.parse('${trimmed}T00:00:00');
        }

        // Coba format DD/MM/YYYY
        if (RegExp(r'^\d{1,2}/\d{1,2}/\d{4}$').hasMatch(trimmed)) {
          final parts = trimmed.split('/');
          final day = int.parse(parts[0]);
          final month = int.parse(parts[1]);
          final year = int.parse(parts[2]);
          return DateTime(year, month, day);
        }

        print('⚠️ Warning: Cannot parse $fieldName string "$value"');
        return DateTime.now();
      }

      print('⚠️ Warning: Unexpected type ${value.runtimeType} for $fieldName');
      return DateTime.now();
    } catch (e) {
      print('❌ Error parsing $fieldName: $e');
      return DateTime.now();
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'child_id': childId,
      'title': title,
      'description': description,
      'date': date.toIso8601String(),
      'location': location,
      'photo': photo,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      'child': child,
    };
  }

  String get photoUrl {
    if (photo == null || photo!.isEmpty) return '';

    // Jika sudah full URL, return langsung
    if (photo!.startsWith('http')) return photo!;

    // Jika path local, construct full URL
    String cleanPath = photo!.replaceFirst('public/', '');
    cleanPath = cleanPath.replaceFirst('storage/', '');

    return 'https://soth-ebancong.my.id/storage/$cleanPath';
  }

  String get formattedDate {
    return '${date.day}/${date.month}/${date.year}';
  }

  String get childName {
    return child?['name'] ?? 'Anak';
  }

  // Method untuk debugging
  void debugPrint() {
    print('📊 EducationalActivity Debug:');
    print('   ID: $id (type: ${id.runtimeType})');
    print('   Child ID: $childId (type: ${childId.runtimeType})');
    print('   Title: $title');
    print('   Date: $date (formatted: $formattedDate)');
    print('   Photo: $photo');
    print('   Photo URL: $photoUrl');
    print('   Child: $child');
  }
}
