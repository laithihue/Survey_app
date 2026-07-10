import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:nylo_framework/nylo_framework.dart';
import 'package:survey_app/app/models/response/base_layers.dart';
import 'package:survey_app/app/models/response/feature_collection.dart';
import 'package:survey_app/app/models/response/marker_response.dart';
import 'package:survey_app/app/networking/base_layers_api_service.dart';
import 'package:survey_app/app/networking/common_api_service.dart';
import 'package:survey_app/app/networking/feature_collection_api_service.dart';
import 'package:survey_app/app/networking/marker_api_service.dart';
import 'package:survey_app/app/service/database/db_respository.dart';

import '../../../../../app/models/extends/rest_data.dart';
import '../../../../../app/models/extends/rest_paged_data.dart';
import '../../../../../app/models/response/investigation_list.dart';
import '../../../../../app/networking/investigation_api_service.dart';
import '../../../../widgets/survey/map/marker_widget.dart';

class MapTab extends StatefulWidget {
  const MapTab({super.key});

  @override
  createState() => _MapTabState();
}

class _MapTabState extends NyState<MapTab> {
  List<Items> baseLayers = [];
  Items? activeLayer;
  MapController _mapController = MapController();
  LatLng _curLocation = LatLng(20.997884, 105.828779);

  List<Features> markerList = [];
  List<Marker> mapMarkers = [];
  List<Polyline> mapPolylines = [];
  List<Polygon> mapPolygons = [];

  Map<int, Color> doiTuongColorMap = {};

  @override
  get init => () async {
    await _loadBaseLayers();
    await _loadFeatureCollection();
    await _loadMarkers();
  };

  Future<void> _loadBaseLayers() async {
    try {
      RestPagedData<BaseLayersResponse>? response =
          await api<BaseLayersApiService>((request) => request.getBaseLayers());
      final baseLayerGroup = response?.data!.first;

      if (baseLayerGroup?.items != null) {
        // 3. Map dữ liệu và làm sạch các ký tự '\t' thừa
        baseLayers = baseLayerGroup!.items!.map((item) {
          if (item.text != null) item.text = item.text!.trim();
          if (item.raw != null) {
            if (item.raw!.name != null) item.raw!.name = item.raw!.name!.trim();
            if (item.raw!.url != null) item.raw!.url = item.raw!.url!.trim();
          }
          return item;
        }).toList();
        setState(() {
          // 4. Tìm lớp nền đang được set active mặc định từ API (visible == true)
          activeLayer = baseLayers.firstWhere(
            (item) => item.raw?.visible == true,
            orElse: () =>
                baseLayers.first, // Nếu không có cái nào true, lấy cái đầu tiên
          );
        });
      }
    } catch (e) {
      print('Lỗi API lớp nền: $e');
    }
  }

  Future<void> _loadFeatureCollection() async {
    try {
      RestData<InvestigationListResponse>? planResponse =
          await api<InvestigationApiService>(
            (request) => request.getInvestigationDetail(124),
          );

      if (planResponse == null || planResponse.data == null) {
        print("Không lấy được thông tin chi tiết kế hoạch.");
        return;
      }

      List<int> doiTuongIds =
          planResponse.data?.dsDoituong
              ?.map((e) => e.id)
              .whereType<int>() // Chỉ lấy các giá trị int hợp lệ, lọc bỏ null
              .toList() ??
          [];

      doiTuongColorMap.clear();

      for (var dtg in planResponse.data!.dsDoituong!) {
        //doiTuongIds.add(dtg.id!);
        doiTuongColorMap[dtg.id!] = _parseHexColor(dtg.color);
      }

      //markerList.clear();

      List<dynamic> responses = await Future.wait(
        doiTuongIds.map((id) {
          return api<FeatureCollectionApiService>(
            (request) => request.getFeatuteCollection(id),
          );
        }),
      );

      for (var response in responses) {
        if (response != null && response.data != null) {
          FeatureCollectionResponse? dataCollection = response.data;

          final validFeatures =
              dataCollection?.features
                  ?.where(
                    (f) =>
                        f.properties != null &&
                        f.properties!.lat != null &&
                        f.properties!.lng != null,
                  )
                  .toList() ??
              [];

          markerList.addAll(validFeatures);
        }
      }
    } catch (e) {
      print('Lỗi marker: $e');
    }
  }

