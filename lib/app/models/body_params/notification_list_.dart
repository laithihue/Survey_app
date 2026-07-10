class NotificationListParams {
  final String? q;
  final int page;
  final int pageSize;

  NotificationListParams({this.q, this.page = 1, this.pageSize = 10});

  Map<String, dynamic> toQueryParams() {
    return {if (q != null) 'q': q, 'page': page, 'pageSize': pageSize};
  }
}
