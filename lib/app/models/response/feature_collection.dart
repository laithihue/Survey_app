class FeatureCollectionResponse {
  String? type;
  List<Features>? features;

  FeatureCollectionResponse({this.type, this.features});

  FeatureCollectionResponse.fromJson(Map<String, dynamic> json) {
    type = json['type'];
    if (json['features'] != null) {
      features = <Features>[];
      json['features'].forEach((v) {
        features!.add(new Features.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['type'] = this.type;
    if (this.features != null) {
      data['features'] = this.features!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Features {
  String? type;
  Geometry? geometry;
  Properties? properties;

  Features({this.type, this.geometry, this.properties});

  Features.fromJson(Map<String, dynamic> json) {
    type = json['type'];
    geometry = json['geometry'] != null
        ? new Geometry.fromJson(json['geometry'])
        : null;
    properties = json['properties'] != null
        ? new Properties.fromJson(json['properties'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['type'] = this.type;
    if (this.geometry != null) {
      data['geometry'] = this.geometry!.toJson();
    }
    if (this.properties != null) {
      data['properties'] = this.properties!.toJson();
    }
    return data;
  }
}

class Geometry {
  String? type;
  dynamic coordinates;

  Geometry({this.type, this.coordinates});

  Geometry.fromJson(Map<String, dynamic> json) {
    type = json['type'];
    //coordinates = json['coordinates'].cast<double>();
    if (json['coordinates'] != null) {
      final String geometryType = json['type'] ?? '';

      if (geometryType == 'Point') {
        // Cấu trúc: [lng, lat] -> Ép về List<double>
        coordinates = List<double>.from(
          json['coordinates'].map((x) => (x as num).toDouble()),
        );
      } else if (geometryType == 'Line') {
        // Cấu trúc: [[lng, lat], [lng, lat]] -> Ép về List<List<double>>
        coordinates = List<List<double>>.from(
          json['coordinates'].map(
            (x) => List<double>.from(x.map((y) => (y as num).toDouble())),
          ),
        );
      } else if (geometryType == 'Polygon') {
        // Cấu trúc: [[[lng, lat], [lng, lat]]] -> Ép về List<List<List<double>>>
        coordinates = List<List<List<double>>>.from(
          json['coordinates'].map(
            (x) => List<List<double>>.from(
              x.map(
                (y) => List<double>.from(y.map((z) => (z as num).toDouble())),
              ),
            ),
          ),
        );
      } else {
        // Fallback giữ nguyên nếu gặp loại khác
        coordinates = json['coordinates'];
      }
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['type'] = this.type;
    data['coordinates'] = this.coordinates;
    return data;
  }
}

class Properties {
  int? doituongId;
  int? dataId;
  double? lng;
  double? lat;
  String? updatedTime;
  String? name;

  Properties({
    this.doituongId,
    this.dataId,
    this.lng,
    this.lat,
    this.updatedTime,
    this.name,
  });

  Properties.fromJson(Map<String, dynamic> json) {
    doituongId = json['doituong_id'];
    dataId = json['data_id'];
    lng = json['lng'];
    lat = json['lat'];
    updatedTime = json['updated_time'];
    name = json['name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['doituong_id'] = this.doituongId;
    data['data_id'] = this.dataId;
    data['lng'] = this.lng;
    data['lat'] = this.lat;
    data['updated_time'] = this.updatedTime;
    data['name'] = this.name;
    return data;
  }
}
