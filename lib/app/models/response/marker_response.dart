import 'dart:convert';

import 'package:latlong2/latlong.dart';

class MarkerResponse {
  int? gid;
  int? doituongId;
  int? dataId;
  String? dataJson;

  LatLng? location;
  bool? thuthapLai;
  String? imagePath;
  String? anhMinhHoa;
  String? nhansuId;
  String? nhanSu;
  String? updatedTime;
  String? createdTime;
  String? name;
  Map<String, dynamic>? rawData;

  MarkerResponse({
    this.gid,
    this.doituongId,
    this.dataId,
    this.dataJson,
    this.location,
    this.thuthapLai,
    this.imagePath,
    this.anhMinhHoa,
    this.nhansuId,
    this.nhanSu,
    this.updatedTime,
    this.createdTime,
    this.name,
    this.rawData,
  });

  MarkerResponse.fromJson(Map<String, dynamic> json) {
    gid = json['gid'];
    doituongId = json['doituong_id'];
    dataId = json['data_id'];
    dataJson = json['data_json'];
    //location = json['location'];
    if (dataJson != null && dataJson!.isNotEmpty) {
      try {
        // Giải mã chuỗi dataJson thành Map
        Map<String, dynamic> parsedDataJson = jsonDecode(dataJson!);
        double? lng;
        double? lat;
        // Trích xuất tọa độ dạng String từ hệ GIS
        var xRaw = parsedDataJson['diemks_toado_x'];
        if (xRaw is num) {
          lng = xRaw.toDouble();
        } else if (xRaw is String) {
          lng = double.tryParse(xRaw);
        }

        // 2. Kiểm tra và parse an toàn cho Vĩ độ (Y)
        var yRaw = parsedDataJson['diemks_toado_y'];
        if (yRaw is num) {
          lat = yRaw.toDouble();
        } else if (yRaw is String) {
          lat = double.tryParse(yRaw);
        }

        // 3. Khởi tạo tọa độ nếu cả 2 đều hợp lệ
        if (lat != null && lng != null) {
          location = LatLng(lat, lng);
        }
      } catch (e) {
        print("Lỗi parse dataJson: $e");
        location = null;
      }
    } else {
      location = null;
    }
    //
    thuthapLai = json['thuthap_lai'];
    imagePath = json['image_path'];
    anhMinhHoa = json['anh_minh_hoa'];
    nhansuId = json['nhansu_id'];
    nhanSu = json['nhan_su'];
    updatedTime = json['updated_time'];
    createdTime = json['created_time'];
    name = json['name'];
    rawData = json['raw_data'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['gid'] = this.gid;
    data['doituong_id'] = this.doituongId;
    data['data_id'] = this.dataId;
    data['data_json'] = this.dataJson;
    //data['location'] = this.location;
    data['location'] = this.location != null
        ? {
            'latitude': this.location!.latitude,
            'longitude': this.location!.longitude,
          }
        : null;
    //
    data['thuthap_lai'] = this.thuthapLai;
    data['image_path'] = this.imagePath;
    data['anh_minh_hoa'] = this.anhMinhHoa;
    data['nhansu_id'] = this.nhansuId;
    data['nhan_su'] = this.nhanSu;
    data['updated_time'] = this.updatedTime;
    data['created_time'] = this.createdTime;
    data['name'] = this.name;
    data['raw_data'] = this.rawData;

    return data;
  }
}
