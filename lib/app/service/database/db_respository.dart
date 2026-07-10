import 'dart:convert';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'db_helper.dart';

class DatabaseRepository {
  /// HÀM TỔNG HỢP: Tạo một PHIẾU MỚI hoàn toàn (Không lo ghi đè)
  Future<bool> createNewSurvey({
    required int doiTuongId,
    required String loaiId,
    required List<LatLng> mapPoints,
    required Map<String, dynamic> infoData,
    required List<String> imagePaths,
  }) async {
    try {
      final db = await DatabaseHelper.instance.database;
      // Bước 1: Chèn vào bảng location_result trước để lấy phieuId tự tăng
      List<List<double>> rawCoordinates = mapPoints
          .map((p) => [p.latitude, p.longitude])
          .toList();
      int phieuId = await db.insert('survey_result', {
        // Vì phieu_id là INTEGER PRIMARY KEY nên SQLite tự tăng, ko cần truyền
        'doi_tuong_id': doiTuongId
            .toString(), // Cột này dạng TEXT nên dùng .toString()
        'loai_id': loaiId,
        'coordinates': jsonEncode(rawCoordinates),
        'info_data': jsonEncode(infoData),
        'images_path': jsonEncode(
          imagePaths,
        ), // Lưu mảng path dưới dạng chuỗi JSON
        //'updated_at': DateTime.now().toIso8601String(),
        'updated_at': DateFormat(
          "yyyy-MM-dd' 'HH:mm:ss",
          "vi_VN",
        ).format(DateTime.now()),
      });

      if (phieuId > 0) {
        print("Lưu vị trí thành công! Tạo được phiếu ID: $phieuId");
        return true;
      }

      return false;
    } catch (e) {
      print("Lỗi khi tạo phiếu khảo sát mới: $e");
      return false;
    }
  }

  /// Hàm lấy DANH SÁCH sơ bộ các phiếu của 1 đối tượng để hiện lên ListTile
  Future<List<Map<String, dynamic>>> getSurveyListByObject(
    int doiTuongId,
  ) async {
    try {
      final db = await DatabaseHelper.instance.database;
      // Lấy phieu_id và ngày giờ lưu để hiển thị danh sách
      return await db.query(
        'survey_result',
        columns: ['phieu_id', 'updated_at'],
        where: 'doi_tuong_id = ?',
        whereArgs: [doiTuongId],
        orderBy: 'phieu_id DESC', // Phiếu mới tạo xếp lên đầu
      );
    } catch (e) {
      print("Lỗi khi lấy danh sách phiếu: $e");
      return [];
    }
  }

  Future<Map<String, dynamic>?> getSurveyResultByPhieu(int phieuId) async {
    try {
      final db = await DatabaseHelper.instance.database;

      List<Map<String, dynamic>> maps = await db.query(
        'survey_result',
        where: 'phieu_id = ?',
        whereArgs: [phieuId],
      );

      if (maps.isEmpty) return null; // Phiếu không tồn tại
      final row = maps.first;
      return {
        'phieu_id': row['phieu_id'],
        'doi_tuong_id': row['doi_tuong_id'],
        'loai_id': row['loai_id'],
        'coordinates': row['coordinates'], // Tí nữa ra ngoài parse LatLng sau
        'info_data': row['info_data'] != null
            ? jsonDecode(row['info_data'] as String)
            : null,

        // Sửa lỗi _UnmodifiableUint8ArrayView và lấy mảng ảnh sạch luôn:
        'images': row['images_path'] != null
            ? (jsonDecode(row['images_path'] as String) as List).cast<String>()
            : [],
        'updated_at': row['updated_at'],
        'is_synced': row['is_synced'],
      };
    } catch (e) {
      print("Lỗi khi lấy chi tiết phiếu $phieuId: $e");
      return null;
    }
  }

  Future<void> updateSyncStatus(int phieuId) async {
    try {
      final db = await DatabaseHelper.instance.database;
      await db.update(
        'survey_result', // Cập nhật ở bảng trạng thái riêng này
        {'is_synced': 1},
        where: 'phieu_id = ?',
        whereArgs: [phieuId],
      );
    } catch (e) {
      print("Lỗi khi đồng bộ phiếu $phieuId: $e");
      return null;
    }
  }

