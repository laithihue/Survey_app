class AreaFromLatLngParams {
  final double lat;
  final double lng;

  AreaFromLatLngParams({required this.lat, required this.lng});

  Map<String, dynamic> toQueryParams() {
    return {"lat": lat, "lng": lng};
  }
}
