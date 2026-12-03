// import 'dart:convert';

// import 'package:flutter_secure_storage/flutter_secure_storage.dart';
// import 'package:http/http.dart' as http;

// class AuthService {
//   // final backendUrl = "http://localhost:8000/auth";  // for my pc or any one pc
//   final String backendUrl =
//       "http://10.0.2.2:8000/auth"; //10.0.2.2 is a special alias that lets Android emulators access your PC’s localhost.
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

//   Future<void> _storeCookies(http.Response response) async {
//     String? cookies = response.headers['set-cookie'];

//     if (cookies != null) {
//       final accessTokenMatch = RegExp(
//         r'access_token=([^;]+)',
//       ).firstMatch(cookies);
//       // print(accessTokenMatch);
//       if (accessTokenMatch != null) {
//         // print(cookies);
//         // print('Access Token: ');
//         // print(accessTokenMatch.group(1));
//         await secureStorage.write(
//           key: 'access_token',
//           value: accessTokenMatch.group(1),
//         );
//       }

//       final refreshTokenMatch = RegExp(
//         r'refresh_token=([^;]+)',
//       ).firstMatch(cookies);
//       // print(accessTokenMatch);
//       if (refreshTokenMatch != null) {
//         // print(cookies);
//         // print('Refresh Token: ');
//         // print(refreshTokenMatch.group(1));
//         await secureStorage.write(
//           key: 'refresh_token',
//           value: refreshTokenMatch.group(1),
//         );
//       }
//     }
//   }

//   Future<String> signUpUser({
//     required String name,
//     required String email,
//     required String password,
//   }) async {
//     final res = await http.post(
//       Uri.parse("$backendUrl/signup"),
//       headers: {'Content-Type': 'application/json'},
//       body: jsonEncode({"name": name, "email": email, "password": password}),
//     );
//     if (res.statusCode != 200) {
//       print(res.body);
//       throw jsonDecode(res.body)['detail'] ?? 'An Error Occured';
//     }
//     return jsonDecode(res.body)['message'] ??
//         'Signup successful, please verify your email';
//   }

//   Future<String> confirmSignUpUser({
//     required String email,
//     required String otp,
//   }) async {
//     final res = await http.post(
//       Uri.parse("$backendUrl/confirm-signup"),
//       headers: {'Content-Type': 'application/json'},
//       body: jsonEncode({"email": email, "otp": otp}),
//     );
//     if (res.statusCode != 200) {
//       print(res.body);
//       throw jsonDecode(res.body)['detail'] ?? 'An Error Occured';
//     }
//     print(res.headers);
//     return jsonDecode(res.body)['message'] ?? 'OTP Confirmed , Login';
//   }

//   Future<String> resendOtp({required String email}) async {
//     final res = await http.post(
//       Uri.parse("$backendUrl/resend-otp"),
//       headers: {'Content-Type': 'application/json'},
//       body: jsonEncode({"email": email}),
//     );
//     if (res.statusCode != 200) {
//       print(res.body);
//       throw jsonDecode(res.body)['detail'] ?? 'An Error Occured';
//     }
//     return jsonDecode(res.body)['message'] ?? 'OTP resent successfully!';
//   }

//   Future<String> loginUser({
//     required String email,
//     required String password,
//   }) async {
//     final res = await http.post(
//       Uri.parse("$backendUrl/login"),
//       headers: {'Content-Type': 'application/json'},
//       body: jsonEncode({"email": email, "password": password}),
//     );
//     if (res.statusCode != 200) {
//       print(res.body);
//       throw jsonDecode(res.body)['detail'] ?? 'An Error Occured';
//     }

//     print(res.headers);

//     await _storeCookies(res);
//     isAuthenticated();
//     return jsonDecode(res.body)['message'] ?? 'Login successful';
//   }

//   Future<String> refreshToken() async {
//     final cookieHeader = await _getCookieHeader();
//     final res = await http.post(
//       Uri.parse("$backendUrl/refresh"),
//       headers: cookieHeader,
//     );
//     if (res.statusCode != 200) {
//       print(res.body);
//       throw jsonDecode(res.body)['detail'] ?? 'An Error Occured';
//     }

//     print(res.headers);
//     // print(jsonDecode(res.body));

//     await _storeCookies(res);
//     return jsonDecode(res.body)['message'] ?? 'Login successful';
//   }

//   // my function

//   // Future<bool> isAuthenticated({int count = 0}) async {
//   //   if (count > 1) {
//   //     return false;
//   //   }
//   //   final cookieHeader = await _getCookieHeader();
//   //   final res = await http.get(
//   //     Uri.parse("$backendUrl/me"),
//   //     headers: cookieHeader,
//   //   );

//   //   // print(res.headers);
//   //   print(jsonDecode(res.body)['user']);

