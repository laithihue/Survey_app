import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:nylo_framework/nylo_framework.dart';
import 'package:survey_app/app/models/response/dynamic_form.dart';
import 'package:survey_app/app/networking/form_api_service.dart';

import '../../../app/controllers/form_controller.dart';
import '../../../app/models/extends/rest_data.dart';
import '../../../app/service/database/db_respository.dart';
import '../../widgets/survey/image/images_tab_widget.dart';
import '../../widgets/survey/infor_form_tab_widget.dart';
import '../../widgets/survey/location_tab_widget.dart';

class FormPage extends NyStatefulWidget {
  static RouteView path = ("/form", (_) => FormPage());

  FormPage({super.key}) : super(child: () => _FormPageState());
}

class _FormPageState extends NyPage<FormPage> with TickerProviderStateMixin {
  DynamicFormResponse? formConfig;
  int? formId;
  String? loaiId; // Biến lưu loại ID được truyền vào từ trang trước
  int? doiTuongId;

  bool isEdit = false;
  int? responseId; // = phieu_id trong bảng survey_result
  bool _loadingInitialData = false;
  final DatabaseRepository _dbRepository = DatabaseRepository();

  FormController controller = FormController();
  final _formKey = GlobalKey<FormState>();

  @override
  get init => () async {
    formId = widget.data()['formId'] as int?;
    loaiId = widget.data()['loaiId'] as String?;
    doiTuongId = widget.data()['doiTuongId'];

    responseId = widget.data()['phieuId'] as int?;
    isEdit = (widget.data()['isEdit'] as bool?) ?? (responseId != null);

    RestData<DynamicFormResponse>? response = await api<FormApiService>(
      (request) => request.getDynamicFormSchema(formId!),
    );
    formConfig = response?.data;

    if (isEdit && responseId != null) {
      setState(() => _loadingInitialData = true);
      try {
        final row = await _dbRepository.getSurveyResultByPhieu(responseId!);
        if (row != null) {
          controller.loadInitialData(row);

          loaiId ??= row['loai_id'] as String?;
          doiTuongId ??= int.tryParse(row['doi_tuong_id'].toString());
        }
      } finally {
        if (mounted) setState(() => _loadingInitialData = false);
      }
    }
  };

  @override
  bool get stateManaged => false;

