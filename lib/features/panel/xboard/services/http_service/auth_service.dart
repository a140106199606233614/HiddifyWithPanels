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
    // 确保域名拼接正确，避免出现双斜杠
    final url = Uri.parse('$domain$path');

    final response = await http
        .post(
          url,
          headers: {
            'Content-Type': 'application/json',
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
      // 抛出包含服务器返回信息的异常，方便调试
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
  ) async {
    // 注意：这里移除了 email_code 参数，以适配不需要验证码的面板
    return await _postJson(
      "/api/v1/passport/auth/register",
      {
        "email": email,
        "password": password,
        "invite_code": inviteCode,
      },
    );
  }

  // 如果面板确实不需要发送验证码，这个方法可以保留但不被调用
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
