// services/auth_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:hiddify/features/panel/xboard/services/http_service/domain_service.dart';

class AuthService {
  Future<Map<String, dynamic>> _postJson(
    String path,
    Map<String, dynamic> body,
  ) async {
    final domain = await DomainService.fetchValidDomain();
    final url = '$domain$path';

    final response = await http
        .post(
          Uri.parse(url),
          headers: {
            'Content-Type': 'application/json; charset=utf-8',
            'Accept': 'application/json',
          },
          body: jsonEncode(body),
        )
        .timeout(const Duration(seconds: 20));

    if (response.statusCode >= 200 && response.statusCode < 300) {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        return decoded;
      }
      return {'data': decoded};
    } else {
      throw Exception(
        'POST request to $url failed: ${response.statusCode}, ${response.body}',
      );
    }
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    return await _postJson(
      "/api/v1/passport/auth/login",
      {"email": email, "password": password},
    );
  }

  Future<Map<String, dynamic>> register(
    String email,
    String password,
    String inviteCode,
    String emailCode,
  ) async {
    return await _postJson(
      "/api/v1/passport/auth/register",
      {
        "email": email,
        "password": password,
        "invite_code": inviteCode,
        "email_code": emailCode,
      },
    );
  }

  Future<Map<String, dynamic>> sendVerificationCode(String email) async {
    return await _postJson(
      "/api/v1/passport/comm/sendEmailVerify",
      {'email': email},
    );
  }

  Future<Map<String, dynamic>> resetPassword(
    String email,
    String password,
    String emailCode,
  ) async {
    return await _postJson(
      "/api/v1/passport/auth/forget",
      {
        "email": email,
        "password": password,
        "email_code": emailCode,
      },
    );
  }
}
