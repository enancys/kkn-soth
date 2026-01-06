class EventModel {
  final int id;
  final String title;
  final String? description;
  final String? location;
  final String date;
  final String? startTime;
  final String? endTime;
  final String? image;

  EventModel({
    required this.id,
    required this.title,
    this.description,
    this.location,
    required this.date,
    this.startTime,
    this.endTime,
    this.image,
  });

  factory EventModel.fromJson(Map<String, dynamic> json) {
    return EventModel(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      location: json['location'],
      date: json['date'],
      startTime: json['start_time'],
      endTime: json['end_time'],
      image: json['image'],
    );
  }
}
