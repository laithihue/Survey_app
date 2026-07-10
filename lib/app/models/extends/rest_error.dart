import 'rest_base.dart';
import 'rest_error_detail.dart';

class RestError extends RestBase {
  final List<RestErrorDetail> errors;

  RestError({
    String status = 'ResponseStatus.ERROR',
    dynamic metadata,
    required this.errors,
  }) : super(status: status, metadata: metadata);

  factory RestError.fromJson(Map<String, dynamic> json) {
    List<RestErrorDetail> errorsList = [];

    if (json['errors'] is List) {
      // Case 1: errors is an array of error objects
      // Example: [{"code": 400, "message": "Error 1"}, {"code": 400, "message": "Error 2"}]
      final errors = json['errors'] as List<dynamic>?;
      errorsList = errors
              ?.map((e) => RestErrorDetail.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [];
    } else if (json['errors'] is Map) {
      // Case 2: errors is a map of field names to error message arrays
      // Example: {"Password": ["The Password field is required."], "Username": ["The Username field is required."]}
      final errorsMap = json['errors'] as Map<String, dynamic>;
      final statusCode = json['status'] as int? ?? 400;

      errorsMap.forEach((fieldName, messages) {
        if (messages is List) {
          for (var message in messages) {
            errorsList.add(RestErrorDetail(
              code: statusCode,
              message: message.toString(),
              type: fieldName, // Use field name as type
            ));
          }
        } else if (messages is String) {
          errorsList.add(RestErrorDetail(
            code: statusCode,
            message: messages,
            type: fieldName,
          ));
        }
      });
    } else {
      errorsList.add(RestErrorDetail(
        code: 401,
        message: json['error_description'],
      ));
    }

    return RestError(
      status: json['status']?.toString() ?? 'ResponseStatus.ERROR',
      metadata:
          json['metadata'] ?? json['title'], // Use title as fallback metadata
      errors: errorsList,
    );
  }

  @override
  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'metadata': metadata,
      'errors': errors.map((e) => e.toJson()).toList(),
    };
  }

  /// Get the first error message, or a default message if no errors exist
  String get firstErrorMessage {
    if (errors.isEmpty) {
      return 'Có lỗi trong quá trình xử lý';
    }
    return errors.first.message ?? 'Có lỗi trong quá trình xử lý';
  }

  /// Get all error messages concatenated
  String get allErrorMessages {
    if (errors.isEmpty) {
      return 'Có lỗi trong quá trình xử lý';
    }
    return errors
        .map((e) => e.message ?? '')
        .where((m) => m.isNotEmpty)
        .join('\n');
  }

  /// Get the first error code
  int? get firstErrorCode {
    if (errors.isEmpty) return null;
    return errors.first.code;
  }

  @override
  String toString() {
    return 'RestError(status: $status, metadata: $metadata, errors: $errors)';
  }
}
