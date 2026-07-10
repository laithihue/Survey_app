import 'package:flutter/material.dart';
import 'package:nylo_framework/nylo_framework.dart';

import '../../../../../app/models/extends/rest_data.dart';
import '../../../../../app/models/response/infor_user.dart';
import '../../../../../app/networking/auth_api_service.dart';

class ProfileTab extends NyStatefulWidget {
  static RouteView path = ("/profile-tab", (_) => ProfileTab());

  ProfileTab({super.key}) : super(child: () => _ProfileTabState());
}

class _ProfileTabState extends NyPage<ProfileTab> {
  InforUserResponse? profileData;

  @override
  get init => () async {
    await _loadInforData();
  };

  Future<void> _loadInforData() async {
    RestData<InforUserResponse>? response = await api<AuthApiService>(
      (request) => request.getUserInfor(),
    );

    profileData = response?.data ?? InforUserResponse();
  }

  @override
  bool get stateManaged => false;

  @override
  Widget view(BuildContext context) {
    final info = profileData?.info;

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // --- SECTION 1: AVATAR & NAME BLOCK ---
            _buildAvatar(info: info),
            const SizedBox(height: 15),
            // --- SECTION 2: DETAILED INFO LIST ---
            _buildInforDetail(info: info),
            const SizedBox(height: 20),
            _buildButton(
              icon: Icons.edit,
              buttonName: "Chỉnh sửa hồ sơ",
              routeName: "/update-profile",
              data: profileData,
            ),
            const SizedBox(height: 15),

            _buildButton(
              icon: Icons.lock,
              buttonName: "Đổi mật khẩu",
              routeName: "/change-password",
              //data: profileData,
            ),

            const SizedBox(height: 15),
            _buildButton(
              icon: Icons.logout,
              buttonName: "Đăng xuất",
              routeName: "/login",
              // onTap: (){
              //   _showLogoutDialog(context);
              // }
              //data: profileData,
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: const Text(
        "Thông tin cá nhân",
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      centerTitle: true,
      elevation: 0,
      backgroundColor: Colors.blueAccent,
      foregroundColor: Colors.white,
    );
  }

  Widget _buildAvatar({required Info? info}) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.blueAccent,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      padding: const EdgeInsets.only(bottom: 30, top: 10),
      child: Column(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: Colors.white,
            backgroundImage: profileData?.avatarPath != null
                ? NetworkImage(profileData!.avatarPath!)
                : null,
            child: profileData?.avatarPath == null
                ? Text(
                    (info?.fullName ?? profileData?.userName ?? "U")[0]
                        .toUpperCase(),
                    style: const TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      color: Colors.blueAccent,
                    ),
                  )
                : null,
          ),
          const SizedBox(height: 15),
          Text(
            info?.fullName ?? "Chưa cập nhật tên",
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            "@${profileData?.userName ?? 'username'}",
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInforDetail({required Info? info}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            children: [
              _buildInfoTile(
                icon: Icons.cake,
                title: "Năm sinh",
                value: info?.dob != null
                    ? info!.dob.toString()
                    : "Chưa cập nhật",
              ),
              const Divider(height: 1),
              _buildInfoTile(
                icon: Icons.wc,
                title: "Giới tính",
                value: info?.gender ?? "Chưa cập nhật",
              ),
              const Divider(height: 1),
              _buildInfoTile(
                icon: Icons.phone,
                title: "Số điện thoại",
                value:
                    profileData?.phoneNumber ??
                    info?.phoneNumber ??
                    "Chưa cập nhật",
              ),
              const Divider(height: 1),
              _buildInfoTile(
                icon: Icons.email,
                title: "Email",
                value: profileData?.email ?? "Chưa cập nhật",
              ),
              const Divider(height: 1),
              _buildInfoTile(
                icon: Icons.location_on,
                title: "Địa chỉ",
                value: info?.address ?? "Chưa cập nhật",
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Hàm helper để tạo từng dòng thông tin nhanh, không trùng lặp code
  Widget _buildInfoTile({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.blueAccent.withValues(alpha: 0.1),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.blueAccent, size: 22),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          color: Colors.grey,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        value,
        style: const TextStyle(
          fontSize: 16,
          color: Colors.black87,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildButton({
    required IconData icon,
    required String buttonName,
    required String routeName,
    dynamic data,
  }) {
    return ElevatedButton.icon(
      icon: Icon(icon),
      label: Text(buttonName),
      style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
      onPressed: () async {
        if (routeName == "/login") {
          _showLogoutDialog(context);
        } else {
          await routeTo(routeName, data: data);
          if (routeName == "/update-profile") {
            await _loadInforData();
            if (mounted) setState(() {});
          }
          //reboot();
        }
      },
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        // Đổi tên để tránh nhầm lẫn với context của màn hình lớn
        return AlertDialog(
          title: const Text("Xác nhận đăng xuất"),
          content: const Text(
            "Bạn có chắc chắn muốn đăng xuất khỏi tài khoản không?",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text("Hủy"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () async {
                // 0. Hạ bàn phím ảo để tránh lỗi Semantics từ các ô nhập liệu còn focus
                FocusManager.instance.primaryFocus?.unfocus();
                print("🛠️ DEBUG: Đã gọi lệnh ẩn bàn phím.");

                // 1. Kiểm tra xem có lỗi khi đóng Dialog không
                try {
                  print("🛠️ DEBUG: Bắt đầu đóng Dialog...");
                  Navigator.of(dialogContext).pop();
                  print("🛠️ DEBUG: Đóng Dialog THÀNH CÔNG.");
                } catch (e, stack) {
                  print("❌ ERROR tại Navigator.pop(): $e");
                  print(stack);
                }

                // Chờ 1 nhịp nhỏ để Dialog đóng hoàn toàn trước khi chạy tiếp tác vụ nặng
                await Future.delayed(const Duration(milliseconds: 100));

                // 2. Kiểm tra xem có lỗi khi xử lý hàm Logout của Nylo không
                try {
                  print("🛠️ DEBUG: Bắt đầu chạy Auth.logout()...");
                  await Auth.logout();
                  print("🛠️ DEBUG: Chạy Auth.logout() THÀNH CÔNG.");
                } catch (e, stack) {
                  print("❌ ERROR tại Auth.logout(): $e");
                  print(stack);
                }

                // 3. Kiểm tra bước chuyển màn hình
                if (!mounted) {
                  print("🛠️ DEBUG: Màn hình hiện tại đã unmounted (bị hủy).");
                  return;
                }

                print(
                  "🛠️ DEBUG: Màn hình vẫn mounted. Chuẩn bị routeTo sang /login.",
                );
                try {
                  await routeTo(
                    "/login",
                    navigationType: NavigationType.pushAndForgetAll,
                  );
                  print("🛠️ DEBUG: Điều hướng sang /login THÀNH CÔNG.");
                } catch (e, stack) {
                  print("❌ ERROR tại routeTo(/login): $e");
                  print(stack);
                }
              },
              child: const Text(
                "Đăng xuất",
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }
}

//   void _showLogoutDialog(BuildContext context) {
//     showDialog(
//       context: context,
//       builder: (BuildContext context) {
//         return AlertDialog(
//           title: const Text("Xác nhận đăng xuất"),
//           content: const Text(
//             "Bạn có chắc chắn muốn đăng xuất khỏi tài khoản không?",
//           ),
//           actions: [
//             TextButton(
//               onPressed: () =>
//                   Navigator.pop(context), // Đóng dialog nếu chọn Hủy
//               child: const Text("Hủy"),
//             ),
//             ElevatedButton(
//               style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
//               onPressed: () async {
//                 Navigator.of(context).pop();
//                 await Auth.logout();
//                 if (!mounted) return;
//                 // await routeTo(
//                 //   "/login",
//                 //   navigationType: NavigationType.pushAndForgetAll,
//                 // );
//               },
//               child: const Text(
//                 "Đăng xuất",
//                 style: TextStyle(color: Colors.white),
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }
// }
