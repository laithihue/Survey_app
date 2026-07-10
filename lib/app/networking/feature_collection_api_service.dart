import 'dart:convert';

import 'package:survey_app/app/models/response/feature_collection.dart';

import '../models/extends/rest_data.dart';
import '../models/extends/rest_status.dart';
import '/bootstrap/decoders.dart';
import 'package:nylo_framework/nylo_framework.dart';

import 'api_service.dart';

class FeatureCollectionApiService extends ApiService {
  FeatureCollectionApiService() : super();

  Future<RestData<FeatureCollectionResponse>?> getFeatuteCollection(
    int objectId,
  ) async {
    return await network(
      request: (request) => request.get(
        '/doiTuongDieuTra/features',
        queryParameters: {
          'objectIds': objectId
              .toString(), // Truyền tham số dưới dạng Query Parameter (?objectIds=476)
        },
      ),
      handleSuccess: (response) {
        final payload = response.rawData;

        if (payload is Map<String, dynamic> && payload.containsKey('data')) {
          // 2. Lấy chuỗi String GeoJSON ra
          String? geoJsonString = payload['data'];

          if (geoJsonString != null && geoJsonString.isNotEmpty) {
            // 3. Giải mã chuỗi String thành Map<String, dynamic> chuẩn
            final Map<String, dynamic> cleanJsonMap = jsonDecode(geoJsonString);

            // 4. Khởi tạo model từ Map sạch và bọc lại bằng RestData như thiết kế của bạn
            final modelData = FeatureCollectionResponse.fromJson(cleanJsonMap);

            return RestData<FeatureCollectionResponse>(
              data: modelData,
              status: ResponseStatus.OK, // Hoặc tùy biến trạng thái của bạn
            );
          }
        }

        // return RestData<FeatureCollectionResponse>.fromJson(
        //   response.rawData['data'],
        //   fromJsonT: (json) =>
        //       FeatureCollectionResponse.fromJson(json as Map<String, dynamic>),
        // );
      },
      handleFailure: (error) {
        return RestData<FeatureCollectionResponse>(
          data: null,
          metadata: error.data,
          status: ResponseStatus.ERROR,
        );
      },
    );
  }
}
