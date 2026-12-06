import 'package:driver/app/modules/home_screen/controllers/home_screen_controller.dart';
import 'package:driver/constant/constant.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:latlong2/latlong.dart';

class HomeOsmMap extends GetView {
  const HomeOsmMap({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder(
      init: HomeScreenController(),
      builder: (controller) {
        return Obx(() {
          final loc = controller.driverUserModel.value.location;
          if (controller.isLoading.value ||
              loc == null ||
              loc.latitude == null ||
              loc.longitude == null) {
            return Constant.loader();
          }
          return FlutterMap(
            mapController: controller.osmMapController,
            options: MapOptions(
              initialCenter: LatLng(
                controller.driverUserModel.value.location?.latitude ?? 0,
                controller.driverUserModel.value.location?.longitude ?? 0,
              ),
              initialZoom: 15,
            ),
            children: [
              TileLayer(
                urlTemplate:
                    'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                subdomains: const ['a', 'b', 'c'],
                userAgentPackageName: controller.packageName.value,
              ),
              if (controller.polyline.isNotEmpty)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: controller.polyline,
                      strokeWidth: 5,
                      color: Colors.blue,
                    ),
                  ],
                ),
              MarkerLayer(
                markers: controller.osmMarkers.toList(),
              ),
            ],
          );
        });
      },
    );
  }
}
