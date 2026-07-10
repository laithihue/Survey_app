import '../app/networking/feature_collection_api_service.dart';
import '../app/networking/marker_api_service.dart';
import '/app/models/response/marker_response.dart';
import '../app/networking/base_layers_api_service.dart';
import '/app/controllers/form_controller.dart';
import '/app/controllers/survey_result_controller.dart';
import 'package:survey_app/app/networking/form_api_service.dart';

import '../app/networking/auth_api_service.dart';
import '../app/networking/common_api_service.dart';
import '/app/models/survey/survey_result.dart';
import '../app/networking/investigation_api_service.dart';

import '/app/controllers/auth/login_controller.dart';
import '/app/controllers/home_controller.dart';
import '/app/models/user.dart';

/* Model Decoders
|--------------------------------------------------------------------------
| Model decoders are used in 'app/networking/' for morphing json payloads
| into Models.
|
| Learn more https://nylo.dev/docs/7.x/decoders#model-decoders
|-------------------------------------------------------------------------- */

final Map<Type, dynamic> modelDecoders = {
  Map<String, dynamic>: (data) => Map<String, dynamic>.from(data),

  List<User>: (data) =>
      List.from(data).map((json) => User.fromJson(json)).toList(),
  //
  User: (data) => User.fromJson(data),

  List<SurveyResult>: (data) =>
      List.from(data).map((json) => SurveyResult.fromJson(json)).toList(),

  SurveyResult: (data) => SurveyResult.fromJson(data),

  List<MarkerResponse>: (data) =>
      List.from(data).map((json) => MarkerResponse.fromJson(json)).toList(),

  MarkerResponse: (data) => MarkerResponse.fromJson(data),
};

/* API Decoders
| -------------------------------------------------------------------------
| API decoders are used when you need to access an API service using the
| 'api' helper. E.g. api<MyApiService>((request) => request.fetchData());
|
| Learn more https://nylo.dev/docs/7.x/decoders#api-decoders
|-------------------------------------------------------------------------- */

final Map<Type, dynamic> apiDecoders = {
  //ApiService: () => ApiService(),
  AuthApiService: () => AuthApiService(),
  InvestigationApiService: () => InvestigationApiService(),
  FormApiService: () => FormApiService(),
  CommonApiService: () => CommonApiService(),
  BaseLayersApiService: () => BaseLayersApiService(),

  MarkerApiService: () => MarkerApiService(),
  FeatureCollectionApiService: () => FeatureCollectionApiService(),
  // FeatureCollectionResponse: (data) {
  //   final decoded = jsonDecode(data);
  //   return FeatureCollectionResponse.fromJson(decoded);
  // },
};

/* Controller Decoders
| -------------------------------------------------------------------------
| Controller are used in pages.
|
| Learn more https://nylo.dev/docs/7.x/controllers
|-------------------------------------------------------------------------- */
final Map<Type, dynamic> controllers = {
  HomeController: () => HomeController(),

  // ...
  LoginController: () => LoginController(),

  SurveyResultController: () => SurveyResultController(),

  FormController: () => FormController(),
};
