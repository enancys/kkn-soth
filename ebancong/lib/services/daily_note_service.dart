import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/daily_note_model.dart';

class DailyNoteService {
  final String baseUrl = "https://soth-ebancong.my.id/api";

  Future<List<DailyNoteModel>> getNotesByChild(int childId) async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/daily_notes/$childId"),
        headers: {
          'Accept': 'application/json',
        },
      );

      print('Response Status: ${response.statusCode}');
      print('Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final body = json.decode(response.body);
        
        // Cek struktur respons
        if (body['success'] == true && body['data'] is List) {
          List data = body['data'];
          
          // Debug: print data sebelum parsing
          print('Data length: ${data.length}');
          if (data.isNotEmpty) {
            print('First item: ${data[0]}');
          }
          
          return data.map((e) => DailyNoteModel.fromJson(e)).toList();
        } else {
          throw Exception("Invalid API response structure");
        }
      } else {
        throw Exception(
          "Failed to load daily notes. Status: ${response.statusCode}"
        );
      }
    } catch (e) {
      print('Error in getNotesByChild: $e');
      print('Stack trace: ${e.toString()}');
      rethrow;
    }
  }

  // ... kode createDailyNote tetap sama
  Future<bool> createDailyNote({
    required int childId,
    required String date,
    String? mood,
    String? notes,
    String? photoPath,
  }) async {
    var request = http.MultipartRequest(
      "POST",
      Uri.parse("$baseUrl/daily_notes"),
    );

    request.fields['child_id'] = childId.toString();
    request.fields['date'] = date;

    if (mood != null) request.fields['mood'] = mood;
    if (notes != null) request.fields['notes'] = notes;

    if (photoPath != null) {
      request.files.add(await http.MultipartFile.fromPath('photo', photoPath));
    }

    final response = await request.send();

    return response.statusCode == 201;
  }
}
