class InvestigationResultParams {
  final String doiTuongId;

  InvestigationResultParams({required this.doiTuongId});

  Map<String, dynamic> toQueryParams() {
    return {"doiTuongId": doiTuongId};
  }
}
