class RestErrorDetail {
  final int? code;
  final String? message;
  final String? type;

  RestErrorDetail({
    this.code,
    this.message,
    this.type,
  });

  factory RestErrorDetail.fromJson(Map<String, dynamic> json) {
    return RestErrorDetail(
      code: json['code'] as int?,
      message: json['message'] as String?,
      type: json['type'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'message': message,
      'type': type,
    };
  }

  @override
  String toString() {
    return 'RestErrorDetail(code: $code, message: $message, type: $type)';
  }
}
