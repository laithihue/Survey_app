class NotificationListResponse {
  int? id;
  bool? isRead;
  bool? seen;
  bool? isExpirated;
  String? name;
  String? content;
  int? sentAt;
  String? type;
  String? url;
  String? appUrl;
  int? iconType;
  String? data;
  String? createdAtString;
  String? userId;
  String? deviceToken;
  String? existCondition;
  String? sameProcedureCondition;

  NotificationListResponse({
    this.id,
    this.isRead,
    this.seen,
    this.isExpirated,
    this.name,
    this.content,
    this.sentAt,
    this.type,
    this.url,
    this.appUrl,
    this.iconType,
    this.data,
    this.createdAtString,
    this.userId,
    this.deviceToken,
    this.existCondition,
    this.sameProcedureCondition,
  });

  NotificationListResponse.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    isRead = json['is_read'];
    seen = json['seen'];
    isExpirated = json['is_expirated'];
    name = json['name'];
    content = json['content'];
    sentAt = json['sent_at'];
    type = json['type'];
    url = json['url'];
    appUrl = json['app_url'];
    iconType = json['icon_type'];
    data = json['data'];
    createdAtString = json['created_at_string'];
    userId = json['user_id'];
    deviceToken = json['device_token'];
    existCondition = json['exist_condition'];
    sameProcedureCondition = json['same_procedure_condition'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['is_read'] = this.isRead;
    data['seen'] = this.seen;
    data['is_expirated'] = this.isExpirated;
    data['name'] = this.name;
    data['content'] = this.content;
    data['sent_at'] = this.sentAt;
    data['type'] = this.type;
    data['url'] = this.url;
    data['app_url'] = this.appUrl;
    data['icon_type'] = this.iconType;
    data['data'] = this.data;
    data['created_at_string'] = this.createdAtString;
    data['user_id'] = this.userId;
    data['device_token'] = this.deviceToken;
    data['exist_condition'] = this.existCondition;
    data['same_procedure_condition'] = this.sameProcedureCondition;
    return data;
  }
}
