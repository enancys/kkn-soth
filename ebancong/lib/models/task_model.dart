class TaskModel {
  final int id;
  final int childId;
  final String title;
  final String? description;
  final String? type;
  final String? deadline;
  final bool isCompleted;
  final String? completionDate;
  final Map<String, dynamic>? child;

  TaskModel({
    required this.id,
    required this.childId,
    required this.title,
    this.description,
    this.type,
    this.deadline,
    required this.isCompleted,
    this.completionDate,
    this.child,
  });

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    // Debug: print seluruh JSON untuk melihat struktur
    print('📋 Parsing Task JSON: $json');

    return TaskModel(
      id: _parseInt(json['id']),
      childId: _parseInt(json['child_id']),
      title: _parseString(json['title']),
      description: _parseNullableString(json['description']),
      type: _parseNullableString(json['type']),
      deadline: _parseNullableString(json['deadline']),
      isCompleted: _parseBool(json['is_completed']),
      completionDate: _parseNullableString(json['completion_date']),
      child: json['child'] as Map<String, dynamic>?,
    );
  }

  // Helper methods untuk parsing yang aman
  static int _parseInt(dynamic value) {
    print('🔄 Parsing int from: $value (type: ${value.runtimeType})');

    if (value == null) return 0;
    if (value is int) return value;
    if (value is String) {
      final parsed = int.tryParse(value);
      return parsed ?? 0;
    }
    if (value is double) return value.toInt();
    return 0;
  }

  static String _parseString(dynamic value) {
    if (value == null) return '';
    return value.toString();
  }

  static String? _parseNullableString(dynamic value) {
    if (value == null) return null;
    final str = value.toString();
    return str.isEmpty ? null : str;
  }

  static bool _parseBool(dynamic value) {
    if (value == null) return false;
    if (value is bool) return value;
    if (value is int) return value == 1;
    if (value is String) {
      return value.toLowerCase() == 'true' || value == '1';
    }
    return false;
  }

  // Method untuk debug
  Map<String, dynamic> toDebugMap() {
    return {
      'id': id,
      'childId': childId,
      'title': title,
      'description': description,
      'type': type,
      'deadline': deadline,
      'isCompleted': isCompleted,
      'completionDate': completionDate,
      'hasChild': child != null,
    };
  }
}
