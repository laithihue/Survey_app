class ProgressResponse {
  int? todayAddedCount;
  int? totalNeededCount;
  int? totalAddedCount;

  ProgressResponse({
    this.todayAddedCount,
    this.totalNeededCount,
    this.totalAddedCount,
  });

  ProgressResponse.fromJson(Map<String, dynamic> json) {
    todayAddedCount = json['today_added_count'];
    totalNeededCount = json['total_needed_count'];
    totalAddedCount = json['total_added_count'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['today_added_count'] = this.todayAddedCount;
    data['total_needed_count'] = this.totalNeededCount;
    data['total_added_count'] = this.totalAddedCount;
    return data;
  }
}
