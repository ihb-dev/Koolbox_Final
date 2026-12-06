import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:get/get.dart';
import 'package:provider/provider.dart';
import 'package:restaurant/themes/common_ui.dart';
import 'package:restaurant/themes/responsive.dart' as responsive_ui;
import 'package:restaurant/utils/dark_theme_provider.dart';

class PrivacyPolicyScreenView extends GetView {
  final String title;
  final String htmlData;

  const PrivacyPolicyScreenView({
    super.key,
    required this.title,
    required this.htmlData,
  });

  @override
  Widget build(BuildContext context) {
    final themeChange = Provider.of<DarkThemeProvider>(context);
    return Container(
      width: responsive_ui.Responsive.width(100, context),
      height: responsive_ui.Responsive.height(100, context),
      decoration: BoxDecoration(
          gradient: LinearGradient(
              stops: const [0.1, 0.3],
              colors: themeChange.isDarkTheme()
                  ? [const Color(0xff1C1C22), const Color(0xff1C1C22)]
                  : [const Color(0xffFDE7E7), const Color(0xffFFFFFF)],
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
                htmlData.toString(),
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
