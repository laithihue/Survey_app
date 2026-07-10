class ChangePasswordRequest {
  String? oldPasswd;
  String? newPasswd;
  String? confirmNewPasswd;

  ChangePasswordRequest({
    this.oldPasswd,
    this.newPasswd,
    this.confirmNewPasswd,
  });

  ChangePasswordRequest.fromJson(Map<String, dynamic> json) {
    oldPasswd = json['OldPasswd'];
    newPasswd = json['NewPasswd'];
    confirmNewPasswd = json['ConfirmNewPasswd'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['OldPasswd'] = this.oldPasswd;
    data['NewPasswd'] = this.newPasswd;
    data['ConfirmNewPasswd'] = this.confirmNewPasswd;
    return data;
  }
}
