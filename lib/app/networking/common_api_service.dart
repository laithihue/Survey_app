import 'package:image_picker/image_picker.dart';
import 'package:survey_app/app/models/extends/rest_paged_data.dart';
import 'package:survey_app/bootstrap/decoders.dart';
import '../models/body_params/notification_list_.dart';
import '../models/body_params/upload_images_.dart';
import '../models/extends/rest_data.dart';
import '../models/extends/rest_status.dart';
import '../models/response/notification.dart';
import 'package:nylo_framework/nylo_framework.dart';

import 'api_service.dart';

class CommonApiService extends ApiService {
  //CommonApiService() : super(decoders: modelDecoders);
  CommonApiService() : super();

  //Upload ảnh minh họa
  Future<void> uploadImage(XFile filePath) async {
    MultipartFile multipartFile = await MultipartFile.fromFile(
      filePath.path,
      filename: filePath.name,
    );
    FormData formData = FormData.fromMap({"chunkContent": multipartFile});

    return await network(
      request: (request) async {
        return await request.post('/_upload/images', data: formData);
      },
      handleSuccess: (response) {
        final body = response.data as Map<String, dynamic>;
        return RestData<String>(
          data: body['data'] as String?,
          status: body['status'],
        );
      },
      handleFailure: (error) {
        print("=== Upload error: $error ===");
        throw Exception(
          "Upload ảnh thất bại do lỗi mạng hoặc cấu trúc request",
        );
      },
    );
  }
  // Future<RestData<String>?> uploadImage(UploadImagesRequest req) async {
  //   return await network(
  //     request: (request) async {
  //       return await request.post(
  //         '/_upload/images',
  //         data: req.toFormData(),
  //         // options: Options(
  //         //   //contentType: 'multipart/form-data'
  //         //   contentType: 'image/jpeg',
  //         // ),
  //       );
  //     },
  //     handleSuccess: (response) {
  //       final body = response.data as Map<String, dynamic>;
  //       return RestData<String>(
  //         data: body['data'] as String?,
  //         status: body['status'],
  //       );
  //     },
  //     handleFailure: (error) {
  //       print("=== Upload error: $error ===");
  //       throw Exception(
  //         "Upload ảnh thất bại do lỗi mạng hoặc cấu trúc request",
  //       );
  //     },
  //   );
  // }

  //Lấy ảnh theo tên file
  Future<String?> getImageUrl(String fileName) async {
    return await network(
      request: (request) => request.get('/_images/{filename}'),
      handleSuccess: (response) {
        final body = response.data as Map<String, dynamic>;
        return RestData<String>(
          data: body['data'] as String?,
          //status: body['status'],
        );
      },
      handleFailure: (error) {
        print("=== Upload error: $error ===");
        return null;
      },
    );
  }

  //Danh sách thông báo
  Future<RestPagedData<NotificationListResponse>?> getNotificationList(
    NotificationListParams params,
  ) async {
    return await network(
      request: (request) => request.get(
        '/api/fnotification/list',
        queryParameters: params.toQueryParams(),
      ),
      handleSuccess: (response) {
        return RestPagedData<NotificationListResponse>.fromJson(
          response.rawData,
          fromJsonT: (json) => NotificationListResponse.fromJson(json),
        );
      },
      handleFailure: (error) {
        return RestPagedData<NotificationListResponse>(
          data: null,
          metadata: error.data,
          status: ResponseStatus.ERROR,
        );
      },
    );
  }

  //Đánh dấu đã đọc 1 thông báo
  Future<RestData<void>?> readNotification(int id) async {
    return await network<RestData<void>>(
      request: (request) => request.get('/api/fnotification/read/$id'),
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

  //Đánh dấu đã xem tất cả thông báo
  Future<RestData<void>?> seenAllNotification() async {
    return await network(
      request: (request) => request.post('/api/fnotification/seen'),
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
}
