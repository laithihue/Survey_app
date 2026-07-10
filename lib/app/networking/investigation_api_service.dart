import 'package:survey_app/app/networking/api_service.dart';
import 'package:survey_app/bootstrap/decoders.dart';

import '../models/body_params/area_from_lat_lng_.dart';
import '../models/body_params/investigation_result_.dart';
import '../models/body_params/survey_record_.dart';
import '../models/body_params/sync_records_.dart';
import '../models/extends/rest_data.dart';
import '../models/extends/rest_paged_data.dart';
import '../models/extends/rest_status.dart';
import '../models/response/investigation_list.dart';
import '../models/response/progress.dart';
//import '/bootstrap/decoders.dart';

class InvestigationApiService extends ApiService {
  InvestigationApiService() : super();

  //Danh sách kế hoạch điều tra
  Future<RestPagedData<InvestigationListResponse>?> getInvestigationList(
    //InvestigationListParams params,
  ) async {
    return await network(
      request: (request) => request.get('/api/kehoachdieutra/list'),
      handleSuccess: (response) {
        return RestPagedData<InvestigationListResponse>.fromJson(
          response.rawData,
          fromJsonT: (json) => InvestigationListResponse.fromJson(json),
        );
      },
      handleFailure: (error) {
        return RestPagedData<InvestigationListResponse>(
          data: null,
          metadata: error.data,
          status: ResponseStatus.ERROR,
        );
      },
    );
  }

  //Chi tiết kế hoạch
  Future<RestData<InvestigationListResponse>?> getInvestigationDetail(
    int id,
  ) async {
    return await network(
      request: (request) => request.get('/api/kehoachdieutra/$id'),
      handleSuccess: (response) {
        return RestData<InvestigationListResponse>.fromJson(
          response.rawData,
          fromJsonT: (json) => InvestigationListResponse.fromJson(json),
        );
      },
      handleFailure: (error) {
        return RestData<InvestigationListResponse>(
          data: null,
          metadata: error.data,
          status: ResponseStatus.ERROR,
        );
      },
    );
  }

  //Danh sách đối tượng theo kế hoạch
  Future<Map<String, dynamic>?> targetList(String id) async {
    return await network(
      request: (request) => request.get('/api/v2/doituongdieutra/list/{id}'),
      handleSuccess: (response) {
        return response.data;
      },
      handleFailure: (error) {
        return null;
      },
    );
  }

  //Chi tiết 1 đối tượng
  Future<Map<String, dynamic>?> targetDetail(String id) async {
    return await network(
      request: (request) => request.get('/api/v2/doituongdieutra/{id}'),
      handleSuccess: (response) {
        return response.data;
      },
      handleFailure: (error) {
        return null;
      },
    );
  }

  //Gửi 1 bản ghi khảo sát
  Future<RestData<void>?> sendSurveyRecord(SurveyRecordRequest req) async {
    // double? lat, lng;
    // final parsedGeom = data.geometry;
    // if (parsedGeom != null) {
    //   final type = (parsedGeom['type'] as String?)?.toLowerCase();
    //   final coords = parsedGeom['coordinates'];

    //   if (coords != null) {
    //     List<dynamic> firstPoint;
    //     switch (type) {
    //       case 'point':
    //         firstPoint = coords as List<dynamic>;
    //         break;
    //       case 'linestring':
    //         firstPoint = (coords as List<dynamic>).first as List<dynamic>;
    //         break;
    //       case 'polygon':
    //         firstPoint = ((coords as List<dynamic>).first as List<dynamic>)
    //             .first as List<dynamic>;
    //         break;
    //       default:
    //         firstPoint = coords is List ? coords : [];
    //     }

    //     if (firstPoint.length >= 2) {
    //       lng = (firstPoint[0] as num?)?.toDouble();
    //       lat = (firstPoint[1] as num?)?.toDouble();
    //     }
    //   }
    // }

    // Map<String, dynamic> requestBody = {
    //   "doiTuongId": data.doiTuongId,
    //   "location": [
    //     {
    //       "lng": lng,
    //       "lat": lat,
    //       "anh_minh_hoa": data.location.
    //     }
    //   ],
    //   "raw_data": data.parsedData ?? {}
    // };

    return await network(
      request: (request) =>
          request.post('/api/v2/doituongdieutra/record', data: req.toJson()),
      handleSuccess: (response) {
        return RestData<void>(status: ResponseStatus.OK);
      },
      handleFailure: (error) {
        return RestData<void>(
          status: ResponseStatus.ERROR,
          metadata: error.data,
        );
      },
    );
  }

  //Đồng bộ hàng loạt bản ghi offline
  Future<RestPagedData<void>?> syncOfflineRecord(SyncRecordsRequest req) async {
    return await network(
      request: (request) =>
          request.post('/api/v2/doituongdieutra/records', data: req.toJson()),
      handleSuccess: (response) {
        return RestPagedData<void>(status: ResponseStatus.OK);
      },
      handleFailure: (error) {
        return RestPagedData<void>(
          status: ResponseStatus.ERROR,
          metadata: error.data,
        );
      },
    );
  }

  //Lấy thông tin vùng theo tọa độ
  Future<Map<String, dynamic>?> getAreaFromLatLng(
    AreaFromLatLngParams params,
  ) async {
    return await network(
      request: (request) => request.get(
        '/api/Region/getAreaFromLngLat',
        queryParameters: params.toQueryParams(),
      ),
      handleSuccess: (response) {
        return response.data;
      },
      handleFailure: (error) {
        return null;
      },
    );
  }

  //Kết quả điều tra theo dataId
  Future<Map<String, dynamic>?> getInvestigationResult(
    InvestigationResultParams params,
  ) async {
    return await network(
      request: (request) => request.get(
        '/api/v2/doituongdieutra/InvestigationResultByDataId/{dataId}',
        queryParameters: params.toQueryParams(),
      ),
      handleSuccess: (response) {
        return response.data;
      },
      handleFailure: (error) {
        return null;
      },
    );
  }

  //Tiến độ thu thập
  Future<RestData<ProgressResponse>?> getCollectionProgress() async {
    return await network(
      request: (request) => request.get('/api/v2/doituongdieutra/progress'),
      handleSuccess: (response) {
        return RestData<ProgressResponse>.fromJson(
          response.rawData,
          fromJsonT: (json) => ProgressResponse.fromJson(json),
        );
      },
      handleFailure: (error) {
        return RestData<ProgressResponse>(
          data: null,
          metadata: error.data,
          status: ResponseStatus.ERROR,
        );
      },
    );
  }
}

// Future<Map<String, dynamic>?> (
//      req,
//   ) async {
//     return await network(
//       request: (request) =>
//           request.post('', data: req.toJson()),
//       handleSuccess: (response) {
//         return response.data;
//       },
//       handleFailure: (error) {
//         return null;
//       },
//     );
//   }
