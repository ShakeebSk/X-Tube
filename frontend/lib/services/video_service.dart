import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

// class VideoService {
//   final FlutterSecureStorage secureStorage = FlutterSecureStorage();

//   // String backendUrl = "http://10.0.2.2:8000";
//   String backendUrl = "http://10.0.2.2:8000/videos";

//   Future<Map<String, String>> _getCookieHeader() async {
//     final accessToken = await secureStorage.read(key: 'access_token');

//     final headers = {'Content-Type': 'application/json'};

//     if (accessToken != null) {
//       headers['Cookie'] = 'access_token=$accessToken';
//     }
//     Future<List<Map<String, dynamic>>> getVideos() async {
//       try {
//         final res = await http.get(
//           Uri.parse("$backendUrl/all"),
//           headers: await _getCookieHeader(),
//         );

//         if (res.statusCode!=200){
//           throw jsonDecode(res.body)['detail'] ?? 'Error Fetching Videos!';
//         }
//         return jsonDecode(res.body) as List<Map<String,dynamic>>;
//       } catch (e) {
//         e.toString();
//       }
//     }
//   }
// }

class VideoService {
  final FlutterSecureStorage secureStorage = FlutterSecureStorage();
  String backendUrl = "http://10.0.2.2:8000/videos";

  Future<Map<String, String>> _getCookieHeader() async {
    final accessToken = await secureStorage.read(key: 'access_token');

    final headers = {'Content-Type': 'application/json'};

    if (accessToken != null) {
      headers['Cookie'] = 'access_token=$accessToken';
    }

    return headers;
  }

  Future<List<Map<String, dynamic>>> getVideos() async {
    try {
      final res = await http.get(
        Uri.parse("$backendUrl/all"),
        headers: await _getCookieHeader(),
      );

      if (res.statusCode != 200) {
        throw jsonDecode(res.body)['detail'] ?? 'Error fetching videos!';
      }

      // print(jsonDecode(res.body)[0]['videos_s3_key']);
      // return jsonDecode(res.body);

      return List<Map<String, dynamic>>.from(jsonDecode(res.body));
    } catch (e) {
      throw e.toString();
    }
  }
}
