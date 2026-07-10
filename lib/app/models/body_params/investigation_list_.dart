class InvestigationListParams {
  final String? duanId;
  final String? q;
  final int page;
  final int pageSize;

  InvestigationListParams({
    this.duanId,
    this.q,
    this.page = 1,
    this.pageSize = 10,
  });

  Map<String, dynamic> toQueryParams() {
    return {
      if (duanId != null) "duan_id": duanId,
      if (q != null) "q": q,
      "page": page,
      "pageSize": pageSize,
    };
  }
}