  Color _parseHexColor(String? hexString) {
    if (hexString == null || hexString.isEmpty)
      return Colors.blue; // Màu mặc định nếu lỗi
    final buffer = StringBuffer();
    if (hexString.length == 6 || hexString.length == 7) buffer.write('ff');
    buffer.write(hexString.replaceFirst('#', ''));
    return Color(int.parse(buffer.toString(), radix: 16));
  }

  Future<void> _loadMarkers() async {
    final List<Marker> tempMarkers = [];
    final List<Polyline> tempPolylines = [];
    final List<Polygon> tempPolygons = [];
    for (final data in markerList) {
      final geometry = data.geometry;
      final prop = data.properties;
      if (geometry == null) continue;

      final String type = geometry.type ?? '';
      final List<dynamic> coordinates = geometry.coordinates ?? [];
      if (coordinates.isEmpty) continue;

      final Color currentIconColor =
          doiTuongColorMap[prop?.doituongId] ?? Colors.blue;
      //.toList();

      switch (type) {
        case 'Point':
          // GeoJSON Point: [lng, lat]
          final LatLng point = LatLng(
            (coordinates[1] as num).toDouble(),
            (coordinates[0] as num).toDouble(),
          );
          //final LatLng point = LatLng(prop!.lng!, prop.lat!);

          tempMarkers.add(
            Marker(
              point: point,
              width: 25,
              height: 25,
              child: _buildGesture(prop, currentIconColor),
            ),
          );
          break;

        case 'Line':
          // GeoJSON LineString: [[lng1, lat1], [lng2, lat2], ...]
          final List<LatLng> points = coordinates.map<LatLng>((coord) {
            return LatLng(
              (coord[1] as num).toDouble(),
              (coord[0] as num).toDouble(),
            );
          }).toList();

          if (points.isNotEmpty) {
            // 1. Thêm đường Polyline vào bản đồ
            tempPolylines.add(
              Polyline(
                points: points,
                strokeWidth: 4.0,
                color: currentIconColor,
              ),
            );

            // 2. Tùy chọn: Thêm một Marker ở điểm đầu để người dùng có thể click xem chi tiết
            tempMarkers.add(
              Marker(
                point: points.first,
                width: 25,
                height: 25,
                child: _buildGesture(prop, currentIconColor),
              ),
            );
          }
          break;

        case 'Polygon':
          // GeoJSON Polygon: [[[lng1, lat1], [lng2, lat2], ...]]
          final List<dynamic> outerRing = coordinates.first as List<dynamic>;
          final List<LatLng> points = outerRing.map<LatLng>((coord) {
            return LatLng(
              (coord[1] as num).toDouble(),
              (coord[0] as num).toDouble(),
            );
          }).toList();

          if (points.isNotEmpty) {
            // 1. Thêm khối Polygon vào bản đồ
            tempPolygons.add(
              Polygon(
                points: points,
                color: currentIconColor.withValues(
                  alpha: 0.3,
                ), // Đổ màu nền mờ bên trong vùng
                borderColor: currentIconColor, // Viền vùng màu đậm
                borderStrokeWidth: 2.0,
              ),
            );

            // 2. Tùy chọn: Thêm một Marker ở điểm đầu của vùng để click xem chi tiết
            tempMarkers.add(
              Marker(
                point: points.first,
                width: 25,
                height: 25,
                child: _buildGesture(prop, currentIconColor),
              ),
            );
          }
          break;
      }
    }

    // Cập nhật lại toàn bộ state lên UI bản đồ
    setState(() {
      mapMarkers = tempMarkers;
      mapPolylines = tempPolylines;
      mapPolygons = tempPolygons;
    });
  }

