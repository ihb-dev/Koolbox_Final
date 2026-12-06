import 'package:customer/app/widget/text_widget.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/constant/place_picker/location_controller.dart';
import 'package:customer/constant_widgets/round_shape_button.dart';
import 'package:customer/themes/app_theme_data.dart';
import 'package:customer/themes/responsive.dart';
import 'package:customer/utils/dark_theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:get/get.dart';

import 'package:provider/provider.dart';

import '../../themes/app_fonts.dart';

class LocationPickerScreen extends StatelessWidget {
  const LocationPickerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX(
        init: LocationController(),
        builder: (controller) {
          return Scaffold(
            extendBodyBehindAppBar: true,
            appBar: AppBar(
              automaticallyImplyLeading: false,
              backgroundColor: Colors.transparent,
              title: GestureDetector(
                onTap: () {
                  Get.toNamed('/osm-location-picker');
                },
                child: Container(
                  width: Responsive.width(100, context),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: themeChange.isDarkTheme()
                        ? AppThemeData.grey900
                        : AppThemeData.grey50,
                    borderRadius: BorderRadius.circular(60),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.search),
                      SizedBox(width: 8),
                      Expanded(
                        child: TextCustom(
                          title: controller.address.value.isEmpty
                              ? "Search place..."
                              : controller.address.value,
                          maxLine: 1,
                          textOverflow: TextOverflow.ellipsis,
                          fontSize: 14,
                          fontFamily: FontFamily.medium,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            body: controller.selectedLocation.value == null
                ? Center(child: Constant.loader())
                : Stack(
                    children: [
                      FlutterMap(
                        mapController: controller.mapController,
                        options: MapOptions(
                          initialCenter: controller.selectedLocation.value!,
                          initialZoom: 15,
                          onPositionChanged: (position, hasGesture) {
                            if (hasGesture && position.center != null) {
                              controller.onMapMoved(position.center!);
                            }
                          },
                        ),
                        children: [
                          TileLayer(
                            urlTemplate:
                                'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                            subdomains: const ['a', 'b', 'c'],
                            userAgentPackageName: 'com.koolbox.customer',
                          ),
                        ],
                      ),
                      Center(
                          child: Icon(Icons.location_pin,
                              size: 40, color: Colors.red)),
                      Positioned(
                        bottom: 40,
                        left: 20,
                        right: 20,
                        child: Container(
                          padding: EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: themeChange.isDarkTheme()
                                ? AppThemeData.primaryBlack
                                : AppThemeData.primaryWhite,
                            borderRadius: BorderRadius.circular(10),
                            boxShadow: [
                              BoxShadow(color: Colors.black26, blurRadius: 5),
                            ],
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Obx(() => TextCustom(
                                  title: controller.address.value,
                                  textAlign: TextAlign.center,
                                  fontSize: 16,
                                  fontFamily: FontFamily.medium,
                                  color: themeChange.isDarkTheme()
                                      ? AppThemeData.primaryWhite
                                      : AppThemeData.primaryBlack)),
                              SizedBox(height: 10),
                              RoundShapeButton(
                                title: "Confirm Location".tr,
                                buttonColor: AppThemeData.orange300,
                                buttonTextColor: AppThemeData.primaryWhite,
                                onTap: () {
                                  controller.confirmLocation();
                                },
                                size: Size(200, 48),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
          );
        });
  }
}
