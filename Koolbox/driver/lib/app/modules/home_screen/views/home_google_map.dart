import 'package:driver/app/modules/home_screen/controllers/home_screen_controller.dart';
import 'package:driver/constant/constant.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class HomeGoogleMap extends GetView<HomeScreenController> {
  const HomeGoogleMap({super.key});

  @override
  Widget build(BuildContext context) {
    return GetX<HomeScreenController>(
      init: controller,
      builder: (controller) {
        // Show loading while getting location
        if (controller.locationDataConstant.value.latitude == null) {
          return Center(child: Constant.loader());
        }

        return GoogleMap(
          zoomControlsEnabled: true,
          myLocationEnabled: controller.orderModel.value.id != null &&
                  controller.orderModel.value.id!.isNotEmpty
              ? false
              : true,
          // Changed to true always
          myLocationButtonEnabled: true,
          zoomGesturesEnabled: true,
          mapType: MapType.normal,
          polylines: controller.polyLines.values.toSet(),
          gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
            Factory<OneSequenceGestureRecognizer>(
                () => EagerGestureRecognizer()),
          },
          initialCameraPosition: CameraPosition(
            target: LatLng(
                controller.locationDataConstant.value.latitude ?? 0.0,
                controller.locationDataConstant.value.longitude ?? 0.0),
            zoom: 16, // Default zoom
          ),
          padding: EdgeInsets.only(
            bottom: 100.0, // Moves controls up from bottom
            right: 20.0, // Moves controls left from right edge
            // left: 20.0,    // Uncomment to move from left
            // top: 100.0,    // Uncomment to move from top
          ),
          markers: Set<Marker>.of(controller.markers.values),
          onMapCreated: (GoogleMapController mapController) {
            controller.mapController = mapController;
            // Move camera to current location after map is created
            _moveToCurrentLocation(controller, mapController);
          },
        );
      },
    );
  }

  void _moveToCurrentLocation(
      HomeScreenController controller, GoogleMapController mapController) {
    if (controller.locationDataConstant.value.latitude != null) {
      mapController.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: LatLng(
              controller.locationDataConstant.value.latitude!,
              controller.locationDataConstant.value.longitude!,
            ),
            zoom: 16,
          ),
        ),
      );
    }
  }
}
