class InforUserResponse {
  Info? info;
  UserGroup? userGroup;
  String? userName;
  String? email;
  String? phoneNumber;
  String? avatarPath;
  int? unreadNotificationCount;
  int? resultAddedCount;
  bool? lockoutEnabled;
  bool? notification;

  InforUserResponse({
    this.info,
    this.userGroup,
    this.userName,
    this.email,
    this.phoneNumber,
    this.avatarPath,
    this.unreadNotificationCount,
    this.resultAddedCount,
    this.lockoutEnabled,
    this.notification,
  });

  InforUserResponse.fromJson(Map<String, dynamic> json) {
    info = json['info'] != null ? new Info.fromJson(json['info']) : null;
    userGroup = json['user_group'] != null
        ? new UserGroup.fromJson(json['user_group'])
        : null;
    userName = json['user_name'];
    email = json['email'];
    phoneNumber = json['phone_number'];
    avatarPath = json['avatar_path'];
    unreadNotificationCount = json['unread_notification_count'];
    resultAddedCount = json['result_added_count'];
    lockoutEnabled = json['lockout_enabled'];
    notification = json['notification'];
  }

  get data => null;

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.info != null) {
      data['info'] = this.info!.toJson();
    }
    if (this.userGroup != null) {
      data['user_group'] = this.userGroup!.toJson();
    }
    data['user_name'] = this.userName;
    data['email'] = this.email;
    data['phone_number'] = this.phoneNumber;
    data['avatar_path'] = this.avatarPath;
    data['unread_notification_count'] = this.unreadNotificationCount;
    data['result_added_count'] = this.resultAddedCount;
    data['lockout_enabled'] = this.lockoutEnabled;
    data['notification'] = this.notification;
    return data;
  }
}

class Info {
  String? userId;
  String? address;
  String? fullName;
  int? dob;
  String? gender;
  double? lat;
  double? lng;
  String? region;
  String? location;
  String? note;
  String? phoneNumber;
  String? position;
  String? unit;
  bool? autoCompleteLocation;
  String? dateStr;

  Info({
    this.userId,
    this.address,
    this.fullName,
    this.dob,
    this.gender,
    this.lat,
    this.lng,
    this.region,
    this.location,
    this.note,
    this.phoneNumber,
    this.position,
    this.unit,
    this.autoCompleteLocation,
    this.dateStr,
  });

  Info.fromJson(Map<String, dynamic> json) {
    userId = json['user_id'];
    address = json['address'];
    fullName = json['full_name'];
    dob = json['dob'];
    gender = json['gender'];
    lat = json['lat'];
    lng = json['lng'];
    region = json['region'];
    location = json['location'];
    note = json['note'];
    phoneNumber = json['phone_number'];
    position = json['position'];
    unit = json['unit'];
    autoCompleteLocation = json['auto_complete_location'];
    dateStr = json['date_str'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['user_id'] = this.userId;
    data['address'] = this.address;
    data['full_name'] = this.fullName;
    data['dob'] = this.dob;
    data['gender'] = this.gender;
    data['lat'] = this.lat;
    data['lng'] = this.lng;
    data['region'] = this.region;
    data['location'] = this.location;
    data['note'] = this.note;
    data['phone_number'] = this.phoneNumber;
    data['position'] = this.position;
    data['unit'] = this.unit;
    data['auto_complete_location'] = this.autoCompleteLocation;
    data['date_str'] = this.dateStr;
    return data;
  }
}

class UserGroup {
  String? groupId;
  String? userId;

  UserGroup({this.groupId, this.userId});

  UserGroup.fromJson(Map<String, dynamic> json) {
    groupId = json['group_id'];
    userId = json['user_id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['group_id'] = this.groupId;
    data['user_id'] = this.userId;
    return data;
  }
}
