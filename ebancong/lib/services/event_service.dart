import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/event_model.dart';

class EventService {
  final String baseUrl = "https://soth-ebancong.my.id/api";

  /// Ambil semua event
  Future<List<EventModel>> getAllEvents() async {
    final response = await http.get(Uri.parse("$baseUrl/events"));

    if (response.statusCode == 200) {
      final body = json.decode(response.body);
      List data = body['data'];

      return data.map((e) => EventModel.fromJson(e)).toList();
    } else {
      throw Exception("Failed to load all events");
    }
  }

  /// Ambil upcoming event dalam 7 hari ke depan
  Future<List<EventModel>> getUpcomingEvents() async {
    final response = await http.get(Uri.parse("$baseUrl/events/upcoming"));

    if (response.statusCode == 200) {
      final body = json.decode(response.body);
      List data = body['data'];

      return data.map((e) => EventModel.fromJson(e)).toList();
    } else {
      throw Exception("Failed to load upcoming events");
    }
  }
}
