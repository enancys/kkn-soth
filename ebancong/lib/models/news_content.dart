// lib/models/news_content.dart
class NewsContent {
  final String type;
  final String value;

  NewsContent({required this.type, required this.value});

  factory NewsContent.fromJson(Map<String, dynamic> json) {
    return NewsContent(
      type: json['type'] ?? 'text',
      value: json['value'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'type': type, 'value': value};
  }
}
