import 'package:flutter/material.dart';
import 'package:nylo_framework/nylo_framework.dart';
import 'package:survey_app/app/models/response/progress.dart';
import 'package:survey_app/resources/widgets/survey/plan_detail/personnel_tab_widget.dart';

import '../../../app/models/extends/rest_data.dart';
import '../../../app/models/response/investigation_list.dart';
import '../../../app/networking/investigation_api_service.dart';
import '../../widgets/survey/plan_detail/device_tab_widget.dart';
import '../../widgets/survey/plan_detail/infor_tab_widget.dart';
import '../../widgets/survey/plan_detail/new_collection_widget.dart';
import '../../widgets/survey/plan_detail/object_tab.dart';
import '../survey/form_page.dart';

class PlanDetailPage extends NyStatefulWidget {
  static RouteView path = ("/plan-detail", (_) => PlanDetailPage());

  PlanDetailPage({super.key}) : super(child: () => _PlanDetailPageState());
}

class _PlanDetailPageState extends NyPage<PlanDetailPage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  InvestigationListResponse? keHoach;
  int? keHoachId;

  final List<Tab> _tabs = [
    Tab(text: "Thông tin"),
    Tab(text: "Đối tượng"),
    Tab(text: "Nhân sự"),
    Tab(text: "Thiết bị"),
  ];
  @override
  get init => () async {
    _tabController = TabController(length: 4, vsync: this);
    keHoach = data();
    // keHoachId = data();
    // RestData<InvestigationListResponse>? response =
    //     await api<InvestigationApiService>(
    //       (request) => request.getInvestigationDetail(keHoachId!),
    //     );

    //keHoach = response?.data;
  };

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  bool get stateManaged => false;

  @override
  Widget view(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: _buildContent(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true, // Nếu muốn vuốt kéo toàn màn hình khi cần
            builder: (BuildContext context) {
              return NewCollection(
                dsDoiTuong: keHoach?.dsDoituong,
              ); // Truyền widget vừa tạo vào đây
            },
          );
        },
        label: const Text(
          "Thêm",
          style: TextStyle(fontWeight: FontWeight.w600, color: Colors.white),
        ),
        icon: const Icon(Icons.add, color: Colors.white),
        backgroundColor: const Color(0xFF2563EB),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      foregroundColor: Colors.black87,
      title: Text(
        keHoach?.description ?? "Chi tiết kế hoạch",
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      bottom: TabBar(
        controller: _tabController,
        labelColor: const Color(0xFF2563EB),
        unselectedLabelColor: Colors.grey,
        indicatorColor: const Color(0xFF2563EB),
        indicatorWeight: 3,
        labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
        unselectedLabelStyle: const TextStyle(fontSize: 13),
        tabs: _tabs,
      ),
    );
  }

  Widget _buildContent() {
    return TabBarView(
      controller: _tabController,
      children: [
        InforTab(keHoach: keHoach!),
        ObjectTab(keHoach: keHoach!),
        PersonnelTab(keHoach: keHoach!),
        DeviceTab(keHoach: keHoach!),
        //_buildEmptyTab("Danh sách Thiết bị trống"),
      ],
    );
  }
}
