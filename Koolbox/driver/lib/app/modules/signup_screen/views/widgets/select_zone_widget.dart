import 'package:driver/app/models/zone_model.dart';
import 'package:driver/app/modules/signup_screen/controllers/signup_screen_controller.dart';
import 'package:driver/app/widget/global_widgets.dart';
import 'package:driver/app/widget/text_widget.dart';
import 'package:driver/constant_widget/no_data_view.dart';
import 'package:driver/constant_widget/round_shape_button.dart';
import 'package:driver/themes/app_colors.dart';
import 'package:driver/themes/common_ui.dart';
import 'package:driver/themes/font_family.dart';
import 'package:driver/themes/responsive.dart';
import 'package:driver/themes/screen_size.dart';
import 'package:driver/utils/dark_theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

class SelectZoneWidget extends StatefulWidget {
  final bool editMode;

  SelectZoneWidget({Key? key, this.editMode = false}) : super(key: key);

  @override
  State<SelectZoneWidget> createState() => _SelectZoneWidgetState();
}

class _SelectZoneWidgetState extends State<SelectZoneWidget> {
  late final SignupScreenController controller;

  @override
  void initState() {
    super.initState();
    // Safely obtain controller instance
    controller = Get.isRegistered<SignupScreenController>()
        ? Get.find<SignupScreenController>()
        : Get.put(SignupScreenController());

    // If opened in edit mode, ensure zones and selected ids are loaded
    if (widget.editMode) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        controller.ensureZonesAndSelectedForEdit();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);

    // Ensure controller is registered with GetX before using `controller` getter
    if (!Get.isRegistered<SignupScreenController>()) {
      Get.put(SignupScreenController());
    }
    return Container(
      width: widget.editMode ? Responsive.width(100, context) : null,
      height: widget.editMode ? Responsive.height(100, context) : null,
      decoration: widget.editMode
          ? BoxDecoration(
              gradient: LinearGradient(
                stops: const [0.1, 0.3],
                colors: themeChange.isDarkTheme()
                    ? [const Color(0xff01190B), const Color(0xff1C1C22)]
                    : [const Color(0xffE6FEF1), const Color(0xffFFFFFF)],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            )
          : null,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: widget.editMode
            ? UiInterface.customAppBar(
                context,
                themeChange,
                () {
                  Get.back();
                },
              )
            : null,
        body: Padding(
          padding: paddingEdgeInsets(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextCustom(
                title: "Assigned Delivery Zones".tr,
                fontSize: 24,
                maxLine: 2,
                textAlign: TextAlign.start,
                fontFamily: FontFamily.bold,
                color: themeChange.isDarkTheme()
                    ? AppThemeData.grey100
                    : AppThemeData.grey1000,
              ),
              spaceH(height: 2),
              TextCustom(
                title:
                    "Delivery zones are assigned by an administrator after registration. You can review your current assignments here."
                        .tr,
                fontSize: 14,
                maxLine: 3,
                fontFamily: FontFamily.regular,
                textAlign: TextAlign.start,
                color: themeChange.isDarkTheme()
                    ? AppThemeData.grey400
                    : AppThemeData.grey600,
              ),
              spaceH(height: 16),
              Expanded(
                child: Obx(
                  () {
                    if (controller.zoneList.isEmpty) {
                      return NoDataView(
                        themeChange: themeChange,
                        title: "No Delivery Zone Found".tr,
                      );
                    }
                    return ListView.builder(
                      itemCount: controller.zoneList.length,
                      itemBuilder: (context, index) {
                        ZoneModel zone = controller.zoneList[index];
                        return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              color: themeChange.isDarkTheme()
                                  ? AppThemeData.grey900
                                  : AppThemeData.grey100,
                            ),
                            child: Obx(() => CheckboxListTile(
                                  value: controller.selectedZoneIds
                                      .contains(zone.id?.toString()),
                                  title: TextCustom(
                                    title: zone.name ?? "",
                                    textAlign: TextAlign.start,
                                  ),
                                  activeColor: AppThemeData.primary300,
                                  checkColor: Colors.white,
                                  onChanged: null,
                                )));
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: Obx(
          () {
            return Padding(
              padding: paddingEdgeInsets(vertical: 12),
              child: RoundShapeButton(
                title: widget.editMode ? "Done".tr : "Continue".tr,
                buttonColor: AppThemeData.primary300,
                buttonTextColor: AppThemeData.grey50,
                onTap: () async {
                  if (widget.editMode) {
                    Get.back();
                  } else {
                    controller.nextStep();
                  }
                },
                size: Size(358, ScreenSize.height(6, context)),
              ),
            );
          },
        ),
      ),
    );
  }
}
