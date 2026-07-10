import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:nylo_framework/nylo_framework.dart';

import '../../../app/controllers/auth/login_controller.dart';

class LoginPage extends NyStatefulWidget<LoginController> {
  static RouteView path = ("/login", (_) => LoginPage());

  LoginPage({super.key}) : super(child: () => _LoginPageState());
}

class _LoginPageState extends NyPage<LoginPage> {
  /// [LoginController] controller
  LoginController get controller => widget.controller;
  final _formKey = GlobalKey<FormState>();
  // final TextEditingController _usernameController = TextEditingController();
  // final TextEditingController _passwordController = TextEditingController();
  bool _rememberMe = false;
  final _secureStorage = const FlutterSecureStorage();
  bool _obscurePassword = true;

  @override
  get init => () async {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final String? savedUser = await NyStorage.read<String>('remember_user');
      final String? savedPass = await _secureStorage.read(key: 'remember_pass');

      // Nếu tồn tại dữ liệu cũ, tiến hành điền vào form
      if (savedUser != null && savedPass != null) {
        if (mounted) {
          setState(() {
            controller.usernameController.text = savedUser;
            controller.passwordController.text = savedPass;
            _rememberMe = true;
            controller.rememberMe =
                true; // Tự động tích chọn luôn cho người dùng
          });
        }
      }
    });
  };

  // @override
  // void dispose() {
  //   widget.controller.usernameController.dispose();
  //   widget.controller.passwordController.dispose();
  //   super.dispose();
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        // Đổ màu Gradient nền từ Xanh dương sang Xanh ngọc
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF3B82F6), Color(0xFF10B981)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 30),
              _buildHeader(), // 1. Phần Logo và tên ứng dụng
              const SizedBox(height: 40),
              Expanded(
                child: _buildFormCard(),
              ), // 2. Khung trắng chứa toàn bộ Form
            ],
          ),
        ),
      ),
    );
  }

  // 1. Hàm tạo Header (Logo + Brand Name)
  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.shield, color: Colors.white, size: 32),
        const SizedBox(width: 8),
        Text(
          "VSurvey",
          style: TextStyle(
            fontFamily: 'Arial',
            fontWeight: FontWeight.bold,
            fontSize: 26,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  // 2. Hàm tạo Khung trắng Form Đăng nhập
  Widget _buildFormCard() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(
                "Login",
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
            ),
            const SizedBox(height: 8),
            //_buildSignUpLink(), // Link chuyển sang Đăng ký
            const SizedBox(height: 32),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  _buildUserField(), // Ô nhập Username
                  const SizedBox(height: 20),
                  _buildPasswordField(), // Ô nhập Password (Dùng InputField)
                ],
              ),
            ),
            const SizedBox(height: 16),
            _buildOptionsRow(), // Ghi nhớ mật khẩu & Quên mật khẩu
            const SizedBox(height: 24),
            _buildLoginButton(), // Nút đăng nhập chính
            const SizedBox(height: 24),
            //_buildDivider(), // Đường kẻ ngang "Or"
            //const SizedBox(height: 24),
            //_buildSocialButtons(), // Các nút MXH Google, Facebook
          ],
        ),
      ),
    );
  }

  // 3. Hàm tạo Link Đăng ký
  // Widget _buildSignUpLink() {
  //   return Row(
  //     mainAxisAlignment: MainAxisAlignment.center,
  //     children: [
  //       const Text(
  //         "Don’t have an account? ",
  //         style: TextStyle(color: Colors.grey),
  //       ),
  //       GestureDetector(
  //         onTap: () => {},
  //         child: const Text(
  //           "Sign Up",
  //           style: TextStyle(
  //             fontWeight: FontWeight.bold,
  //             color: Color(0xFF3B82F6),
  //           ),
  //         ),
  //       ),
  //     ],
  //   );
  // }

  // 4. Hàm tạo ô nhập Usernamw
  Widget _buildUserField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Username",
          style: TextStyle(fontSize: 14, color: Colors.grey[700]),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller.usernameController,
          decoration: InputDecoration(
            //labelText: "Username",
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.person),
          ),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Vui lòng nhập username';
            }
            return null;
          },
        ),
        // InputField(
        //   controller: widget.controller.usernameController,
        //   textInputAction: TextInputAction.next,
        //   autofillHints: null,
        //   //keyboardType: TextInputType.emailAddress,
        // ),
      ],
    );
  }

  // 5. Hàm tạo ô nhập Mật khẩu (Sử dụng tính năng password của Nylo InputField)
  Widget _buildPasswordField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Password",
          style: TextStyle(fontSize: 14, color: Colors.grey[700]),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller.passwordController,
          obscureText: _obscurePassword,
          decoration: InputDecoration(
            //labelText: "Password",
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.lock),

            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword ? Icons.visibility_off : Icons.visibility,
              ),
              onPressed: () {
                setState(() {
                  _obscurePassword = !_obscurePassword;
                });
              },
            ),
          ),
          validator: (value) {
            if (value == null || value.length < 6) {
              return 'Mật khẩu phải từ 6 ký tự trở lên';
            }
            return null;
          },
        ),
        // InputField.password(
        //   controller: widget.controller.passwordController,
        //   textInputAction: TextInputAction.done,
        //   autofillHints: null,
        // ),
      ],
    );
  }

  // 6. Hàm tạo hàng lựa chọn (Remember me + Forgot Password)
  Widget _buildOptionsRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            SizedBox(
              width: 24,
              height: 24,
              child: Checkbox(
                value: _rememberMe,
                onChanged: (bool? value) {
                  setState(() {
                    _rememberMe = value ?? false;
                    widget.controller.rememberMe = value ?? false;
                  });
                },
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text("Remember me", style: TextStyle(color: Colors.grey[600])),
          ],
        ),
        GestureDetector(
          onTap: () => _handleForgetPassword(context),
          child: const Text(
            "Forgot Password ?",
            style: TextStyle(color: Color(0xFF3B82F6)),
          ),
        ),
      ],
    );
  }

  // 7. Nút Login chính
  Widget _buildLoginButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: () {
          if (_formKey.currentState!.validate()) {
            widget.controller.handleLogin();
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF2563EB),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
        child: Text(
          "Log In",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontSize: 16,
          ),
        ),

        //child: "Log In".text().bold().size(16).color(Colors.white),
      ),
    );
  }

  void _handleForgetPassword(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: true, // Cho phép chạm ra ngoài để đóng dialog
      builder: (BuildContext context) {
        return Dialog(
          // 1. Tạo hình dáng bo góc và nền tối cho Dialog
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28.0),
          ),
          backgroundColor: const Color(0xFF0F1E2E), // Màu nền xanh đen tối
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 24.0,
              vertical: 28.0,
            ),
            child: Column(
              mainAxisSize:
                  MainAxisSize.min, // Ép dialog thu gọn vừa khít nội dung
              children: [
                // 2. Icon Chuông Thông Báo có vòng tròn mờ bao quanh
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(
                      0xFF1B3248,
                    ), // Vòng tròn xanh mờ phía sau
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.notifications_none_outlined, // Icon chuông nét mảnh
                    color: Color(0xFF00E5FF), // Màu xanh ngọc sáng của icon
                    size: 32,
                  ),
                ),
                const SizedBox(height: 24),

                // 3. Tiêu đề "Thông báo"
                const Text(
                  "Thông báo",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                // 4. Nội dung liên hệ (Icon điện thoại + Text link)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.phone_in_talk, // Icon điện thoại nghiêng
                      color: Colors.grey,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        "Liên hệ VietGIS: https://vietgis.com.vn/lien-he",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.grey[400],
                          fontSize: 15,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                // 5. Hàng chứa 2 Nút bấm (Hủy bỏ & Đóng)
                Row(
                  children: [
                    // Nút Hủy bỏ (Màu tối trầm)
                    Expanded(
                      child: SizedBox(
                        height: 52,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(
                              0xFF1B2E42,
                            ), // Nền xanh sẫm mờ
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                16,
                              ), // Bo góc nút
                            ),
                          ),
                          onPressed: () => Navigator.pop(context),
                          child: const Text(
                            "Hủy bỏ",
                            style: TextStyle(
                              color: Colors.grey, // Chữ màu xám
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16), // Khoảng cách giữa 2 nút
                    // Nút Đóng (Màu xanh ngọc sáng rực)
                    Expanded(
                      child: SizedBox(
                        height: 52,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(
                              0xFF00E5FF,
                            ), // Màu xanh neon sáng
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          onPressed: () {
                            // Hành động khi nhấn Đóng
                            Navigator.pop(context);
                          },
                          child: const Text(
                            "Đóng",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
