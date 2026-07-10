class SurveyRecordRequest {
  final int doiTuongId;
  final List<Map<String, dynamic>> location;
  final Map<String, dynamic> rawData;
  // final String imagePath;
  //final String anhMinhHoa;
  final Map<String, dynamic>? geometry;

  SurveyRecordRequest({
    required this.doiTuongId,
    required this.location,
    required this.rawData,
    // required this.imagePath,
    //required this.anhMinhHoa,
    this.geometry,
  });

  Map<String, dynamic> toJson() {
    return {
      "doiTuongId": doiTuongId,
      "location": location,
      "raw_data": rawData,
      // "image_path": imagePath,
      //"anh_minh_hoa": anhMinhHoa,
      "geometry": geometry,
    };
  }
}