  @override
  Widget view(BuildContext context) {
    final groups = formConfig?.formFieldGroups ?? [];
    final firstGroup = formConfig?.formFields ?? [];

    if (_loadingInitialData) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return DefaultTabController(
      initialIndex: 0,
      length: 3,
      child: Scaffold(
        appBar: _buildAppBar(groups),
        body: TabBarView(
          children: <Widget>[
            InforFormTab(
              formKey: _formKey,
              groups: groups,
              firstGroup: firstGroup,
              controller: controller,
            ),
            LocationTab(
              loaiId: loaiId,
              doiTuongId: doiTuongId,
              controller: controller,
            ),
            ImagesTab(loaiId: loaiId, controller: controller),
          ],
        ),
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.all(16.0),
          child: SizedBox(
            width: double.infinity,
            child: _buildSaveButton(doiTuongId, loaiId),
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(List<FormFieldGroups> groups) {
    return AppBar(
      title: Text(
        isEdit
            ? "Chỉnh sửa: ${formConfig?.name ?? "Phiếu"}"
            : (formConfig?.name ?? "Form"),
      ),
      bottom: const TabBar(
        tabs: <Widget>[
          Tab(icon: Icon(Icons.info_outline), text: "Thông tin"),
          Tab(icon: Icon(Icons.location_on_outlined), text: "Vị trí"),
          Tab(icon: Icon(Icons.image_outlined), text: "Ảnh"),
        ],
      ),
    );
  }

  Widget _buildSaveButton(int? doiTuongId, String? loaiId) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        children: [
          // 1. NÚT LƯU NHÁP / CẬP NHẬT NHÁP (Màu xám)
          Expanded(
            child: ElevatedButton.icon(
              icon: const Icon(Icons.save),
              label: Text(
                isEdit ? "CẬP NHẬT NHÁP" : "LƯU NHÁP",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.grey.shade200,
                foregroundColor: Colors.grey.shade800,
                minimumSize: const Size.fromHeight(48),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                  side: BorderSide(color: Colors.grey.shade300),
                ),
              ),
              onPressed: () async {
                if (!_validateAllData()) return;
                bool success = false;
                if (isEdit) {
                  success = await controller.handleUpdateOffline(
                    phieuId: responseId!,
                    doiTuongId: doiTuongId ?? 0,
                    loaiId: loaiId ?? '',
                  );
                } else {
                  success = await controller.handleSaveOffline(
                    doiTuongId: doiTuongId ?? 0,
                    loaiId: loaiId ?? '',
                  );
                }

                if (!mounted) return;

                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        isEdit
                            ? 'Cập nhật phiếu khảo sát thành công!'
                            : 'Tạo phiếu khảo sát mới thành công!',
                      ),
                    ),
                  );
                  Navigator.pop(context, true);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Có lỗi xảy ra khi lưu phiếu, vui lòng thử lại.',
                      ),
                    ),
                  );
                }
              },
            ),
          ),

          const SizedBox(width: 12),

          // 2. NÚT GỬI / CẬP NHẬT VÀ GỬI (Màu xanh dương chủ đạo)
          Expanded(
            child: ElevatedButton.icon(
              icon: const Icon(Icons.send),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                foregroundColor: Colors.white,
                minimumSize: const Size.fromHeight(48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              onPressed: () async {
                if (!_validateAllData()) return;
                bool success = isEdit
                    ? await controller.handleUpdateOnline(
                        phieuId: responseId!,
                        doiTuongId: doiTuongId ?? 0,
                        loaiId: loaiId ?? '',
                      )
                    : await controller.handleSaveOnline(
                        doiTuongId: doiTuongId ?? 0,
                        loaiId: loaiId ?? '',
                      );

                if (!mounted) return;

                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        isEdit
                            ? 'Cập nhật và gửi phiếu thành công!'
                            : 'Tạo phiếu khảo sát mới và gửi thành công!',
                      ),
                    ),
                  );
                  Navigator.pop(context, true);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Có lỗi xảy ra khi gửi phiếu, vui lòng thử lại.',
                      ),
                    ),
                  );
                }
              },
              label: Text(
                isEdit ? "CẬP NHẬT & GỬI" : "GỬI DỮ LIỆU",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool _validateAllData() {
    if (_formKey.currentState == null) return false;
    if (!_formKey.currentState!.validate()) {
      showToastOops(description: "Vui lòng điền đầy đủ trường bắt buộc");
      return false; // Phát hiện lỗi văn bản, dừng lại ngay lập tức
    }

    //final List<LatLng> points = controller.mapPoints;

    // if (loaiId == 'point' && points.isEmpty) {
    //   showToastOops(
    //     description:
    //         "Vui lòng mở bản đồ và chọn vị trí cho đối tượng dạng Điểm!",
    //   );
    //   return false; // Thiếu điểm, dừng lại luôn
    // }

    // if (loaiId == 'line' && points.length < 2) {
    //   showToastOops(
    //     description:
    //         "Đối tượng dạng Đường yêu cầu chấm ít nhất 2 điểm trên bản đồ!",
    //   );
    //   return false; // Thiếu điểm tạo tuyến, dừng lại luôn
    // }

    // if (loaiId == 'polygon' && points.length < 3) {
    //   showToastOops(
    //     description:
    //         "Đối tượng dạng Vùng yêu cầu chấm ít nhất 3 điểm trên bản đồ!",
    //   );
    //   return false; // Thiếu điểm khép góc vùng, dừng lại luôn
    // }

    // Nếu chạy mượt mà vượt qua cả 2 khâu trên
    return true;
  }
}
