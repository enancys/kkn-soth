class ParentModel {
  final int id;
  final String parentName;
  final String greetingName;
  final String profilePicture;
  final String userRole;

  ParentModel({
    required this.id,
    required this.parentName,
    required this.greetingName,
    required this.profilePicture,
    required this.userRole,
  });

  factory ParentModel.fromJson(Map<String, dynamic> json) {
    return ParentModel(
      id: json['id'],
      parentName: json['parent_name'],
      greetingName: json['greeting_name'] ?? '',
      profilePicture: json['profile_picture'] ?? '',
      userRole: json['user'] != null ? json['user']['role'] : '',
    );
  }
}
