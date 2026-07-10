import '../survey/survey_result.dart';

class InvestigationListResponse {
  int? id;
  String? name;
  String? shortName;
  String? description;
  String? userId;
  int? duanId;
  User? user;
  Duan? duan;
  List<DsNhansu>? dsNhansu;
  List<String>? listNhansu;
  List<DsThietbi>? dsThietbi;
  List<String>? listThietbi;
  List<DsDoituong>? dsDoituong;

  InvestigationListResponse({
    this.id,
    this.name,
    this.shortName,
    this.description,
    this.userId,
    this.duanId,
    this.user,
    this.duan,
    this.dsNhansu,
    this.listNhansu,
    this.dsThietbi,
    this.listThietbi,
    this.dsDoituong,
  });

  InvestigationListResponse.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    shortName = json['short_name'];
    description = json['description'];
    userId = json['user_id'];
    duanId = json['duan_id'];
    user = json['user'] != null ? new User.fromJson(json['user']) : null;
    duan = json['duan'] != null ? new Duan.fromJson(json['duan']) : null;
    if (json['ds_nhansu'] != null) {
      dsNhansu = <DsNhansu>[];
      json['ds_nhansu'].forEach((v) {
        dsNhansu!.add(new DsNhansu.fromJson(v));
      });
    }
    listNhansu = json['list_nhansu'].cast<String>();
    if (json['ds_thietbi'] != null) {
      dsThietbi = <DsThietbi>[];
      json['ds_thietbi'].forEach((v) {
        dsThietbi!.add(new DsThietbi.fromJson(v));
      });
    }
    listThietbi = json['list_thietbi'].cast<String>();
    if (json['ds_doituong'] != null) {
      dsDoituong = <DsDoituong>[];
      json['ds_doituong'].forEach((v) {
        dsDoituong!.add(new DsDoituong.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['short_name'] = this.shortName;
    data['description'] = this.description;
    data['user_id'] = this.userId;
    data['duan_id'] = this.duanId;
    if (this.user != null) {
      data['user'] = this.user!.toJson();
    }
    if (this.duan != null) {
      data['duan'] = this.duan!.toJson();
    }
    if (this.dsNhansu != null) {
      data['ds_nhansu'] = this.dsNhansu!.map((v) => v.toJson()).toList();
    }
    data['list_nhansu'] = this.listNhansu;
    if (this.dsThietbi != null) {
      data['ds_thietbi'] = this.dsThietbi!.map((v) => v.toJson()).toList();
    }
    data['list_thietbi'] = this.listThietbi;
    if (this.dsDoituong != null) {
      data['ds_doituong'] = this.dsDoituong!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class User {
  String? id;
  String? userName;
  String? email;
  String? phoneNumber;
  String? avatarPath;
  Info? info;

  User({
    this.id,
    this.userName,
    this.email,
    this.phoneNumber,
    this.avatarPath,
    this.info,
  });

  User.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userName = json['user_name'];
    email = json['email'];
    phoneNumber = json['phone_number'];
    avatarPath = json['avatar_path'];
    info = json['info'] != null ? new Info.fromJson(json['info']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['user_name'] = this.userName;
    data['email'] = this.email;
    data['phone_number'] = this.phoneNumber;
    data['avatar_path'] = this.avatarPath;
    if (this.info != null) {
      data['info'] = this.info!.toJson();
    }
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

class Duan {
  int? id;
  String? maDuan;
  String? tenDuan;
  String? moTa;

  Duan({this.id, this.maDuan, this.tenDuan, this.moTa});

  Duan.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    maDuan = json['ma_duan'];
    tenDuan = json['ten_duan'];
    moTa = json['mo_ta'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['ma_duan'] = this.maDuan;
    data['ten_duan'] = this.tenDuan;
    data['mo_ta'] = this.moTa;
    return data;
  }
}

class DsNhansu {
  String? id;
  String? userName;
  String? email;
  String? phoneNumber;
  String? avatarPath;
  String? info;

  DsNhansu({
    this.id,
    this.userName,
    this.email,
    this.phoneNumber,
    this.avatarPath,
    this.info,
  });

  DsNhansu.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userName = json['user_name'];
    email = json['email'];
    phoneNumber = json['phone_number'];
    avatarPath = json['avatar_path'];
    info = json['info'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['user_name'] = this.userName;
    data['email'] = this.email;
    data['phone_number'] = this.phoneNumber;
    data['avatar_path'] = this.avatarPath;
    data['info'] = this.info;
    return data;
  }
}

class DsThietbi {
  int? gid;
  String? code;
  String? id;
  String? name;
  String? description;

  DsThietbi({this.gid, this.code, this.id, this.name, this.description});

  DsThietbi.fromJson(Map<String, dynamic> json) {
    gid = json['gid'];
    code = json['code'];
    id = json['id'];
    name = json['name'];
    description = json['description'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['gid'] = this.gid;
    data['code'] = this.code;
    data['id'] = this.id;
    data['name'] = this.name;
    data['description'] = this.description;
    return data;
  }
}

class DsDoituong {
  int? id;
  String? name;
  String? shortName;
  String? description;
  String? geom;
  String? loaiId;
  String? loai;
  int? kehoachId;
  String? color;
  bool? isMain;
  int? formId;
  String? form;
  List<Points>? points;
  int? chiTieu;
  List<SurveyResult>? dsKetqua;
  bool? isDone;
  int? resultCount;

  DsDoituong({
    this.id,
    this.name,
    this.shortName,
    this.description,
    this.geom,
    this.loaiId,
    this.loai,
    this.kehoachId,
    this.color,
    this.isMain,
    this.formId,
    this.form,
    this.points,
    this.chiTieu,
    this.dsKetqua,
    this.isDone,
    this.resultCount,
  });

  DsDoituong.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    shortName = json['short_name'];
    description = json['description'];
    geom = json['geom'];
    loaiId = json['loai_id'];
    loai = json['loai'];
    kehoachId = json['kehoach_id'];
    color = json['color'];
    isMain = json['is_main'];
    formId = json['form_id'];
    form = json['form'];
    if (json['points'] != null) {
      points = <Points>[];
      json['points'].forEach((v) {
        points!.add(new Points.fromJson(v));
      });
    }
    chiTieu = json['chi_tieu'];
    if (json['ds_ketqua'] != null) {
      dsKetqua = <SurveyResult>[];
      json['ds_ketqua'].forEach((v) {
        dsKetqua!.add(new SurveyResult.fromJson(v));
      });
    }
    isDone = json['is_done'];
    resultCount = json['result_count'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['name'] = this.name;
    data['short_name'] = this.shortName;
    data['description'] = this.description;
    data['geom'] = this.geom;
    data['loai_id'] = this.loaiId;
    data['loai'] = this.loai;
    data['kehoach_id'] = this.kehoachId;
    data['color'] = this.color;
    data['is_main'] = this.isMain;
    data['form_id'] = this.formId;
    data['form'] = this.form;
    if (this.points != null) {
      data['points'] = this.points!.map((v) => v.toJson()).toList();
    }
    data['chi_tieu'] = this.chiTieu;
    if (this.dsKetqua != null) {
      data['ds_ketqua'] = this.dsKetqua!.map((v) => v.toJson()).toList();
    }
    data['is_done'] = this.isDone;
    data['result_count'] = this.resultCount;
    return data;
  }
}

class Points {
  double? lng;
  double? lat;
  String? dataJson;

  Points({this.lng, this.lat, this.dataJson});

  Points.fromJson(Map<String, dynamic> json) {
    lng = json['lng'];
    lat = json['lat'];
    dataJson = json['data_json'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['lng'] = this.lng;
    data['lat'] = this.lat;
    data['data_json'] = this.dataJson;
    return data;
  }
}
