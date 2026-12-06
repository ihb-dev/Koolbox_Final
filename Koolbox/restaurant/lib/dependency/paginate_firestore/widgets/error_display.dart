import 'package:flutter/material.dart';
import 'package:restaurant/app/widget/text_widget.dart';

class ErrorDisplay extends StatelessWidget {
  const ErrorDisplay({super.key, required this.exception});

  final Exception exception;

  @override
  Widget build(BuildContext context) {
    return Center(child: TextCustom(title: 'Error occured: $exception'));
  }
}
