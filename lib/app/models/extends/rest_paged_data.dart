import 'package:nylo_framework/nylo_framework.dart';
import 'rest_base.dart';
import 'rest_status.dart';

class RestPagedData<T> extends RestBase {
  final List<T>? data;
  final int? draw;
  final int? totalPages;
  final int? recordsFiltered;
  final int? recordsTotal;
  RestPagedData({
    String status = ResponseStatus.OK,
    dynamic metadata = 'Truy vấn thông tin thành công',
    this.data,
    this.draw,
    this.totalPages,
    this.recordsFiltered,
    this.recordsTotal,
  }) : super(status: status, metadata: metadata);

  factory RestPagedData.fromJson(
    Map<String, dynamic> json, {
    T Function(dynamic)? fromJsonT,
  }) {
    List<T>? parsedData;
    final jsonData = json['data'] ?? json;

    if (jsonData != null) {
      if (fromJsonT == null) {
        parsedData = jsonData;
      } else if (jsonData is Map<String, dynamic>) {
        NyLogger.error("data is Map, please specify as RestData");
      } else if (jsonData is List) {
        parsedData = jsonData.map((element) {
          return fromJsonT(element);
        }).toList();
      }
    }

    return RestPagedData<T>(
      status: json['status'] as String? ?? ResponseStatus.OK,
      metadata: json['metadata'] ?? 'Truy vấn thông tin thành công',
      draw: json['draw'],
      totalPages: json['totalPages'],
      recordsFiltered: json['recordsFiltered'],
      recordsTotal: json['recordsTotal'],
      data: parsedData,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {'status': status, 'metadata': metadata, 'data': data};
  }

  @override
  String toString() {
    return 'RestPagedData<$T>(status: $status, metadata: $metadata, data: $data)';
  }
}
