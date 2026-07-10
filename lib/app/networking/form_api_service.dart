import 'package:survey_app/app/models/response/dynamic_form.dart';

import '../models/extends/rest_data.dart';
import '../models/extends/rest_status.dart';
import '/bootstrap/decoders.dart';
import 'package:nylo_framework/nylo_framework.dart';

import 'api_service.dart';

class FormApiService extends ApiService {
  //FormApiService() : super(decoders: modelDecoders);
  FormApiService() : super();

  //Lấy schema form động của đối tượng
  Future<RestData<DynamicFormResponse>?> getDynamicFormSchema(int id) async {
    return await network(
      request: (request) => request.get('/form/$id'),
      handleSuccess: (response) {
        return RestData<DynamicFormResponse>.fromJson(
          response.rawData,
          fromJsonT: (json) =>
              DynamicFormResponse.fromJson(json as Map<String, dynamic>),
        );
      },
      handleFailure: (error) {
        return RestData<DynamicFormResponse>(
          data: null,
          metadata: error.data,
          status: ResponseStatus.ERROR,
        );
      },
    );
  }
}