//   //   // await secureStorage.write(
//   //   //   key: 'user_cognito_sub',
//   //   //   value: jsonDecode(res.body)['user']['sub'],
//   //   // );

//   //   if (res.statusCode!=200) {
//   //     await refreshToken();
//   //     isAuthenticated(count: count + 1);
//   //   }else{
//   //     await secureStorage.write(
//   //     key: 'user_cognito_sub',
//   //     value: jsonDecode(res.body)['user']['sub'],
//   //   );
//   //   }

//   //   return res.statusCode == 200;
//   // }

//   // // Chat gpt based function
//   // Future<bool> isAuthenticated({int count = 0}) async {
//   //   if (count > 1) {
//   //     return false;
//   //   }

//   //   final cookieHeader = await _getCookieHeader();
//   //   final res = await http.get(
//   //     Uri.parse("$backendUrl/me"),
//   //     headers: cookieHeader,
//   //   );

//   //   final data = jsonDecode(res.body);
//   //   print("Auth check response: $data");

//   //   if (res.statusCode == 200 && data is Map && data.containsKey('user')) {
//   //     final user = data['user'];
//   //     print(user);

//   //     await secureStorage.write(key: 'user_cognito_sub', value: user['sub']);

//   //     return true;
//   //   } else {
//   //     // if not authenticated, try refreshing token once
//   //     if (res.statusCode != 200) {
//   //       await refreshToken();
//   //       return await isAuthenticated(count: count + 1);
//   //     }
//   //     return false;
//   //   }
//   // }

//   // Future<bool> isAuthenticated({int count = 0}) async {
//   //   if (count > 1) return false;

//   //   final accessToken = await secureStorage.read(key: 'access_token');
//   //   final refreshTokenVal = await secureStorage.read(key: 'refresh_token');
//   //   final userSub = await secureStorage.read(key: 'user_cognito_sub');

//   //   // 🧠 If no tokens exist, don’t call backend at all
//   //   if (accessToken == null || refreshTokenVal == null || userSub == null) {
//   //     print("⚠️ No tokens found. User not authenticated.");
//   //     return false;
//   //   }

//   //   final cookieHeader = await _getCookieHeader();
//   //   final res = await http.get(
//   //     Uri.parse("$backendUrl/me"),
//   //     headers: cookieHeader,
//   //   );

//   //   print(jsonDecode(res.body));

//   //   if (res.statusCode != 200) {
//   //     try {
//   //       await this.refreshToken(); // 👈 explicitly call the class method
//   //       return await isAuthenticated(count: count + 1);
//   //     } catch (e) {
//   //       print("❌ Refresh failed: $e");
//   //       await secureStorage.deleteAll();
//   //       return false;
//   //     }
//   //   } else {
//   //     await secureStorage.write(
//   //       key: 'user_cognito_sub',
//   //       value: jsonDecode(res.body)['user']['sub'],
//   //     );
//   //     return true;
//   //   }
//   // }

//   Future<bool> isAuthenticated({int count = 0}) async {
//   if (count > 1) return false;

//   final accessToken = await secureStorage.read(key: 'access_token');
//   final refreshTokenVal = await secureStorage.read(key: 'refresh_token');
//   final userSub = await secureStorage.read(key: 'user_cognito_sub');

//   // No tokens at all
//   if (accessToken == null || refreshTokenVal == null || userSub == null) {
//     print("⚠️ No tokens found. User not authenticated.");
//     return false;
//   }

//   final cookieHeader = await _getCookieHeader();
//   final res = await http.get(
//     Uri.parse("$backendUrl/me"),
//     headers: cookieHeader,
//   );

//   if (res.statusCode == 200) {
//     final user = jsonDecode(res.body)['user'];
//     await secureStorage.write(key: 'user_cognito_sub', value: user['sub']);
//     return true;
//   } else {
//     try {
//       print("🔁 Trying to refresh token...");
//       await refreshToken();
//       return await isAuthenticated(count: count + 1);
//     } catch (e) {
//       // Handle refresh token expiry explicitly
//       if (e.toString().contains("Refresh Token") ||
//           e.toString().contains("expired")) {
//         print("❌ Refresh token expired. Clearing storage...");
//         await secureStorage.deleteAll();
//         return false;
//       }
//       print("❌ Auth check failed: $e");
//       return false;
//     }
//   }
// }

// }


