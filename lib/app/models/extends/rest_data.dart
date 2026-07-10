import 'package:nylo_framework/nylo_framework.dart';

import 'rest_base.dart';
import 'rest_status.dart';

class RestData<T> extends RestBase {
  final T? data;

  RestData({
    String status = ResponseStatus.OK,
    dynamic metadata = 'Truy vấn thông tin thành công',
    this.data,
  }) : super(status: status, metadata: metadata);

  factory RestData.fromJson(
    Map<String, dynamic> json, {
    T Function(dynamic)? fromJsonT,
  }) {
    T? parsedData;
    final jsonData = json['data'] ?? json;

    if (jsonData != null) {
      if (fromJsonT == null) {
        parsedData = jsonData as T?;
      } else if (jsonData is Map<String, dynamic>) {
        parsedData = fromJsonT(jsonData);
      } else if (jsonData is List) {
        NyLogger.error("data is array, please specify as RestPagedData");
      }
    }

    return RestData<T>(
      status: json['status'] as String? ?? ResponseStatus.OK,
      metadata:
          json['metadata'] ??
          json['message'] ??
          'Truy vấn thông tin thành công',
      data: parsedData,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {'status': status, 'metadata': metadata, 'data': data};
  }

  @override
  String toString() {
    return 'RestData<$T>(status: $status, metadata: $metadata, data: $data)';
  }
}