  Future<List<Map<String, dynamic>>?> getUnsyncedSurveys() async {
    try {
      final db = await DatabaseHelper.instance.database;
      final List<Map<String, dynamic>> response = await db.query(
        'survey_result',
        where: 'is_synced = ?',
        whereArgs: [0], // 0 nghĩa là chưa đồng bộ (offline)
      );
      return response;
    } catch (e) {
      print("Lỗi khi đồng bộ phiếu: $e");
      return null;
    }
  }

  Future<bool> deleteSurveyResult(int phieuId) async {
    try {
      final db = await DatabaseHelper.instance.database;

      // 1. Lấy thông tin phiếu trước khi xóa để thu thập danh sách tệp ảnh
      final List<Map<String, dynamic>> maps = await db.query(
        'survey_result',
        where: 'phieu_id = ?',
        whereArgs: [phieuId],
      );

      if (maps.isNotEmpty) {
        final surveyData = maps.first;

        // 2. XÓA CÁC FILE ẢNH VẬT LÝ TRÊN MÁY (Nếu có)
        if (surveyData['image_path'] != null) {
          try {
            // Giải mã chuỗi JSON chứa danh sách tên file ảnh
            List<dynamic> fileNames = jsonDecode(
              surveyData['image_path'] as String,
            );
            final Directory appDocumentsDir =
                await getApplicationDocumentsDirectory();

            for (String fileName in fileNames) {
              // Nối đường dẫn tuyệt đối hiện tại để tìm file
              String absolutePath = p.join(appDocumentsDir.path, fileName);
              File imageFile = File(absolutePath);

              // Nếu file tồn tại thì xóa đi để sạch bộ nhớ máy
              if (imageFile.existsSync()) {
                await imageFile.delete();
                print("-> Đã xóa file ảnh vật lý: $fileName");
              }
            }
          } catch (e) {
            print("Lỗi khi xóa tệp tin ảnh: $e");
            // Vẫn tiếp tục chạy xuống dưới để xóa dữ liệu DB, không để lỗi ảnh làm nghẽn
          }
        }
      }

      // 3. XÓA BẢN GHI TRONG SQLITE
      int count = await db.delete(
        'survey_result',
        where: 'phieu_id = ?',
        whereArgs: [phieuId],
      );

      print("Đã xóa thành công phiếu ID: $phieuId khỏi SQLite.");
      return count > 0; // Trả về true nếu xóa thành công ít nhất 1 dòng
    } catch (e) {
      print("Lỗi khi chạy hàm deleteSurveyResult: $e");
      return false;
    }
  }

  /// HÀM TỔNG HỢP: Cập nhật lại 1 phiếu ĐÃ TỒN TẠI (chỉnh sửa phiếu),
  /// giữ nguyên phieu_id, không tạo bản ghi mới.
  Future<bool> updateSurveyResult({
    required int phieuId,
    required int doiTuongId,
    required String loaiId,
    required List<LatLng> mapPoints,
    required Map<String, dynamic> infoData,
    required List<String> imagePaths,
  }) async {
    try {
      final db = await DatabaseHelper.instance.database;

      List<List<double>> rawCoordinates = mapPoints
          .map((p) => [p.latitude, p.longitude])
          .toList();

      int count = await db.update(
        'survey_result',
        {
          // Giữ đúng convention hiện có: doi_tuong_id lưu dạng TEXT (.toString())
          'doi_tuong_id': doiTuongId.toString(),
          'loai_id': loaiId,
          'coordinates': jsonEncode(rawCoordinates),
          'info_data': jsonEncode(infoData),
          'images_path': jsonEncode(imagePaths),
          //'updated_at': DateTime.now().toIso8601String(),
          // Vừa sửa đổi nội dung -> coi như chưa đồng bộ lại với server
          'updated_at': DateFormat(
            "dd-MM-yyyy' 'HH:mm:ss",
            "vi_VN",
          ).format(DateTime.now()),
          'is_synced': 0,
        },
        where: 'phieu_id = ?',
        whereArgs: [phieuId],
      );

      if (count > 0) {
        print("Cập nhật phiếu thành công! Phiếu ID: $phieuId");
        return true;
      }
      return false;
    } catch (e) {
      print("Lỗi khi cập nhật phiếu khảo sát $phieuId: $e");
      return false;
    }
  }
}
