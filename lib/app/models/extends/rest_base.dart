import 'rest_status.dart';

class RestBase {
  final String status;
  final dynamic metadata;

  RestBase({
    required this.status,
    this.metadata,
  });

  bool get isSuccess => status == ResponseStatus.OK;
  bool get isError => status == ResponseStatus.ERROR;

  factory RestBase.fromJson(Map<String, dynamic> json) {
    return RestBase(
      status: json['status'] as String? ?? ResponseStatus.ERROR,
      metadata: json['metadata'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'status': status,
      'metadata': metadata,
    };
  }

  @override
  String toString() {
    return 'RestBase(status: $status, metadata: $metadata)';
  }
}