  Widget _buildGesture(Properties? prop, Color? currentIconColor) {
    return GestureDetector(
      onTap: () async {
        // showDialog(
        //   context: context,
        //   barrierDismissible: false, // Không cho tắt khi đang loading
        //   builder: (context) =>
        //       const Center(child: CircularProgressIndicator()),
        // );
        try {
          RestData<MarkerResponse>? response = await api<MarkerApiService>(
            (request) => request.getMarker(prop!.doituongId!, prop.dataId!),
          );
          //Navigator.pop(context);

          if (response != null && response.data != null) {
            String imageUrl = response.data!.imagePath ?? '';
            if (imageUrl.startsWith("http://")) {
              imageUrl = imageUrl.replaceFirst("http://", "https://");
            }

            showDialog(
              context: context,
              barrierDismissible: true, // Nhấn ra ngoài để tắt popup
              builder: (BuildContext context) {
                return MarkerDetailDialog(
                  data: response.data!,
                  fullImageUrl: imageUrl,
                );
              },
            );
          }
        } catch (e) {
          //Navigator.pop(context);
          print("Không thể tải chi tiết của phiếu id ${prop?.dataId}: $e");
        }
        ;
      },
      //child: const Icon(Icons.location_on, color: Colors.blue, size: 25),
      child: Icon(Icons.location_on, color: currentIconColor, size: 25),
    );
  }

  @override
  Widget view(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Bản đồ nền")),
      body: Stack(
        children: [
          _buildFlutterMap(mapMarkers, mapPolylines, mapPolygons),
          Positioned(
            top: 50,
            right: 16,
            child: FloatingActionButton(
              backgroundColor: Colors.white,
              child: Icon(Icons.layers_outlined, color: Colors.black87),
              onPressed: () {
                showBaseLayerSelector(context);
              },
            ),
          ),
          Positioned(right: 16.0, bottom: 16.0, child: _buildButton()),
        ],
      ),
    );
  }

  Widget _buildFlutterMap(
    List<Marker> mapMarkers,
    List<Polyline> mapPolylines,
    List<Polygon> mapPolygons,
  ) {
    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(initialCenter: _curLocation, initialZoom: 10),
      children: [
        if (activeLayer != null)
          TileLayer(
            urlTemplate: activeLayer!.raw?.url, // For demonstration only
            userAgentPackageName: 'com.vietgis.survey_app',
          ),
        PolygonLayer(polygons: mapPolygons),
        PolylineLayer(polylines: mapPolylines),
        MarkerLayer(markers: mapMarkers),
      ],
    );
  }

  Widget _buildButton() {
    return Column(
      children: [
        SizedBox(
          width: 50,
          height: 50,
          child: FloatingActionButton(
            heroTag: "cur_location",
            backgroundColor: Colors.white,
            child: const Icon(Icons.gps_fixed, color: Colors.blue, size: 35),
            onPressed: () {
              _mapController.move(_curLocation, _mapController.camera.zoom);
            },
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: 40,
          height: 40,
          child: FloatingActionButton(
            heroTag: "zoom_in",
            backgroundColor: Colors.white,
            child: const Icon(Icons.add, color: Colors.black, size: 17),
            onPressed: () {
              _mapController.move(
                _mapController.camera.center,
                _mapController.camera.zoom + 1,
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: 40,
          height: 40,
          child: FloatingActionButton(
            heroTag: "zoom_out",
            backgroundColor: Colors.white,
            child: const Icon(Icons.remove, color: Colors.black, size: 17),
            onPressed: () {
              _mapController.move(
                _mapController.camera.center,
                _mapController.camera.zoom - 1,
              );
            },
          ),
        ),
      ],
    );
  }

  void showBaseLayerSelector(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          // Để cập nhật UI ngay trong BottomSheet
          builder: (context, setModalState) {
            return Container(
              padding: EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Chọn bản đồ nền',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 10),
                  RadioGroup<Items>(
                    groupValue:
                        activeLayer, // Quản lý tập trung giá trị đang chọn ở đây
                    onChanged: (Items? value) {
                      // Khi người dùng bấm chọn một dòng bất kỳ trong nhóm
                      setState(() {
                        activeLayer = value;
                      });
                      setModalState(() {});
                      Navigator.pop(context);
                    },
                    child: Column(
                      children: baseLayers.map((layer) {
                        return RadioListTile<Items>(
                          title: Text(layer.text ?? ''),
                          value: layer,
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
