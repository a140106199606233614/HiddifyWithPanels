// services/domain_service.dart
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class DomainService {
  // 固定为你自己的 Xboard 面板地址（末尾不要加 /）
  static const String ossDomain = 'https://2vpp.xyz';

  static Future<String> fetchValidDomain() async {
    const String domain = ossDomain;
    if (await _checkDomainAccessibility(domain)) {
      if (kDebugMode) {
        print('Valid domain found: $domain');
      }
      return domain;
    }
    return domain;
  }

  static Future<bool> _checkDomainAccessibility(String domain) async {
    try {
      final response = await http
          .get(Uri.parse('$domain/api/v1/guest/comm/config'))
          .timeout(const Duration(seconds: 15));

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}
