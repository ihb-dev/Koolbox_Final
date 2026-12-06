import 'package:customer/app/widget/text_widget.dart';
import 'package:flutter/material.dart';

class EmptyDisplay extends StatelessWidget {
  const EmptyDisplay({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(child: TextCustom(title: 'No documents found'));
  }
}
