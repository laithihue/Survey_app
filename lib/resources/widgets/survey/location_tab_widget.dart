import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:nylo_framework/nylo_framework.dart';

import '../../../app/controllers/form_controller.dart';
import '../../../app/controllers/gps_controller.dart';
import '../../../app/service/database/db_respository.dart';

class LocationTab extends NyStateManaged {
  final String? loaiId;
  final int? doiTuongId;
  final FormController controller;
  LocationTab({
    super.key,
    super.id,
    required this.loaiId,
    required this.doiTuongId,
    required this.controller,
  }) : super(baseState: state, child: () => _LocationTabState());

  static const String state = "location_tab";

  static action(String action, {dynamic data, String? id}) =>
      stateAction(action, data: data, state: state, id: id);
}

class _LocationTabState extends NyState<LocationTab> {
  LatLng _curLocation = const LatLng(21.0285, 105.8542);
  MapController _mapController = MapController();
  bool _isMapReady = false;
  final GpsController _gpsController = GpsController();
  final List<LatLng> _drawnPoints = [];
  final DatabaseRepository db_respository = DatabaseRepository();
  LatLng? _targetLocation;

  @override
  get init => () async {
    if (widget.controller.mapPoints.isNotEmpty) {
      final points = widget.controller.mapPoints;
      setState(() {
        _curLocation = points.first; // điểm đầu tiên = điểm gốc _curLocation
        _targetLocation = points.first;
        _drawnPoints..clear();
        if (widget.loaiId != 'point') {
          _drawnPoints.addAll(points);
        }
      });
      if (_isMapReady) {
        _mapController.move(_curLocation, 17.0);
      }
      return;
    }
    await _getCurrentLocation();
  };

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _getCurrentLocation() async {
    Position position = await _gpsController.getPosition();
    setState(() {
      _curLocation = LatLng(position.latitude, position.longitude);
    });
    if (_isMapReady) {
      _mapController.move(_curLocation, 17.0);
    }
  }

  @override
  Map<String, Function> get stateActions => {
    "my_action": (data) {},
    "clear_data": () {},
  };

  @override
  Widget view(BuildContext context) {
    return Stack(
      children: [
        _buildFlutterMap(),
        Positioned(right: 16.0, bottom: 270, child: _buildButton()),
        Positioned(left: 16, bottom: 16, right: 16, child: _buildContent()),
      ],
    );
  }

