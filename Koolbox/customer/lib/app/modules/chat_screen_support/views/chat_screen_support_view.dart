// ignore_for_file: depend_on_referenced_packages

import 'package:customer/app/models/chat_model/chat_model.dart';
import 'package:customer/app/widget/text_field_widget.dart';
import 'package:customer/app/widget/text_widget.dart';
import 'package:customer/constant/collection_name.dart';
import 'package:customer/constant/constant.dart';
import 'package:customer/dependency/paginate_firestore/paginate_firestore.dart';
import 'package:customer/themes/app_theme_data.dart';
import 'package:customer/themes/common_ui.dart';
import 'package:customer/utils/dark_theme_provider.dart';
import 'package:customer/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:cloud_firestore/cloud_firestore.dart' hide Constant;
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import '../controllers/chat_screen_support_controller.dart';

class ChatScreenSupportView extends GetView<ChatScreenSupportController> {
  const ChatScreenSupportView({super.key});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return GetX(
      init: ChatScreenSupportController(),
      builder: (controller) {
        return Scaffold(
          backgroundColor: themeChange.isDarkTheme()
              ? AppThemeData.grey1000
              : AppThemeData.grey50,
          appBar: UiInterface.customAppBar(
              context, themeChange, "Chat With Us".tr,
              backgroundColor: Colors.transparent),
          body: controller.isLoading.value
              ? Constant.loader()
              : Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: Column(
                    children: [
                      Expanded(
                        child: PaginateFirestore(
                          scrollDirection: Axis.vertical,
                          query: FireStoreUtils.fireStore
                              .collection(CollectionName.helpSupportChat)
                              .doc(controller.helpSupportChatModel.value.id)
                              .collection("chats")
                              .orderBy("timestamp", descending: true),
                          itemBuilderType: PaginateBuilderType.listView,
                          isLive: true,
                          reverse: true,
                          physics: const BouncingScrollPhysics(
                              parent: AlwaysScrollableScrollPhysics()),
                          onEmpty: Constant.showEmptyView(
                              message: "No conversation found".tr, context),
                          itemBuilder: (context, documentSnapshots, index) {
                            final hasStaticMessage = controller
                                    .helpSupportChatModel
                                    .value
                                    .issue
                                    ?.isNotEmpty ??
                                false;
                            ChatModel chatModel;
                            if (hasStaticMessage &&
                                index == documentSnapshots.length) {
                              chatModel = ChatModel(
                                message: controller
                                    .helpSupportChatModel.value.issue!,
                                timestamp: Timestamp.now(),
                                senderId:
                                    (Constant.userModel?.id ?? "").toString(),
                              );
                            } else {
                              chatModel = ChatModel.fromJson(
                                  documentSnapshots[index].data()
                                      as Map<String, dynamic>);
                            }
                            return Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 6),
                              child: chatBubbles(
                                chatModel.senderId ==
                                        (Constant.userModel?.id ?? "")
                                            .toString()
                                    ? true
                                    : false,
                                chatModel,
                                themeChange,
                              ),
                            );
                          },
                        ),
                      ),
                      if (controller.helpSupportChatModel.value.employeeId !=
                              null &&
                          controller.helpSupportChatModel.value.employeeId!
                              .isNotEmpty &&
                          controller.helpSupportChatModel.value.status !=
                              Constant.ticketComplete &&
                          controller.helpSupportChatModel.value.status !=
                              Constant.ticketPending)
                        TextFieldWidget(
                          title: "",
                          hintText: "Type here..".tr,
                          controller: controller.messageController.value,
                          onPress: () {},
                          textInputType: TextInputType.text,
                          suffix: InkWell(
                            onTap: controller.canChat.value
                                ? () {
                                    if (controller.messageController.value.text
                                        .trim()
                                        .isNotEmpty) {
                                      controller.sendMessage();
                                    }
                                  }
                                : null,
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(2, 2, 2, 2),
                              child: SvgPicture.asset(
                                "assets/icons/ic_send.svg",
                                height: 25,
                                width: 25,
                                colorFilter: ColorFilter.mode(
                                  controller.canChat.value
                                      ? AppThemeData.accessibleBrandAccent(
                                          isDarkTheme:
                                              themeChange.isDarkTheme())
                                      : AppThemeData.grey500,
                                  BlendMode.srcIn,
                                ),
                              ),
                            ),
                          ),
                        ).paddingOnly(top: 8),
                    ],
                  ),
                ),
        );
      },
    );
  }

  Row chatBubbles(bool isMe, ChatModel chatModel, themeChange) {
    return Row(
      mainAxisAlignment:
          isMe == false ? MainAxisAlignment.start : MainAxisAlignment.end,
      children: [
        Flexible(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
                color: isMe
                    ? AppThemeData.orange100
                    : themeChange.isDarkTheme()
                        ? AppThemeData.grey800
                        : AppThemeData.grey200,
                borderRadius: isMe
                    ? const BorderRadius.only(
                        topLeft: Radius.circular(12),
                        topRight: Radius.circular(12),
                        bottomLeft: Radius.circular(12),
                      )
                    : const BorderRadius.only(
                        topLeft: Radius.circular(12),
                        topRight: Radius.circular(12),
                        bottomRight: Radius.circular(12),
                      )),
            child: Column(
              crossAxisAlignment: isMe == false
                  ? CrossAxisAlignment.start
                  : CrossAxisAlignment.end,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextCustom(
                      title: chatModel.message ?? "",
                      fontSize: 14,
                      color: isMe
                          ? AppThemeData.primaryBlack
                          : themeChange.isDarkTheme()
                              ? AppThemeData.primaryWhite
                              : AppThemeData.primaryBlack,
                    ),
                  ],
                ),
                const SizedBox(
                  height: 10,
                ),
                TextCustom(
                  title:
                      "${Constant.timestampToDate(chatModel.timestamp!)} at ${Constant.timestampToTime12Hour(chatModel.timestamp!)}",
                  fontSize: 12,
                  color: isMe
                      ? AppThemeData.primaryBlack
                      : themeChange.isDarkTheme()
                          ? AppThemeData.primaryWhite
                          : AppThemeData.primaryBlack,
                ),
              ],
            ),
          ).paddingOnly(
              left: isMe == false ? 0 : 70, right: isMe == false ? 70 : 0),
        ),
      ],
    );
  }
}
