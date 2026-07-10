class SyncRecordsRequest {
  final List<Map<String, dynamic>> listSurveyResult;
  SyncRecordsRequest({required this.listSurveyResult});
  // Map<String, dynamic> toJson() {
  //   return {
  //     'listSurveyResult': listSurveyResult,
  //   }
  // }
  List<Map<String, dynamic>> toJson() {
    return listSurveyResult;
  }
}
