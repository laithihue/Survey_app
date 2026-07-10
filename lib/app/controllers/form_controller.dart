import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';
import 'package:nylo_framework/nylo_framework.dart';
import 'package:path/path.dart' as p;

import '../models/body_params/survey_record_.dart';
import '../models/body_params/sync_records_.dart';
import '../models/extends/rest_data.dart';
import '../networking/common_api_service.dart';
import '../networking/investigation_api_service.dart';
import '../service/database/db_respository.dart';
import '/app/controllers/controller.dart';
import 'package:flutter/widgets.dart';

class FormController extends Controller {
  @override
  construct(BuildContext context) async {
    super.construct(context);
  }

  final DatabaseRepository _repo = DatabaseRepository();

  // 1. Dữ liệu tạm thời lưu trữ từ 3 Tab con
  Map<String, dynamic> infoData = {};
  List<LatLng> mapPoints = [];
  List<String> imagePaths = [];
  int phieuId = 0;
  String loaiId = '';

  void loadInitialData(Map<String, dynamic> row) {
    phieuId = row['phieu_id'] as int? ?? 0;

    infoData = row['info_data'] != null
        ? Map<String, dynamic>.from(row['info_data'])
        : {};

    final String? coordinatesRaw = row['coordinates'] as String?;
    if (coordinatesRaw != null && coordinatesRaw.isNotEmpty) {
      final List<dynamic> decoded = jsonDecode(coordinatesRaw);
      mapPoints = decoded
          .map(
            (c) => LatLng((c[0] as num).toDouble(), (c[1] as num).toDouble()),
          )
          .toList();
    } else {
      mapPoints = [];
    }

    imagePaths = row['images'] != null ? List<String>.from(row['images']) : [];
  }

  /// Hàm được gọi khi ấn nút LƯU ở Widget cha
  Future<bool> handleSaveOffline({
    required int doiTuongId,
    required String loaiId,
  }) async {
    // Gọi hàm lưu vào Database đã viết ở các bước trước
    bool isSuccess = await _repo.createNewSurvey(
      doiTuongId: doiTuongId,
      loaiId: loaiId,
      mapPoints: mapPoints,
      infoData: infoData,
      imagePaths: imagePaths,
    );

    return isSuccess;
  }

  Future<bool> handleSaveOnline({
    required int doiTuongId,
    required String loaiId,
  }) async {
    uploadAllImages(imagePaths);
    bool isSuccess = await _repo.createNewSurvey(
      doiTuongId: doiTuongId,
      loaiId: loaiId,
      mapPoints: mapPoints,
      infoData: infoData,
      imagePaths: imagePaths,
      //imagePath: imagePaths,
    );
    handleSendRecord(doiTuongId, mapPoints, imagePaths, infoData, loaiId);
    return isSuccess;
  }

  Future<List<String>> uploadAllImages(List<String> localPaths) async {
    List<String> uploadedImageNames = [];
    try {
      for (String path in localPaths) {
        if (path.isEmpty) continue;

        final XFile imageFile = XFile(path);
        //var req = UploadImagesRequest(imageFile: imageFile);
        RestData<String> response = await api<CommonApiService>(
          (request) => request.uploadImage(imageFile),
        );
        if (response.data != null) {
          uploadedImageNames.add(response.data!);
        }
      }
      return uploadedImageNames;
    } catch (e) {
      print("Lỗi khi upload ảnh: $e");
      return [];
    }
  }

