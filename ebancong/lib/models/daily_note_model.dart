class DailyNoteModel {
  final int id;
  final int childId; // <-- Pastikan ini int
  final String date;
  final String? mood;
  final String? notes;
  final String? photo;
  final DateTime createdAt;
  final DateTime updatedAt;

  DailyNoteModel({
    required this.id,
    required this.childId,
    required this.date,
    this.mood,
    this.notes,
    this.photo,
    required this.createdAt,
    required this.updatedAt,
  });

  factory DailyNoteModel.fromJson(Map<String, dynamic> json) {
    return DailyNoteModel(
      id: json['id'] as int,
      childId: int.parse(json['child_id'].toString()), // <-- Konversi ke int
      date: json['date'] as String,
      mood: json['mood'] as String?,
      notes: json['notes'] as String?,
      photo: json['photo'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }
}
