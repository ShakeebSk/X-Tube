import 'dart:convert';
import 'dart:io';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

// class UploadVideoService {
//   // final backendUrl = "http://localhost:8000/auth";  // for my pc or any one pc
//   final String backendUrl =
//       "http://10.0.2.2:8000/upload/video"; //10.0.2.2 is a special alias that lets Android emulators access your PC’s localhost.
//   // final String baseUrl = "http://192.168.1.4:8000"; //If you're running the app on a physical phone Your phone and PC must be on the same Wi-Fi network, and you’ll use your PC’s IP address, e.g.:

//   final FlutterSecureStorage secureStorage = FlutterSecureStorage();

//   Future<Map<String, String>> _getCookieHeader() async {
//     // String? cookies = response.headers['set-cookie'];
//     final accessToken = await secureStorage.read(key: 'access_token');
//     final refreshToken = await secureStorage.read(key: 'refresh_token');
//     final userCognitoSub = await secureStorage.read(key: 'user_cognito_sub');

//     final headers = {'content-Type': 'application/json'};

//     if (accessToken != null) {
//       headers['Cookie'] = 'access_token=$accessToken';

//       if (refreshToken != null) {
//         headers['Cookie'] = '${headers['Cookie']};refresh_token=$refreshToken';
//         if (userCognitoSub != null) {
//           headers['Cookie'] =
//               '${headers['Cookie']};user_cognito_sub=$userCognitoSub';
//         }
//       }
//     }
//     return headers;
//   }

//   Future<Map<String, dynamic>> getPresignedUrlForThumbnail(String thumbnail_id) async {
//     final res = await http.get(
//       Uri.parse("$backendUrl/url/thumbnail?thumbnail_id=$thumbnail_id"),
//       headers: await _getCookieHeader(),
//     );

//     if (res.statusCode == 200) {
//       return jsonDecode(res.body) as Map<String, dynamic>;
//     }

//     throw jsonDecode(res.body)['detail'] ?? 'An Unexpected Error Occured';
//   }

//   Future<Map<String, dynamic>> getPresignedUrlForVideo() async {
//     final res = await http.get(
//       Uri.parse("$backendUrl/url"),
//       headers: await _getCookieHeader(),
//     );

//     if (res.statusCode == 200) {
//       return jsonDecode(res.body) as Map<String, dynamic>;
//     }

//     throw jsonDecode(res.body)['detail'] ?? 'An Unexpected Error Occured';
//   }

//   // Future<bool> uploadFileToS3({
//   //   required String presignedUrl,
//   //   required File file,
//   //   required bool isVideo,

//   // }) async {
//   //   final res = await http.put(
//   //     Uri.parse(presignedUrl),
//   //     headers: {'Content-Type':isVideo?'video/mp4':'image/jpg'},
//   //     body: file.readAsBytesSync(),
//   //   );

//   //   return res.statusCode == 200;
//   // }

//   Future<bool> uploadFileToS3({
//   required String presignedUrl,
//   required File file,
//   required bool isVideo,
// }) async {
//   try {
//     print("Uploading to S3...");
//     print("URL: $presignedUrl");
//     print("File exists: ${file.existsSync()}");
//     print("File size: ${file.lengthSync()} bytes");

//     final res = await http.put(
//       Uri.parse(presignedUrl),
//       headers: {
//         'Content-Type': isVideo ? 'video/mp4' : 'image/jpg',
//       },
//       body: await file.readAsBytes(),
//     );

//     print("Upload status: ${res.statusCode}");
//     print("Response body: ${res.body}");

//     return res.statusCode == 200;
//   } catch (e) {
//     print("Upload exception: $e");
//     return false;
//   }
// }

//   Future<bool> uploadMetadata({
//     required String title,
//     required String description,
//     required String visibility,
//     required String s3Key,

//   }) async {
//     final res = await http.post(
//       Uri.parse("$backendUrl/metadata"),
//       headers: await _getCookieHeader(),
//       body: jsonEncode(
//         {
//           'title' : title,
//           'description' : description,
//           'visibility' : visibility,
//           'video_id' : s3Key,
//           'video_s3_key' : s3Key,

//         }
//       )
//     );

//     return res.statusCode == 200;
//   }
// }

class UploadVideoService {
  final FlutterSecureStorage secureStorage = FlutterSecureStorage();
  // String backendUrl = "http://10.0.2.2:8000";
  String backendUrl = "http://10.0.2.2:8000/upload/video";

  Future<Map<String, String>> _getCookieHeader() async {
    final accessToken = await secureStorage.read(key: 'access_token');

    final headers = {'Content-Type': 'application/json'};

    if (accessToken != null) {
      headers['Cookie'] = 'access_token=$accessToken';
    }

    return headers;
  }

  Future<Map<String, dynamic>> getPresignedUrlForThumbnail(
    String thumbnailId,
  ) async {
    final res = await http.get(
      Uri.parse("$backendUrl/url/thumbnail?thumbnail_id=$thumbnailId"),
      headers: await _getCookieHeader(),
    );

    if (res.statusCode == 200) {
      return jsonDecode(res.body) as Map<String, dynamic>;
    }

    throw jsonDecode(res.body)['detail'] ?? 'Unexpected error occurred';
  }

  Future<Map<String, dynamic>> getPresignedUrlForVideo() async {
    final res = await http.get(
      Uri.parse("$backendUrl/url"),
      headers: await _getCookieHeader(),
    );

    if (res.statusCode == 200) {
      return jsonDecode(res.body) as Map<String, dynamic>;
    }

    throw jsonDecode(res.body)['detail'] ?? 'Unexpected error occurred';
  }

  Future<bool> uploadFileToS3({
    required String presignedUrl,
    required File file,
    required bool isVideo,
  }) async {
    final res = await http.put(
      Uri.parse(presignedUrl),
      headers: {
        'Content-Type': isVideo ? 'video/mp4' : 'image/jpg',
        if (!isVideo) 'x-amz-acl': 'public-read',
      },
      body: file.readAsBytesSync(),
    );

    print(res.body);

    return res.statusCode == 200;
  }

  Future<bool> uploadMetadata({
    required String title,
    required String description,
    required String visibility,
    required String s3Key,
  }) async {
    final res = await http.post(
      Uri.parse("$backendUrl/metadata"),
      headers: await _getCookieHeader(),
      body: jsonEncode({
        'title': title,
        'description': description,
        'visibility': visibility,
        'video_id': s3Key,
        'video_s3_key': s3Key,
      }),
    );

    return res.statusCode == 200;
  }
}
