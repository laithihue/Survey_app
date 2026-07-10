import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:nylo_framework/nylo_framework.dart';

import '../../../resources/pages/navigation_hubs/base/base_navigation_hub.dart';
import '../../models/body_params/login_.dart';
import '../../networking/auth_api_service.dart';
import '/app/controllers/controller.dart';
import 'package:flutter/widgets.dart';

class LoginController extends Controller {
  final TextEditingController usernameController = TextEditingController(
    text: "",
  );
  final TextEditingController passwordController = TextEditingController(
    text: "",
  );
  bool rememberMe = false;
  final secureStorage = const FlutterSecureStorage();

  @override
  construct(BuildContext context) async {
    super.construct(context);
    //await autoFill();
  }

  Future<void> handleLogin() async {
    String username = usernameController.text.trim();
    String password = passwordController.text;

    if (username.isEmpty || password.isEmpty) {
      showToastDanger(
        description: "Vui lòng nhập đầy đủ tài khoản và mật khẩu",
      );
      return;
    }

    try {
      LoginRequest loginRequest = LoginRequest(
        username: username,
        password: password,
      );

      AuthApiService authService = AuthApiService();
      Map<String, dynamic>? tokenData = await authService.login(loginRequest);
      //lockRelease();
      if (tokenData != null && tokenData["access_token"] != null) {
        String accessToken = tokenData['access_token'];
        //await NyStorage.save('auth_data', tokenData);
        await Auth.authenticate(data: {"token": accessToken});
        if (rememberMe) {
          await NyStorage.save('remember_user', username);
          await secureStorage.write(key: "remember_pass", value: password);
        } else {
          await NyStorage.delete('remember_user');
          await secureStorage.delete(key: "remember_pass");
        }
        await Auth.set((data) {
          data['token'] = accessToken;
          return data;
        });

        routeToAuthenticatedRoute(
          navigationType: NavigationType.pushAndForgetAll,
        );
      } else {
        showToastDanger(
          description: tokenData?["message"] ?? "Đăng nhập thất bại",
        );
      }
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        showToastDanger(description: "Email hoặc mật khẩu không đúng");
      } else {
        // Các lỗi mạng khác (Mất mạng, Server sập 500, v.v.)
        showToastDanger(description: "Lỗi kết nối mạng");
      }
    } catch (e) {
      // 2. Bắt các lỗi logic, null pointer hoặc lỗi không xác định khác
      showToastDanger(description: "Đã có lỗi xảy ra. Vui lòng thử lại.");
    }
  }

  Future<void> handleLogout() async {
    //await NyStorage.delete('access_token');
    await Auth.logout();
    routeTo('/login', navigationType: NavigationType.pushAndRemoveUntil);
  }
}
