import 'dart:developer';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:restaurant/app/models/help_support_model.dart';
import 'package:restaurant/utils/fire_store_utils.dart';

class AllSupportTicketController extends GetxController {
  RxBool isLoading = true.obs;
  RxList<HelpSupportModel> ticketCompletedList = <HelpSupportModel>[].obs;

  @override
  void onInit() {
    getAllTickets();
    super.onInit();
  }

  Future<void> getAllTickets() async {
    try {
      isLoading.value = true;

      final tickets = await FireStoreUtils.getCompletedSupportTicketsByUser();
      if (tickets != null) {
        ticketCompletedList.value = tickets;
        log("Fetched ${ticketCompletedList.length} completed tickets.");
      }
    } catch (e) {
      if (kDebugMode) {
        print("Error fetching completed tickets: $e");
      }
    } finally {
      isLoading.value = false;
    }
  }
}
