import 'package:flutter/material.dart';
import 'package:nylo_framework/nylo_framework.dart';
import 'package:survey_app/app/models/response/investigation_list.dart';
import 'package:survey_app/resources/pages/survey/form_page.dart';

class NewCollection extends StatelessWidget {
  NewCollection({super.key, required this.dsDoiTuong});

  final List<DsDoituong>? dsDoiTuong;
  //dynamic _selectedKeHoach; // Lưu kế hoạch được chọn

  @override
  Widget build(BuildContext context) {
    // BƯỚC 1: Mặc định hiển thị danh sách các Kế hoạch điều tra
    return SizedBox(
      height:
          MediaQuery.of(context).size.height *
          0.66, // Chiều cao của bottom sheet
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (dsDoiTuong == null || dsDoiTuong!.isEmpty)
              const Text('Không có đối tượng nào.')
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: dsDoiTuong!.length,
                itemBuilder: (context, dtIndex) {
                  final doiTuong = dsDoiTuong![dtIndex];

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
                    child: InkWell(
                      onTap: () {
                        routeTo(
                          FormPage.path,
                          data: {
                            "formId": doiTuong.formId,
                            "loaiId": doiTuong.loaiId,
                            "doiTuongId": doiTuong.id,
                          },
                        );
                      },
                      borderRadius: BorderRadius.circular(10),
                      child: Padding(
                        padding: const EdgeInsets.all(14.0),
                        child: Text(
                          doiTuong.name ?? "Đối tượng không tên",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: baseColor,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
