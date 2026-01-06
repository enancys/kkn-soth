class Child {
  final int id;
  final String name;
  final int? age;
  final String? className;
  final String? profilePicture;
  final List<dynamic> tasks;
  final List<dynamic> dailyCheckins;

  Child({
    required this.id,
    required this.name,
    this.age,
    this.className,
    this.profilePicture,
    required this.tasks,
    required this.dailyCheckins,
  });

  factory Child.fromJson(Map<String, dynamic> json) {
    return Child(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id'].toString()) ?? 0,
      name: json['name'] ?? 'Unknown',
      age: json['age'] != null
          ? (json['age'] is int
                ? json['age']
                : int.tryParse(json['age'].toString()))
          : null,
      className: json['class'],
      profilePicture: json['profile_picture'],
      tasks: json['tasks'] ?? [],
      dailyCheckins: json['daily_checkins'] ?? [],
    );
  }
}
