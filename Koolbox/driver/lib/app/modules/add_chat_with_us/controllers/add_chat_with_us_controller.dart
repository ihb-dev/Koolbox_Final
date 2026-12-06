import 'dart:developer';
import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:driver/app/models/help_support_model.dart';
import 'package:driver/app/models/order_model.dart';
import 'package:driver/constant/constant.dart';
import 'package:driver/constant/show_toast_dialogue.dart';
import 'package:driver/utils/fire_store_utils.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';

class AddChatWithUsController extends GetxController {
  GlobalKey<FormState> formKey = GlobalKey<FormState>();
  RxBool isLoading = true.obs;
  RxList<String> chatImages = <String>[].obs;
  final ImagePicker imagePicker = ImagePicker();
  Rx<TextEditingController> issueController = TextEditingController().obs;
  Rx<HelpSupportModel> chatWithUsModel = HelpSupportModel().obs;
  RxString orderId = "".obs;
  Rx<OrderModel> orderModel = OrderModel().obs;

  @override
  void onInit() {
    getArguments();
    super.onInit();
  }

  Future<void> getArguments() async {
    dynamic argumentData = Get.arguments;
    if (argumentData != null) {
      orderId.value = argumentData["orderId"] ?? "";
      final issueTitle = argumentData["issueTitle"] ?? "";
      issueController.value.text = issueTitle;
    }

    if (orderId.value.isNotEmpty) {
      await FireStoreUtils.getOrderByOrderId(orderId.value).then((value) {
        if (value != null) {
          orderModel.value = value;
          log("✅ Order fetched: ${orderModel.value.id}");
        }
      });
      isLoading.value = false;
    }
  }

  Future<void> saveHelpSupportChat() async {
    ShowToastDialog.showLoader("Please Wait..".tr);
    if (chatImages.isNotEmpty) {
      if (!Constant().hasValidUrlChat(chatImages[0])) {
        chatImages.value = await Constant.uploadChatImage(chatImages);
      }
    }

    chatWithUsModel.value.id = Constant.getUuid();
    chatWithUsModel.value.issue = issueController.value.text;
    chatWithUsModel.value.orderId = orderId.value;
    chatWithUsModel.value.userId = FireStoreUtils.getCurrentUid();
    chatWithUsModel.value.photo = chatImages;
    chatWithUsModel.value.status = Constant.ticketPending;
    chatWithUsModel.value.openAt = Timestamp.now();
    chatWithUsModel.value.type = Constant.driver;

    try {
      await FireStoreUtils.addHelpSupport(chatWithUsModel.value);
      ShowToastDialog.closeLoader();
      ShowToastDialog.showToast("Support Ticket Saved".tr);
      Get.back(result: true);
    } catch (error) {
      ShowToastDialog.closeLoader();
      ShowToastDialog.showToast("Something Went Wrong!".tr);
    }
  }

  Future<void> pickMultipleImages({String? source}) async {
    try {
      if (source == "Camera") {
        XFile? image = await imagePicker.pickImage(
          source: ImageSource.camera,
          imageQuality: 80,
        );
        if (image == null) return;

        Uint8List? compressedBytes =
            await FlutterImageCompress.compressWithFile(
          image.path,
          quality: 50,
        );

        File compressedFile = File(image.path);
        await compressedFile.writeAsBytes(compressedBytes!);

        chatImages.add(compressedFile.path);
      } else {
        List<XFile>? images = await imagePicker.pickMultiImage();
        if (images.isEmpty) return;

        for (var image in images) {
          Uint8List? compressedBytes =
              await FlutterImageCompress.compressWithFile(
            image.path,
            quality: 50,
          );

          File compressedFile = File(image.path);
          await compressedFile.writeAsBytes(compressedBytes!);

          chatImages.add(compressedFile.path);
        }
      }
    } on PlatformException catch (e) {
      ShowToastDialog.showToast("Failed to pick image \n$e");
    }
  }
}
