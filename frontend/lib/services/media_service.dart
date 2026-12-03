import 'dart:convert';
import 'dart:io';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class MediaService {
  final FlutterSecureStorage secureStorage = FlutterSecureStorage();
  String backendUrl = "http://10.0.2.2:8000/videos";

  Future<Map<String, String>> _getCookieHeader() async {
    final accessToken = await secureStorage.read(key: 'access_token');
    final headers = {'Content-Type': 'application/json'};
    if (accessToken != null) headers['Cookie'] = 'access_token=$accessToken';
    return headers;
  }

  Future<List<Map<String, dynamic>>> getVideos() async {
    final res = await http.get(Uri.parse("$backendUrl/all"), headers: await _getCookieHeader());
    if (res.statusCode != 200) throw jsonDecode(res.body)['detail'] ?? 'Error fetching videos!';
    return List<Map<String, dynamic>>.from(jsonDecode(res.body));
  }

  Future<List<Map<String, dynamic>>> getUserVideos() async {
    final res = await http.get(Uri.parse("$backendUrl/user/me"), headers: await _getCookieHeader());
    if (res.statusCode != 200) throw jsonDecode(res.body)['detail'] ?? 'Error fetching user videos!';
    return List<Map<String, dynamic>>.from(jsonDecode(res.body));
  }

  Future<bool> likeVideo(String videoId, bool isLike) async {
    final res = await http.post(Uri.parse("$backendUrl/$videoId/like"),
        headers: await _getCookieHeader(),
        body: jsonEncode({'is_like': isLike}));
    return res.statusCode == 200;
  }

  Future<List<Map<String, dynamic>>> getComments(String videoId) async {
    final res = await http.get(Uri.parse("$backendUrl/$videoId/comment"), headers: await _getCookieHeader());
    if (res.statusCode != 200) throw 'Error loading comments';
    return List<Map<String, dynamic>>.from(jsonDecode(res.body));
  }

  Future<bool> postComment(String videoId, String text) async {
    final res = await http.post(Uri.parse("$backendUrl/$videoId/comment"),
        headers: await _getCookieHeader(),
        body: jsonEncode({'text': text}));
    return res.statusCode == 200;
  }

  Future<bool> subscribeChannel(String channelId) async {
    final res = await http.post(Uri.parse("$backendUrl/$channelId/subscribe"), headers: await _getCookieHeader());
    return res.statusCode == 200;
  }

  Future<bool> isSubscribed(String channelId) async {
    final res = await http.get(Uri.parse("$backendUrl/$channelId/subscribed"), headers: await _getCookieHeader());
    if (res.statusCode != 200) return false;
    return jsonDecode(res.body)['subscribed'] == true;
  }

  Future<bool> recordDownload(String videoId) async {
    final res = await http.post(Uri.parse("$backendUrl/$videoId/download"), headers: await _getCookieHeader());
    return res.statusCode == 200;
  }

  Future<Map<String, int>> getSummary(String videoId) async {
    final res = await http.get(Uri.parse("$backendUrl/$videoId/summary"), headers: await _getCookieHeader());
    if (res.statusCode != 200) throw 'Error fetching summary';
    final data = jsonDecode(res.body);
    return {
      'likes': data['likes'] ?? 0,
      'dislikes': data['dislikes'] ?? 0,
      'comments': data['comments'] ?? 0,
      'downloads': data['downloads'] ?? 0,
    };
  }

  Future<bool> deleteVideo(String videoId) async {
    final res = await http.delete(Uri.parse("$backendUrl/$videoId"), headers: await _getCookieHeader());
    return res.statusCode == 200;
  }
}
