// ignore_for_file: depend_on_referenced_packages

import 'dart:io';
import 'dart:typed_data';
import 'dart:math';

import 'package:file_picker/file_picker.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart' show kIsWeb, kDebugMode;
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:admin_panel/app/models/constant_model.dart';
import 'package:admin_panel/app/utils/fire_store_utils.dart';
import '../../../constant/constants.dart';

class GeneralSettingController extends GetxController {
  RxString title = "Notification Settings".tr.obs;

  Rx<TextEditingController> notificationServerKeyController = TextEditingController().obs;
  Rx<TextEditingController> webNotificationKeyController = TextEditingController().obs;
  Rx<TextEditingController> clientIdForGoogleLoginController = TextEditingController().obs;

  Rx<ConstantModel> constantModel = ConstantModel().obs;
  Rx<File> imageFile = File('').obs;
  RxBool isEditing = false.obs;
  RxBool isLoading = false.obs;

  Rx<File> file = Rx<File>(File(''));
  Rx<Uint8List> fileBytes = Rx<Uint8List>(Uint8List(0));
  RxString mimeType = 'application/json'.obs;
  RxString fileName = ''.obs;
  RxString uploadFileUrl = ''.obs;

  @override
  void onInit() async {
    isLoading.value = true;
    await getSettingData();
    isLoading.value = false;
    super.onInit();
  }

  Future<String?> uploadFile() async {
    try {
      String docId = Constant.getUuid();
      String name = fileName.value.isNotEmpty ? fileName.value : Random().nextInt(100000).toString();
      FirebaseStorage storage = FirebaseStorage.instance;
      Reference ref = storage.ref().child('uploadedFiles/$docId/$name');

      UploadTask uploadTask = ref.putData(fileBytes.value, SettableMetadata(contentType: mimeType.value));
      TaskSnapshot taskSnapshot = await uploadTask;
      String downloadURL = await taskSnapshot.ref.getDownloadURL();
      uploadFileUrl.value = downloadURL;

      return downloadURL;
    } catch (e) {
      if (kDebugMode) {
        print("Upload Error => $e");
      }
      return null;
    }
  }

  Future<void> pickJsonFile() async {
    try {
      FilePickerResult? result = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
        withData: true,
      );

      if (result != null && result.files.isNotEmpty) {
        PlatformFile pickedFile = result.files.first;
        fileName.value = pickedFile.name;
        mimeType.value = 'application/json';
        if (kIsWeb) {
          fileBytes.value = pickedFile.bytes!;
        } else {
          file.value = File(pickedFile.path!);
          fileBytes.value = await file.value.readAsBytes();
        }
        String? url = await uploadFile();
        if (url != null) {
          uploadFileUrl.value = url;
        }
        update();
      }
    } catch (e) {
      if (kDebugMode) {
        print("Pick File Error => $e");
      }
    }
  }

  void setDefaultData() {
    fileName.value = '';
    uploadFileUrl.value = '';
  }

  Future<void> getSettingData() async {
    try {
      final settingData = await FireStoreUtils.getGeneralSetting();
      if (settingData != null) {
        constantModel.value = settingData;
        notificationServerKeyController.value.text = constantModel.value.notificationServerKey ?? '';
        webNotificationKeyController.value.text = constantModel.value.webNotificationKey ?? '';
        clientIdForGoogleLoginController.value.text = constantModel.value.clientIdForGoogleLogin ?? '';
        uploadFileUrl.value = constantModel.value.jsonFileURL ?? '';
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error fetching general settings: $e');
      }
    }
  }
}
