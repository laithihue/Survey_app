import 'package:survey_app/app/models/body_params/change_password_.dart';
import 'package:survey_app/app/models/body_params/update_profile_.dart';

import '../models/body_params/login_.dart';
import '../models/extends/rest_data.dart';
import '../models/extends/rest_status.dart';
import '../models/response/infor_user.dart';
import '../models/response/update_user.dart';
import 'package:dio/dio.dart' as dio;

import 'api_service.dart';

class AuthApiService extends ApiService {
  //AuthApiService() : super(decoders: modelDecoders);
  AuthApiService() : super();

  Future<Map<String, dynamic>?> login(LoginRequest req) async {
    return await network(
      request: (request) => request.post(
        '/connect/token',
        data: dio.FormData.fromMap(req.toJson()),
      ),
      handleSuccess: (response) {
        return response.data;
      },
      handleFailure: (dioException) {
        return {
          "success": false,
          "message":
              dioException.response?.data?['error_description'] ??
              "Đăng nhập thất bại",
        };
      },
    );
  }

  Future<RestData<InforUserResponse>?> getUserInfor() async {
    return await network(
      request: (request) => request.get('/api/user/info'),
      handleSuccess: (response) {
        return RestData<InforUserResponse>.fromJson(
          response.rawData,
          fromJsonT: (json) =>
              InforUserResponse.fromJson(json as Map<String, dynamic>),
        );
      },
      handleFailure: (error) {
        return RestData<InforUserResponse>(
          data: null,
          metadata: error.data,
          status: ResponseStatus.ERROR,
        );
      },
    );
  }

  Future<RestData<UpdateUserResponse>?> updateUser(
    UpdateProfileRequest req,
  ) async {
    return await network(
      request: (request) =>
          request.post('/Usermanager/updateuser', data: req.toJson()),
      handleSuccess: (response) {
        return RestData<UpdateUserResponse>.fromJson(
          response.rawData,
          fromJsonT: (json) =>
              UpdateUserResponse.fromJson(json as Map<String, dynamic>),
        );
      },
      handleFailure: (error) {
        return RestData<UpdateUserResponse>(
          data: null,
          metadata: error.data,
          status: ResponseStatus.ERROR,
        );
      },
    );
  }

  Future<RestData<ChangePasswordRequest>?> changePassword(
    ChangePasswordRequest req,
  ) async {
    return await network(
      request: (request) =>
          request.post('/api/user/changePassword', data: req.toJson()),
      handleSuccess: (response) {
        return RestData<ChangePasswordRequest>.fromJson(
          response.rawData,
          fromJsonT: (json) =>
              ChangePasswordRequest.fromJson(json as Map<String, dynamic>),
        );
      },
      handleFailure: (error) {
        return RestData<ChangePasswordRequest>(
          data: null,
          metadata: error.data,
          status: ResponseStatus.ERROR,
        );
      },
    );
  }
}

/// Example API Request
//   Future<dynamic> fetchData() async {
//     return await network(request: (request) => request.get("/endpoint-path"));
//   }
// }
