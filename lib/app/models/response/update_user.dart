class UpdateUserResponse {
  int? id;
  String? userName;
  String? fullName;
  String? email;
  String? phoneNumber;
  String? dob;
  String? address;
  int? gender;
  String? avatarPath;
  int? groupId;
  bool? lockoutEnabled;

  UpdateUserResponse({
    this.id,
    this.userName,
    this.fullName,
    this.email,
    this.phoneNumber,
    this.dob,
    this.address,
    this.gender,
    this.avatarPath,
    this.groupId,
    this.lockoutEnabled,
  });

  UpdateUserResponse.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userName = json['user_name'];
    fullName = json['full_name'];
    email = json['email'];
    phoneNumber = json['phone_number'];
    dob = json['dob'];
    address = json['address'];
    gender = json['gender'];
    avatarPath = json['avatar_path'];
    groupId = json['group_id'];
    lockoutEnabled = json['lockout_enabled'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['user_name'] = this.userName;
    data['full_name'] = this.fullName;
    data['email'] = this.email;
    data['phone_number'] = this.phoneNumber;
    data['dob'] = this.dob;
    data['address'] = this.address;
    data['gender'] = this.gender;
    data['avatar_path'] = this.avatarPath;
    data['group_id'] = this.groupId;
    data['lockout_enabled'] = this.lockoutEnabled;
    return data;
  }
}