import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class AuthService {
  // final backendUrl = "http://35.23.52.233:8000/auth";
  // http://10.0.2.2:8000/auth
  final backendUrl = "http://10.0.2.2:8000/auth";
  final FlutterSecureStorage secureStorage = FlutterSecureStorage();

  Future<Map<String, String>> _getCookieHeader() async {
    final accessToken = await secureStorage.read(key: 'access_token');
    final refreshToken = await secureStorage.read(key: 'refresh_token');
    final userCognitoSub = await secureStorage.read(key: 'user_cognito_sub');

    final headers = {'Content-Type': 'application/json'};

    if (accessToken != null) {
      headers['Cookie'] = 'access_token=$accessToken';

      if (refreshToken != null) {
        headers['Cookie'] = '${headers['Cookie']};refresh_token=$refreshToken';
        if (userCognitoSub != null) {
          headers['Cookie'] =
              '${headers['Cookie']};user_cognito_sub=$userCognitoSub';
        }
      }
    }

    return headers;
  }

  Future<void> _storeCookies(http.Response response) async {
    String? cookies = response.headers['set-cookie'];

    if (cookies != null) {
      final accessTokenMatch = RegExp(
        r'access_token=([^;]+)',
      ).firstMatch(cookies);

      if (accessTokenMatch != null) {
        await secureStorage.write(
          key: 'access_token',
          value: accessTokenMatch.group(1),
        );
      }

      final refreshTokenMatch = RegExp(
        r'refresh_token=([^;]+)',
      ).firstMatch(cookies);

      if (refreshTokenMatch != null) {
        await secureStorage.write(
          key: 'refresh_token',
          value: refreshTokenMatch.group(1),
        );
      }
    }
  }
    Future<String> resendOtp({required String email}) async {
    final res = await http.post(
      Uri.parse("$backendUrl/resend-otp"),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({"email": email}),
    );
    if (res.statusCode != 200) {
      print(res.body);
      throw jsonDecode(res.body)['detail'] ?? 'An Error Occured';
    }
    return jsonDecode(res.body)['message'] ?? 'OTP resent successfully!';
  }

  Future<String> signUpUser({
    required String name,
    required String password,
    required String email,
  }) async {
    final res = await http.post(
      Uri.parse("$backendUrl/signup"),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({"name": name, "email": email, "password": password}),
    );

    if (res.statusCode != 200) {
      print(res.body);
      throw jsonDecode(res.body)['detail'] ?? 'An error occurred!';
    }

    print(res.headers);

    return jsonDecode(res.body)['message'] ??
        'Signup successful, please verify your email';
  }

  Future<String> confirmSignUpUser({
    required String email,
    required String otp,
  }) async {
    final res = await http.post(
      Uri.parse("$backendUrl/confirm-signup"),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({"email": email, "otp": otp}),
    );

    if (res.statusCode != 200) {
      print(res.body);
      throw jsonDecode(res.body)['detail'] ?? 'An error occurred!';
    }

    return jsonDecode(res.body)['message'] ?? 'OTP Confirmed, LOGIN!';
  }

  Future<String> loginUser({
    required String password,
    required String email,
  }) async {
    final res = await http.post(
      Uri.parse("$backendUrl/login"),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({"email": email, "password": password}),
    );

    if (res.statusCode != 200) {
      print(res.body);
      throw jsonDecode(res.body)['detail'] ?? 'An error occurred!';
    }
    await _storeCookies(res);
    isAuthenticated();

    return jsonDecode(res.body)['message'] ?? 'Login successful';
  }

  Future<String> refreshToken() async {
    final cookieHeaders = await _getCookieHeader();

    final res = await http.post(
      Uri.parse("$backendUrl/refresh"),
      headers: cookieHeaders,
    );

    if (res.statusCode != 200) {
      throw jsonDecode(res.body)['detail'] ?? 'An error occurred!';
    }
    await _storeCookies(res);

    return jsonDecode(res.body)['message'] ?? 'Login successful';
  }

  Future<bool> isAuthenticated({int count = 0}) async {
    if (count > 1) {
      return false;
    }
    final cookieHeaders = await _getCookieHeader();

    final res = await http.get(
      Uri.parse("$backendUrl/me"),
      headers: cookieHeaders,
    );
    if (res.statusCode != 200) {
      await refreshToken();
      isAuthenticated(count: count + 1);
    } else {
      await secureStorage.write(
        key: 'user_cognito_sub',
        value: jsonDecode(res.body)['user']['sub'],
      );
    }
    return res.statusCode == 200;
  }
  Future<void> logout() async {
  try {
    // Optional: If you plan to add a backend logout endpoint, call it here.
    // final cookieHeaders = await _getCookieHeader();
    // await http.post(Uri.parse("$backendUrl/logout"), headers: cookieHeaders);

    // Delete stored tokens from secure storage
    await secureStorage.delete(key: 'access_token');
    await secureStorage.delete(key: 'refresh_token');
    await secureStorage.delete(key: 'user_cognito_sub');

    print("User logged out successfully!");
  } catch (e) {
    print("Error while logging out: $e");
    rethrow;
  }
}
}