import 'package:get/get.dart';

import '../controllers/osm_track_order_controller.dart';

class OsmTrackOrderBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<OsmTrackOrderController>(
      () => OsmTrackOrderController(),
    );
  }
}
