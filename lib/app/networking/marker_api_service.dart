import 'package:survey_app/app/models/response/marker_response.dart';

import '../models/body_params/investigation_result_.dart';
import '../models/extends/rest_data.dart';
import '../models/extends/rest_status.dart';
import '/bootstrap/decoders.dart';
import 'package:nylo_framework/nylo_framework.dart';

import 'api_service.dart';

class MarkerApiService extends ApiService {
  //MarkerApiService() : super(decoders: modelDecoders);
  MarkerApiService() : super();

  Future<RestData<MarkerResponse>?> getMarker(int params, int dataId) async {
    //params = 478;
    return await network(
      request: (request) => request.get(
        '/InvestigationResults/$dataId',
        //queryParameters: params.toQueryParams(),
        queryParameters: {'doiTuongId': params},
      ),
      handleSuccess: (response) {
        return RestData<MarkerResponse>.fromJson(
          response.rawData,
          fromJsonT: (json) =>
              MarkerResponse.fromJson(json as Map<String, dynamic>),
        );
      },
      handleFailure: (error) {
        return RestData<MarkerResponse>(
          data: null,
          metadata: error.data,
          status: ResponseStatus.ERROR,
        );
      },
    );
  }
}
