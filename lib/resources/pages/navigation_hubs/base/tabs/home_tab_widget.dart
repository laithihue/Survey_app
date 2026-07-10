import 'package:flutter/material.dart';
import 'package:nylo_framework/nylo_framework.dart';
import 'package:survey_app/app/models/response/dynamic_form.dart';

import '../../../../../app/models/extends/rest_data.dart';
import '../../../../../app/models/extends/rest_paged_data.dart';
import '../../../../../app/models/response/investigation_list.dart';
import '../../../../../app/models/response/progress.dart';
import '../../../../../app/networking/investigation_api_service.dart';

class HomeTab extends NyStatefulWidget {
  static RouteView path = ("/hometab", (_) => HomeTab());

  HomeTab({super.key}) : super(child: () => _HomeTabState());
}

class _HomeTabState extends NyPage<HomeTab> {
  List<InvestigationListResponse> danhSach = [];
  ProgressResponse? progress;

  // bool _isLoading = true;

  @override
  get init => () async {
    //boot() async {
    //final params = InvestigationListParams();
    RestPagedData<InvestigationListResponse>? response =
        await api<InvestigationApiService>(
          (request) => request.getInvestigationList(),
        );
    danhSach = response?.data ?? [];
    // _isLoading = false;
    await _loadProgress();
  };

  Future<void> _loadProgress() async {
    RestData<ProgressResponse>? response1 = await api<InvestigationApiService>(
      (request) => request.getCollectionProgress(),
    );
    progress = response1?.data;
  }

  @override
  bool get stateManaged => false;

  @override
  Widget view(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Danh sách kế hoạch điều tra'),
        backgroundColor: Colors.blueAccent,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Thống kê
          if (progress != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
              child: _buildProgress(progress!),
            ),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Text(
              "Danh sách kế hoạch:",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),

          Expanded(
            child: danhSach.isEmpty
                ? const Center(child: Text('Không có kế hoạch nào.'))
                : ListView.builder(
                    padding: const EdgeInsets.all(12.0),
                    itemCount: danhSach.length,
                    itemBuilder: (context, index) {
                      final item = danhSach[index];

                      String nhanSu = "Chưa có thông tin nhân sự";
                      if (item.dsNhansu != null && item.dsNhansu!.isNotEmpty) {
                        nhanSu = item.dsNhansu!
                            .map((ns) => ns.userName ?? "")
                            .where((name) => name.isNotEmpty)
                            .join(", ");
                      }
                      String thietBi = "Chưa có thông tin thiết bị";
                      if (item.dsThietbi != null &&
                          item.dsThietbi!.isNotEmpty) {
                        thietBi = item.dsThietbi!
                            .map((tb) => tb.name ?? "")
                            .where((name) => name.isNotEmpty)
                            .join(", ");
                      }

                      int soDoiTuong = item.dsDoituong?.length ?? 0;

                      return Card(
                        elevation: 4,
                        shadowColor: Colors.black.withValues(alpha: 0.15),
                        margin: const EdgeInsets.only(bottom: 16.0),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => routeTo('/plan-detail', data: item),
                          child: Padding(
                            padding: const EdgeInsets.all(
                              12.0,
                            ), // Tạo khoảng cách đệm cho cả cụm bên trong
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ListTile(
                                  contentPadding: EdgeInsets
                                      .zero, // Xóa padding mặc định để không bị lệch lề
                                  isThreeLine:
                                      true, // Cho phép cột subtitle giãn ra nhiều dòng
                                  //crossAxisAlignment: CrossAxisAlignment.start, // Căn lề trên cho icon và chữ luôn đều

                                  // Icon kẹp tài liệu màu đỏ hồng bên trái
                                  leading: Container(
                                    width: 50,
                                    height: 50,
                                    decoration: const BoxDecoration(
                                      color: Color.fromARGB(255, 46, 21, 192),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.assignment_outlined,
                                      color: Colors.white,
                                      size: 26,
                                    ),
                                  ),

                                  // Tiêu đề kế hoạch
                                  title: Padding(
                                    padding: const EdgeInsets.only(bottom: 4.0),
                                    child: Text(
                                      item.name ?? 'Chưa có tên',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ),

                                  // Subtitle gánh toàn bộ các thông tin chi tiết bằng RichText
                                  subtitle: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _buildRichText(
                                        'Người lập kế hoạch: ',
                                        item.user?.userName ?? 'N/A',
                                      ),
                                      _buildRichText('Nhân sự: ', nhanSu),
                                      _buildRichText('Thiết bị: ', thietBi),
                                      _buildRichText(
                                        '',
                                        item.duan?.maDuan ?? 'N/A',
                                      ),
                                    ],
                                  ),
                                  // Nút > để chuyển sang trang chi tiết
                                  trailing: const Icon(
                                    Icons.arrow_forward_ios,
                                    size: 18,
                                    color: Colors.grey,
                                  ),
                                ),

                                const SizedBox(height: 12),

                                // Thanh tiến độ dẹt nằm dưới đáy ListTile
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 6.0,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.grey.shade200,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Center(
                                    child: Text(
                                      'Tiến độ: 0/$soDoiTuong mẫu',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.grey.shade700,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildRichText(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2.0),
      child: RichText(
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        text: TextSpan(
          style: const TextStyle(
            fontSize: 14,
            color: Color(0xFF555555),
            height: 1.3,
          ),
          children: [
            TextSpan(text: label),
            TextSpan(
              text: value,
              style: const TextStyle(color: Colors.black87),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgress(ProgressResponse progress) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildItem(title: "Hôm nay", value: progress.todayAddedCount!),
        _buildItem(title: "Cần thêm", value: progress.totalAddedCount!),
        _buildItem(title: "Đã thêm", value: progress.totalNeededCount!),
      ],
    );
  }

  Widget _buildItem({required String title, required int value}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value.toString(),
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.blueAccent,
          ),
        ),
        const SizedBox(height: 4),
        Text(title, style: const TextStyle(fontSize: 13, color: Colors.grey)),
      ],
    );
  }
}