  Widget _buildFlutterMap() {
    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: _curLocation,
            initialZoom: 17,
            onMapReady: () {
              setState(() {
                _isMapReady = true;
                _targetLocation = _curLocation;
              });
              _mapController.move(_curLocation, 17.0);
            },
            onPositionChanged: (camera, hasGesture) {
              _targetLocation = camera.center;
            },

            onTap: (tapPosition, point) {
              // setState(() {
              //   _drawnPoints.add(point);
              // });
            },
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.vietgis.survey_app',
            ),
            if (widget.loaiId == 'line' && _drawnPoints.length >= 1)
              PolylineLayer(
                polylines: [
                  Polyline(
                    //points: [_targetLocation ?? _curLocation, ..._drawnPoints],
                    points: _drawnPoints,
                    color: Colors.blue,
                    strokeWidth: 4.0,
                  ),
                ],
              ),
            if (widget.loaiId == 'polygon' && _drawnPoints.length >= 2)
              PolygonLayer(
                polygons: [
                  Polygon(
                    //points: [_targetLocation ?? _curLocation, ..._drawnPoints],
                    points: _drawnPoints,
                    color: Colors.blue.withValues(alpha: 0.3),
                    borderColor: Colors.blue,
                    borderStrokeWidth: 2.0,
                  ),
                ],
              ),
            MarkerLayer(
              markers: _drawnPoints.map((point) {
                return Marker(
                  point: point,
                  width: 14,
                  height: 14,
                  child: const Icon(Icons.circle, color: Colors.red, size: 14),
                );
              }).toList(),
            ),
          ],
        ),
        Center(
          child: Padding(
            padding: const EdgeInsets.only(
              bottom: 46 / 2,
            ), // Nhấc ghim lên một nửa chiều cao để mũi nhọn chỉ đúng tâm
            child: const Icon(Icons.location_on, color: Colors.blue, size: 46),
          ),
        ),
      ],
    );
  }

  Widget _buildButton() {
    return Column(
      children: [
        SizedBox(
          width: 35,
          height: 35,
          child: FloatingActionButton(
            heroTag: "refresh",
            backgroundColor: Colors.white,
            child: const Icon(Icons.refresh, color: Colors.blue, size: 17),
            onPressed: () {
              setState(() {
                _drawnPoints.clear();
              });
            },
          ),
        ),
        const SizedBox(height: 5),
        SizedBox(
          width: 35,
          height: 35,
          child: FloatingActionButton(
            heroTag: "cur_location",
            backgroundColor: Colors.white,
            child: const Icon(Icons.gps_fixed, color: Colors.blue, size: 17),
            onPressed: () {
              if (_isMapReady) {
                _mapController.move(_curLocation, _mapController.camera.zoom);
              }
            },
          ),
        ),
        const SizedBox(height: 5),
        SizedBox(
          width: 35,
          height: 35,
          child: FloatingActionButton(
            heroTag: "zoom_in",
            backgroundColor: Colors.white,
            child: const Icon(Icons.add, color: Colors.black, size: 17),
            onPressed: () {
              if (_isMapReady) {
                _mapController.move(
                  _mapController.camera.center,
                  _mapController.camera.zoom + 1,
                );
              }
            },
          ),
        ),
        const SizedBox(height: 5),
        SizedBox(
          width: 35,
          height: 35,
          child: FloatingActionButton(
            heroTag: "zoom_out",
            backgroundColor: Colors.white,
            child: const Icon(Icons.remove, color: Colors.black, size: 17),
            onPressed: () {
              if (_isMapReady) {
                _mapController.move(
                  _mapController.camera.center,
                  _mapController.camera.zoom - 1,
                );
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildContent() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildCoordinateRow(
            Icons.arrow_forward,
            "Kinh độ",
            "${(_targetLocation ?? _curLocation).longitude.toString().replaceAll('.', ',')}°",
          ),
          const SizedBox(height: 8),
          _buildCoordinateRow(
            Icons.arrow_upward,
            "Vĩ độ",
            "${(_targetLocation ?? _curLocation).latitude.toString().replaceAll('.', ',')}°",
          ),
          const Divider(height: 24),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue[600],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () {
                    final currentCenter = _targetLocation ?? _curLocation;
                    setState(() {
                      _drawnPoints.add(currentCenter);
                    });

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          "Đã lưu điểm thứ ${_drawnPoints.length}: ${_curLocation.latitude}, ${_curLocation.longitude}",
                        ),
                      ),
                    );
                    //_onSavePressed([_curLocation, ..._drawnPoints]);
                  },
                  icon: const Icon(Icons.check),
                  label: const Text(
                    "Xác nhận vị trí",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[600],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () {
                    //widget.controller.mapPoints = _drawnPoints;
                    _onSavePressed(_drawnPoints);
                  },
                  icon: const Icon(Icons.edit_location_alt_outlined),
                  label: const Text(
                    "Hoàn thành",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCoordinateRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.blue),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(color: Colors.grey)),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ],
    );
  }

  void _onSavePressed(List<LatLng> pointsToSave) {
    if (widget.loaiId == 'line' && pointsToSave.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng chấm ít nhất 2 điểm để tạo đường!'),
        ),
      );
      return;
    }

    if (widget.loaiId == 'polygon' && pointsToSave.length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vui lòng chấm ít nhất 3 điểm để tạo vùng!'),
        ),
      );
      return;
    }

    if (widget.loaiId == 'point' && pointsToSave.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vui lòng chọn vị trí trên bản đồ!')),
      );
      return;
    }

    widget.controller.mapPoints = pointsToSave;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Đã ghi nhận vị trí! Hãy nhập các tab khác và nhấn LƯU ở cuối màn hình.',
        ),
        backgroundColor: Colors.green,
      ),
    );
  }
}
