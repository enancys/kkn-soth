class MaterialModel {
  final int id;
  final String title;
  final String? description;
  final String? content;
  final String? image;
  final String? author;
  final String? duration;

  MaterialModel({
    required this.id,
    required this.title,
    this.description,
    this.content,
    this.image,
    this.author,
    this.duration,
  });

  factory MaterialModel.fromJson(Map<String, dynamic> json) {
    return MaterialModel(
      id: json['id'],
      title: json['title'] ?? '',
      description: json['description'],
      content: json['content'],
      image: json['image'],
      author: json['author'],
      duration: json['duration'] ?? "45 Menit",
    );
  }
}
