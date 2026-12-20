// viewmodels/login_viewmodel.dart
import 'package:flutter/material.dart';
import 'package:hiddify/features/panel/xboard/services/auth_provider.dart';
import 'package:hiddify/features/panel/xboard/services/http_service/auth_service.dart';
import 'package:hiddify/features/panel/xboard/services/subscription.dart';
import 'package:hiddify/features/panel/xboard/utils/storage/token_storage.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LoginViewModel extends ChangeNotifier {
  final AuthService _authService;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isRememberMe = false;
  bool get isRememberMe => _isRememberMe;

  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  LoginViewModel({required AuthService authService})
      : _authService = authService {
    _loadSavedCredentials();
  }

  Future<void> _loadSavedCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    usernameController.text = prefs.getString('saved_username') ?? '';
    passwordController.text = prefs.getString('saved_password') ?? '';
    _isRememberMe = prefs.getBool('is_remember_me') ?? false;
    notifyListeners();
  }

  Future<void> _saveCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    if (_isRememberMe) {
      await prefs.setString('saved_username', usernameController.text.trim());
      await prefs.setString('saved_password', passwordController.text.trim());
    } else {
      await prefs.remove('saved_username');
      await prefs.remove('saved_password');
    }
    await prefs.setBool('is_remember_me', _isRememberMe);
  }

  void toggleRememberMe(bool value) {
    _isRememberMe = value;
    notifyListeners();
  }

  Future<void> login(
    String email,
    String password,
    BuildContext context,
    WidgetRef ref,
  ) async {
    final actualEmail = email.trim().isNotEmpty
        ? email.trim()
        : usernameController.text.trim();
    final actualPassword = password.trim().isNotEmpty
        ? password.trim()
        : passwordController.text.trim();

    if (actualEmail.isEmpty || actualPassword.isEmpty) {
      throw Exception("请输入邮箱和密码");
    }

    _isLoading = true;
    notifyListeners();

    try {
      final result = await _authService.login(actualEmail, actualPassword);

      String? authData;
      String? token;

      void findAuthData(dynamic json) {
        if (json is Map<String, dynamic>) {
          json.forEach((key, value) {
            if (key == 'auth_data' && value is String && value.isNotEmpty) {
              authData = value;
            }
            if (key == 'token' && value is String && value.isNotEmpty) {
              token = value;
            }
            if (value is Map<String, dynamic> || value is List) {
              findAuthData(value);
            }
          });
        } else if (json is List) {
          for (final item in json) {
            findAuthData(item);
          }
        }
      }

      findAuthData(result);

      if (authData != null && token != null) {
        await storeToken(authData!);
        await _saveCredentials();
        await Subscription.updateSubscription(context, ref);
        ref.read(authProvider.notifier).state = true;
      } else {
        throw Exception("登录响应异常: $result");
      }
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
