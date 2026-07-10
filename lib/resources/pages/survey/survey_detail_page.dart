import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:nylo_framework/nylo_framework.dart';
import 'package:survey_app/app/controllers/form_controller.dart';
import 'package:survey_app/app/service/database/db_respository.dart';
import 'package:survey_app/resources/pages/survey/form_page.dart';

class SurveyDetailPage extends NyStatefulWidget {
  static RouteView path = ("/survey-detail", (_) => SurveyDetailPage());

  SurveyDetailPage({super.key}) : super(child: () => _SurveyDetailPageState());
}

class _SurveyDetailPageState extends NyPage<SurveyDetailPage> {
  final DatabaseRepository _repo = DatabaseRepository();
  final FormController controller = FormController();
  int? formId = 0;
  int? phieuId = 0;
  int doiTuongId = 0;
  String _loaiId = 'point';
  List<LatLng> _points = [];
  bool _isSending = false;
  bool _isSynced = false;
  bool _isLoading = true;

  Map<String, dynamic> _inforData = {};
  //Map<String, dynamic> _decodedInfoData = {};

  //String _imagePath = '';
  List<String> _listPaths = [];

  @override
  get init => () async {
    //print(widget.data());
    formId = widget.data()["formId"];
    phieuId = widget.data()["phieuId"];
    if (phieuId != null) {
      final dataDb = await _repo.getSurveyResultByPhieu(phieuId!);
      if (dataDb != null) {
        doiTuongId = dataDb['doi_tuong_id'];
        _loaiId = dataDb['loai_id'] ?? 'point';
        String coordinates = dataDb['coordinates'] ?? '[]';
        List<dynamic> rawCoors = jsonDecode(coordinates);
        _points = rawCoors.map((c) => LatLng(c[0], c[1])).toList();

        _inforData = dataDb['info_data'] ?? '{}';
        //_decodedInfoData = jsonDecode(_inforData);

        //_imagePath = dataDb['images'];
        _listPaths = dataDb['images'];

        _isSynced = dataDb['is_synced'] == '1';
      }
    }

    _isLoading = false;
  };

  @override
  bool get stateManaged => false;

