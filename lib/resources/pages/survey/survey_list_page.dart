import 'package:flutter/material.dart';
import 'package:nylo_framework/nylo_framework.dart';

import '../../../app/controllers/survey_result_controller.dart';
import 'survey_detail_page.dart';

class SurveyListPage extends NyStatefulWidget {
  static RouteView path = ("/survey-list", (_) => SurveyListPage());

  SurveyListPage({super.key}) : super(child: () => _SurveyListPageState());
}

class _SurveyListPageState extends NyPage<SurveyListPage> {
  late int doiTuongId;
  String? doiTuongName;
  int? formId;
  SurveyResultController controller = SurveyResultController();

  @override
  get init => () async {
    formId = data()['formId'];
    doiTuongId = data()['doiTuongId'];
    doiTuongName = data()['doiTuongName'];
    await controller.loadData(doiTuongId);
  };

  @override
  bool get stateManaged => false;

  @override
  Widget view(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Danh sách phiếu: $doiTuongName'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      // widget.controller.isLoading() là tính năng có sẵn của Nylo khi dùng boot()
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    final listPhieu = controller.listSurvey;

    if (listPhieu.isEmpty) {
      return const Center(
        child: Text('Đối tượng này chưa có phiếu khảo sát nào được tạo.'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: listPhieu.length,
      itemBuilder: (context, index) {
        final phieu = listPhieu[index];

        int realPhieuId = phieu['phieu_id'] ?? 0;
        int soThuTuDisplay = listPhieu.length - index;
        String formatTime = phieu['updated_at'] ?? 'Không rõ';

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          child: ListTile(
            leading: const CircleAvatar(
              backgroundColor: Colors.blueAccent,
              foregroundColor: Colors.white,
              child: Icon(Icons.assignment),
            ),
            title: Text(
              'Phiếu số $soThuTuDisplay',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            subtitle: Text('Mã phiếu: #$realPhieuId\nThời gian: $formatTime'),
            trailing: const Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: Colors.blue,
            ),
            onTap: () async {
              // Hàm routeTo chuẩn của Nylo
              //final result =
              await routeTo(
                SurveyDetailPage.path,
                navigationType: NavigationType.push,
                data: {"phieuId": realPhieuId, "formId": formId},
              );

              if (mounted) {
                await controller.loadData(doiTuongId);
                setState(() {});
              }
            },
          ),
        );
      },
    );
  }
}
