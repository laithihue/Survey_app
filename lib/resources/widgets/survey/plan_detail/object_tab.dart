import 'package:flutter/material.dart';
import 'package:nylo_framework/nylo_framework.dart';
import 'package:survey_app/resources/pages/survey/form_page.dart';
import 'package:survey_app/resources/pages/survey/survey_list_page.dart';

import '../../../../app/models/response/investigation_list.dart';

class ObjectTab extends StatelessWidget {
  const ObjectTab({super.key, required this.keHoach});

  final InvestigationListResponse keHoach;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (keHoach.dsDoituong == null || keHoach.dsDoituong!.isEmpty)
            const Text('Không có đối tượng nào.')
          else
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: keHoach.dsDoituong!.length,
              itemBuilder: (context, dtIndex) {
                final doiTuong = keHoach.dsDoituong![dtIndex];

                // 1. Xử lý màu sắc của thẻ dựa theo hex string (Ví dụ: "#FF1234" hoặc "FF1234")
                Color baseColor =
                    Colors.blue; // Màu mặc định nếu không parse được
                if (doiTuong.color != null && doiTuong.color!.isNotEmpty) {
                  try {
                    String hexColor = doiTuong.color!.replaceAll('#', '');
                    if (hexColor.length == 6) {
                      hexColor =
                          'FF$hexColor'; // Thêm Alpha nếu chuỗi chỉ có RGB
                    }
                    baseColor = Color(int.parse('0x$hexColor'));
                  } catch (_) {
                    // Giữ nguyên màu mặc định nếu chuỗi hex lỗi
                  }
                }

                // 2. Tính toán tỷ lệ phần trăm cho thanh tiến độ
                int resultCount = doiTuong.resultCount ?? 0;
                int chiTieu = doiTuong.chiTieu ?? 0;
                double progress = 0.0;
                if (chiTieu > 0) {
                  progress = (resultCount / chiTieu).clamp(
                    0.0,
                    1.0,
                  ); // Giới hạn từ 0.0 đến 1.0
                }

                return Container(
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: baseColor.withValues(
                      alpha: 0.08,
                    ), // Màu nền nhạt theo tone color của thẻ
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: baseColor.withValues(alpha: 0.3),
                      width: 1.5,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Hàng đầu tiên: ID, Tên, Tên ngắn & Mũi tên chuyển trang
                        Text(
                          '#${doiTuong.id} - ${doiTuong.name ?? ""}',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: baseColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        // Hiển thị Tên ngắn (short_name)
                        if (doiTuong.shortName != null &&
                            doiTuong.shortName!.isNotEmpty)
                          Text(
                            '${doiTuong.shortName}',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey.shade700,
                            ),
                          ),

                        const SizedBox(height: 6),

                        // Dòng hiển thị Loại ID (loai_id)
                        Text(
                          'Dạng: ${doiTuong.loaiId ?? "N/A"}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),

                        //const Divider(height: 20, thickness: 0.5),

                        // Khu vực Tiến độ: Số liệu và Thanh tiến độ nằm ngang
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Tiến độ thu thập:',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade700,
                              ),
                            ),
                            Text(
                              '$resultCount / $chiTieu mẫu',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        // Thanh Progress dẹt
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: progress,
                            backgroundColor: Colors.grey.shade300,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              progress >= 1.0 ? Colors.green : baseColor,
                            ),
                            minHeight: 6,
                          ),
                        ),
                        const SizedBox(height: 6),
                        _buildButton(progress, doiTuong, baseColor),
                      ],
                      //),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildButton(double progress, DsDoituong doiTuong, Color baseColor) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end, // Đẩy nút về bên phải
      children: [
        // 1. NÚT XEM KẾT QUẢ
        TextButton.icon(
          style: TextButton.styleFrom(
            foregroundColor: Colors.blue,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          icon: const Icon(Icons.visibility, size: 18),
          label: const Text(
            'Xem phiếu',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
          ),
          onPressed: () {
            routeTo(
              SurveyListPage.path,
              data: {
                "formId": doiTuong.formId ?? 0,
                "doiTuongId": doiTuong.id ?? 0,
                "doiTuongName": doiTuong.shortName ?? '',
              },
            );
          },
        ),
        const SizedBox(width: 12), // Khoảng cách giữa 2 nút
        // 2. NÚT THÊM MỚI / KHẢO SÁT
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: progress >= 1.0 ? Colors.green : baseColor,
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          icon: Icon(progress >= 1.0 ? Icons.check : Icons.add, size: 18),
          label: Text(
            progress >= 1.0 ? 'Hoàn thành' : 'Khảo sát',
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
          ),
          onPressed: () {
            routeTo(
              FormPage.path,
              data: {
                "formId": doiTuong.formId ?? 0,
                "loaiId": doiTuong.loaiId ?? 0,
                "doiTuongId": doiTuong.id ?? 0,
              },
            );
          },
        ),
      ],
    );
  }
}