  @override
  Widget view(BuildContext context) {
    final bool isButtonDisable = _isSynced || _isSending;
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: _buildAppBar(isButtonDisable),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : TabBarView(
                children: [
                  _buildInfoDetailList(),
                  _points.isEmpty
                      ? const Center(
                          child: Text(
                            'Không tìm thấy hoặc lỗi dữ liệu vị trí.',
                          ),
                        )
                      : _buildMapDetail(),

                  _buildImageDetail(),
                ],
              ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(bool isButtonDisable) {
    return AppBar(
      title: Text('Chi tiết phiếu ${phieuId ?? ""}'),
      backgroundColor: Colors.blue,
      foregroundColor: Colors.white,
      actions: [_buildPopupMenu(isButtonDisable)],
      bottom: const TabBar(
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white70,
        indicatorColor: Colors.white,
        tabs: [
          Tab(icon: Icon(Icons.info_outline), text: "Thông tin"),
          Tab(icon: Icon(Icons.location_on_outlined), text: "Bản đồ"),
          Tab(icon: Icon(Icons.image_outlined), text: "Ảnh"),
        ],
      ),
    );
  }

  Widget _buildPopupMenu(bool isButtonDisable) {
    return PopupMenuButton<String>(
      icon: const Icon(Icons.more_vert), // Biểu tượng 3 chấm dọc chuyên nghiệp
      onSelected: (String value) async {
        // Xử lý sự kiện khi người dùng bấm vào từng dòng menu
        switch (value) {
          case 'send':
            await controller.handleSendRecord(
              doiTuongId,
              _points,
              _listPaths,
              _inforData,
              _loaiId,
            );
            break;
          case 'sync':
            await controller.handleSyncRecord();
            break;
          case 'edit':
            //final isModifiled =
            await routeTo(
              FormPage.path,
              navigationType: NavigationType.push,
              data: {'formId': formId, 'phieuId': phieuId, 'isEdit': true},
            );
            //if (isModifiled == true && mounted){
            Navigator.pop(context, 'refresh');
            //}

            if (mounted) {
              Navigator.pop(context, 'refresh');
            }
            break;
          case 'delete':
            // Logic hiển thị Dialog xác nhận xóa phiếu
            _showDeleteConfirmDialog(context, phieuId!);
            break;
        }
      },
      itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
        // 1. Menu Gửi (Khóa nếu đang gửi hoặc đã đồng bộ)
        PopupMenuItem<String>(
          value: 'send',
          enabled: !isButtonDisable, // Tự động ẩn/khóa menu khi không thỏa mãn
          child: Row(
            children: [
              Icon(
                Icons.send_rounded,
                color: isButtonDisable ? Colors.grey : Colors.blue,
              ),
              const SizedBox(width: 8),
              Text(_isSending ? 'Đang gửi...' : 'Gửi lên Server'),
            ],
          ),
        ),

        // 2. Menu Đồng bộ (Khóa nếu đã đồng bộ hoặc đang gửi)
        PopupMenuItem<String>(
          value: 'sync',
          enabled: !(_isSynced || _isSending),
          child: Row(
            children: [
              Icon(
                Icons.sync_rounded,
                color: (_isSynced || _isSending)
                    ? Colors.grey
                    : Colors.orange.shade700,
              ),
              const SizedBox(width: 8),
              const Text('Đồng bộ dữ liệu'),
            ],
          ),
        ),

        // Dấu gạch ngang phân cách giữa các nhóm tính năng (Gửi/Đồng bộ vs Sửa/Xóa)
        const PopupMenuDivider(),

        // 3. Menu Chỉnh sửa
        const PopupMenuItem<String>(
          value: 'edit',
          child: Row(
            children: [
              Icon(Icons.edit_note_rounded, color: Colors.teal),
              const SizedBox(width: 8),
              Text('Chỉnh sửa phiếu'),
            ],
          ),
        ),

        // 4. Menu Xóa phiếu
        const PopupMenuItem<String>(
          value: 'delete',
          child: Row(
            children: [
              Icon(Icons.delete_forever_rounded, color: Colors.red),
              const SizedBox(width: 8),
              Text('Xóa phiếu này', style: TextStyle(color: Colors.red)),
            ],
          ),
        ),
      ],
    );
  }

  void _showDeleteConfirmDialog(BuildContext context, int phieuId) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.red),
              SizedBox(width: 8),
              Text("Xác nhận xóa"),
            ],
          ),
          content: const Text(
            "Bạn có chắc chắn muốn xóa toàn bộ kết quả khảo sát và hình ảnh của phiếu này không? Hành động này không thể hoàn tác.",
          ),
          actions: [
            // Nút Hủy
            TextButton(
              onPressed: () => Navigator.pop(dialogContext), // Đóng dialog
              child: const Text("Hủy bỏ", style: TextStyle(color: Colors.grey)),
            ),

            // Nút Xóa dữ liệu
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () async {
                Navigator.pop(dialogContext); // Đóng nhanh dialog trước

                // Gọi hàm xóa từ Controller hoặc Repo của bạn
                bool isDeleted = await controller.handleDeleteRecord(phieuId);

                if (isDeleted) {
                  // Hiển thị thông báo thành công
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Đã xóa phiếu khảo sát thành công."),
                    ),
                  );
                  if (mounted) {
                    Navigator.pop(context);
                  }
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Xóa thất bại, vui lòng thử lại."),
                    ),
                  );
                }
              },
              child: const Text(
                "Xóa dữ liệu",
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildInfoDetailList() {
    if (_inforData.isEmpty) {
      return const Center(
        child: Text("Không có dữ liệu thông tin thuộc tính."),
      );
    }

    // Biến các cặp dữ liệu trong Map thành một mảng danh sách để đưa vào ListView
    final entries = _inforData.entries.toList();

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: entries.length,
      separatorBuilder: (context, index) =>
          const Divider(height: 1, color: Colors.grey),
      itemBuilder: (context, index) {
        final entry = entries[index];

        // Chuẩn hóa chuỗi hiển thị nếu dữ liệu là ngày tháng hoặc trống
        String displayValue = entry.value?.toString() ?? 'Chưa nhập';
        if (displayValue.contains('T') && displayValue.length >= 10) {
          // Mẹo cắt ngắn chuỗi thời gian ISO sang dạng YYYY-MM-DD cho dễ nhìn
          displayValue = displayValue.substring(0, 10);
        }

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Cột bên trái: Tên trường dữ liệu (Key)
              Expanded(
                flex: 4,
                child: Text(
                  entry.key, // Chính là fieldKey (tên cột trong DB)
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.black54,
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Cột bên phải: Giá trị người dùng đã nhập
              Expanded(
                flex: 6,
                child: Text(
                  displayValue,
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  /// Hàm vẽ bản đồ hiển thị kết quả vị trí
  Widget _buildMapDetail() {
    // Lấy điểm đầu tiên làm tâm bản đồ, tránh bản đồ bị nhảy về vị trí mặc định
    LatLng centerPosition = _points.first;

    return FlutterMap(
      options: MapOptions(initialCenter: centerPosition, initialZoom: 16.0),
      children: [
        // Lớp nền bản đồ OpenStreetMap
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.vietgis.survey_app',
        ),

        // TRƯỜNG HỢP 1: VẼ ĐIỂM (POINT)
        if (_loaiId == 'point')
          MarkerLayer(
            markers: _points
                .map(
                  (pt) => Marker(
                    point: pt,
                    width: 40,
                    height: 40,
                    child: const Icon(
                      Icons.location_on,
                      color: Colors.red,
                      size: 35,
                    ),
                  ),
                )
                .toList(),
          ),

        // TRƯỜNG HỢP 2: VẼ ĐƯỜNG (LINE)
        if (_loaiId == 'line')
          PolylineLayer(
            polylines: [
              Polyline(points: _points, color: Colors.blue, strokeWidth: 4.0),
            ],
          ),

        // TRƯỜNG HỢP 3: VẼ VÙNG (POLYGON)
        if (_loaiId == 'polygon')
          PolygonLayer(
            polygons: [
              Polygon(
                points: _points,
                color: Colors.red.withValues(
                  alpha: 0.3,
                ), // Màu nền vùng trong suốt nhẹ
                borderColor: Colors.red,
                borderStrokeWidth: 3.0,
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildImageDetail() {
    if (_listPaths.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.image_not_supported_outlined,
              size: 48,
              color: Colors.grey,
            ),
            SizedBox(height: 8),
            Text(
              "Phiếu khảo sát này không có ảnh đính kèm",
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3, // Hiển thị 3 ảnh trên một hàng
        crossAxisSpacing: 10, // Khoảng cách ngang giữa các ảnh
        mainAxisSpacing: 10, // Khoảng cách dọc giữa các ảnh
        childAspectRatio: 1.0, // Ảnh vuông tỉ lệ 1:1
      ),
      itemCount: _listPaths.length,
      itemBuilder: (context, index) {
        final String path = _listPaths[index];
        final File imageFile = File(path);

        // Kiểm tra phòng hờ nếu file ảnh bị người dùng xóa nhầm trong máy
        if (!imageFile.existsSync()) {
          return Container(
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.broken_image_outlined, color: Colors.grey),
          );
        }

        return GestureDetector(
          onTap: () {
            // 🔍 BẤM ĐỂ XEM ẢNH PHÓNG TO TRÀN MÀN HÌNH
            showDialog(
              context: context,
              builder: (context) => Dialog(
                backgroundColor: Colors.transparent,
                insetPadding: const EdgeInsets.all(10),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    InteractiveViewer(
                      // Hỗ trợ dùng 2 ngón tay thu phóng (Zoom) ảnh
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(imageFile),
                      ),
                    ),
                    Positioned(
                      top: 10,
                      right: 10,
                      child: IconButton(
                        icon: const Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 30,
                        ),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.file(
              imageFile,
              fit: BoxFit.cover, // Cắt ảnh vừa vặn vuông vắn trong ô lưới
              // Hiển thị hiệu ứng chờ khi ảnh đang được nạp từ ổ cứng lên RAM
              frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
                if (wasSynchronouslyLoaded) return child;
                return frame == null
                    ? Container(
                        color: Colors.grey.shade100,
                        child: const Center(
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : child;
              },
            ),
          ),
        );
      },
    );
  }
}
