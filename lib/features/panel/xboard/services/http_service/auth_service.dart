// services/auth_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:hiddify/features/panel/xboard/services/http_service/domain_service.dart';

class AuthService {
  Future<Map<String, dynamic>> _postJson(
    String path,
    Map<String, dynamic> body,
  ) async {
    final domain = (await DomainService.fetchValidDomain()).trim();
    final normalizedDomain = domain.endsWith('/')
        ? domain.substring(0, domain.length - 1)
        : domain;
    var url = Uri.parse('$normalizedDomain$path');

    Future<http.Response> sendPost(Uri target) async {
      final request = http.Request('POST', target)
        ..headers.addAll({
          'Content-Type': 'application/json; charset=utf-8',
          'Accept': 'application/json',
        })
        ..body = jsonEncode(body)
        ..followRedirects = false;
      final streamed =
          await request.send().timeout(const Duration(seconds: 20));
      return http.Response.fromStream(streamed);
    }

    var response = await sendPost(url);

    int redirectCount = 0;
    while ([301, 302, 303, 307, 308].contains(response.statusCode) &&
        response.headers['location'] != null &&
        redirectCount < 3) {
      redirectCount++;
      final location = response.headers['location']!;
      url = Uri.parse(location).isAbsolute
          ? Uri.parse(location)
          : url.resolve(location);
      response = await sendPost(url);
    }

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
      {"email": email.trim(), "password": password.trim()},
    );
  }

  Future<Map<String, dynamic>> register(
    String email,
    String password,
    String inviteCode,
  ) async {
    final payload = <String, dynamic>{
      "email": email.trim(),
      "password": password.trim(),
    };
    if (inviteCode.trim().isNotEmpty) {
      payload["invite_code"] = inviteCode.trim();
    }
    return await _postJson("/api/v1/passport/auth/register", payload);
  }

  Future<Map<String, dynamic>> sendVerificationCode(String email) async {
    return await _postJson(
      "/api/v1/passport/comm/sendEmailVerify",
      {'email': email.trim()},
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
        "email": email.trim(),
        "password": password.trim(),
        "email_code": emailCode.trim(),
      },
    );
  }
}