  Future<void> handleSendRecord(
    int doiTuongId,
    List<LatLng> mapPoints,
    List<String> imagePaths,
    Map<String, dynamic> infoData,
    String loaiId,
    //List<String> imagePath,
  ) async {
    try {
      List<String> imagePath = await uploadAllImages(imagePaths);

      final req = SurveyRecordRequest(
        doiTuongId: doiTuongId,
        location: mapPoints
            .map(
              (latLng) => {
                "lng": latLng.longitude,
                "lat": latLng.latitude,
                //"anh_minh_hoa": base64String,
                "anh_minh_hoa": imagePath.isNotEmpty
                    ? imagePath.map((path) => p.basename(path)).join(",")
                    : "",
              },
            )
            .toList(),

        rawData: infoData,

        geometry: generateGeoJsonGeometry(mapPoints),
      );
      print(jsonEncode(req.toJson()));
      await api<InvestigationApiService>(
        (request) => request.sendSurveyRecord(req),
      );
      showToastSuccess(description: "Gửi bản ghi thành công");
      // setState(() {
      //   _isSending = true;
      // });
      await _repo.updateSyncStatus(phieuId);

      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      await LocalNotification.requestPermissions();
      await LocalNotification(
            title: "Thành công🎉",
            body: "Bản ghi đối tượng số $doiTuongId đã được gửi lên hệ thống.",
          )
          .addId(
            DateTime.now().millisecondsSinceEpoch ~/ 1000,
          ) // Thiết lập ID duy nhất
          .send();
    } catch (e) {
      print("Lỗi hệ thống khi gửi: $e");

      await LocalNotification.sendNotification(
        title: "Gửi thất bại ❌",
        body: "Đã xảy ra lỗi khi gửi dữ liệu. Vui lòng thử lại sau.",
      );
    }
  }

  Future<void> handleSyncRecord() async {
    try {
      List<Map<String, dynamic>>? req = await _repo.getUnsyncedSurveys();
      if (req!.isEmpty) {
        print("Không có dữ liệu nào cần đồng bộ!");
        return;
      }
      final requestBody = SyncRecordsRequest(listSurveyResult: req);
      print(requestBody.toJson());
      await api<InvestigationApiService>(
        (request) => request.syncOfflineRecord(requestBody),
      );
      showToastSuccess(description: "Đồng bộ bản ghi thành công");
      for (var phieu in req) {
        int phieuId = phieu['phieu_id'];
        await _repo.updateSyncStatus(phieuId);
      }
    } catch (e) {
      print("Lỗi hệ thống khi đồng bộ: $e");
    }
  }

  Future<bool> handleDeleteRecord(int phieuId) async {
    bool isSuccess = await _repo.deleteSurveyResult(phieuId);
    return isSuccess;
  }

  Future<bool> handleUpdateOffline({
    required int phieuId,
    required int doiTuongId,
    required String loaiId,
  }) async {
    bool isSuccess = await _repo.updateSurveyResult(
      phieuId: phieuId,
      doiTuongId: doiTuongId,
      loaiId: loaiId,
      mapPoints: mapPoints,
      infoData: infoData,
      imagePaths: imagePaths,
    );
    return isSuccess;
  }

  Future<bool> handleUpdateOnline({
    required int phieuId,
    required int doiTuongId,
    required String loaiId,
  }) async {
    bool isSuccess = await _repo.updateSurveyResult(
      phieuId: phieuId,
      doiTuongId: doiTuongId,
      loaiId: loaiId,
      mapPoints: mapPoints,
      infoData: infoData,
      imagePaths: imagePaths,
    );
    await handleSendRecord(doiTuongId, mapPoints, imagePaths, infoData, loaiId);
    return isSuccess;
  }

  Map<String, dynamic>? generateGeoJsonGeometry(List<LatLng> points) {
    if (points.isEmpty) return null;

    // 1. Nếu chỉ có 1 điểm -> Là dạng Điểm (Point)
    if (points.length == 1) {
      return {
        "type": "Point",
        "coordinates": [points.first.longitude, points.first.latitude],
      };
    }

    // 2. Nếu điểm đầu và điểm cuối trùng nhau (hoặc bạn quy ước ứng dụng tự đóng vùng) -> Là Vùng (Polygon)
    // Lưu ý: Chuẩn GeoJSON Polygon yêu cầu mảng tọa độ bọc trong một mảng nữa [[lng, lat], [lng, lat], ...]
    bool isClosed =
        points.first.latitude == points.last.latitude &&
        points.first.longitude == points.last.longitude;

    if (isClosed && points.length >= 4) {
      // Một polygon hợp lệ cần tối thiểu 4 điểm (điểm 4 trùng điểm 1)
      return {
        "type": "Polygon",
        "coordinates": [
          points.map((p) => [p.longitude, p.latitude]).toList(),
        ],
      };
    }

    // 3. Các trường hợp còn lại (nhiều điểm nhưng không khép kín) -> Là Đường (LineString)
    return {
      "type": "Line",
      "coordinates": points.map((p) => [p.longitude, p.latitude]).toList(),
    };
  }
}
