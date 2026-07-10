import 'package:survey_app/app/models/response/base_layers.dart';
import 'package:survey_app/bootstrap/decoders.dart';

import '../models/extends/rest_paged_data.dart';
import '../models/extends/rest_status.dart';
import 'api_service.dart';

class BaseLayersApiService extends ApiService {
  //BaseLayersApiService() : super(decoders: modelDecoders);
  BaseLayersApiService() : super();

  Future<RestPagedData<BaseLayersResponse>?> getBaseLayers() async {
    return await network(
      request: (request) => request.get('/layer/baseLayers'),
      handleSuccess: (response) {
        return RestPagedData<BaseLayersResponse>.fromJson(
          response.rawData,
          fromJsonT: (json) => BaseLayersResponse.fromJson(json),
        );
      },
      handleFailure: (error) {
        return RestPagedData<BaseLayersResponse>(
          data: null,
          metadata: error.data,
          status: ResponseStatus.ERROR,
        );
      },
    );
  }
}
