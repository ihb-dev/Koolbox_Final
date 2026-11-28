import 'package:customer/themes/common_ui.dart';
import 'package:customer/themes/app_theme_data.dart';
import 'package:customer/themes/responsive.dart';
import 'package:customer/utils/dark_theme_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';

class PrivacyPolicyScreenView extends GetView {
  final String title;
  final String htmlData;

  const PrivacyPolicyScreenView(
      {super.key, required this.title, required this.htmlData});

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    // Built-in localized fallback so About / Terms / Privacy are never blank
    // when the Firestore-backed settings fields are empty or null.
    final String resolvedHtml = htmlData.trim().isNotEmpty
        ? htmlData.toString()
        : '<h3>$title</h3><p>${"legal_content_fallback".tr}</p>';
    return Container(
      width: Responsive.width(100, context),
      height: Responsive.height(100, context),
      decoration: BoxDecoration(
          gradient: LinearGradient(
              stops: const [0.2, 0.4],
              colors: themeChange.isDarkTheme()
                  ? [AppThemeData.darkBackground, AppThemeData.darkSurface]
                  : [AppThemeData.lightBackground, AppThemeData.lightSurface],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter)),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: UiInterface.customAppBar(context, themeChange, title,
            backgroundColor: Colors.transparent),
        body: SingleChildScrollView(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: HtmlWidget(
                resolvedHtml,
                textStyle: DefaultTextStyle.of(context).style,
                key: const Key('uniqueKey'),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
