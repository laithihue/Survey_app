class UpdateProfileRequest {
  String? id;
  String? username;
  String? fullName;
  String? email;
  String? phoneNumber;
  int? dob;
  String? address;
  String? gender;
  String? avatarPath;
  String? groupId;
  bool? lockoutEnabled;

  UpdateProfileRequest({
    this.id,
    this.username,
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

  Map<String, dynamic> toJson() {
    return {
      "id": id,
      "user_name": username,
      "full_name": fullName,
      "email": email,
      "phone_number": phoneNumber,
      "dob": dob,
      "address": address,
      "gender": gender,
      "avatar_path": avatarPath,
      "group_id": groupId,
      "lockout_enabled": lockoutEnabled,
    };
  }
}
