import 'package:flutter/material.dart';
import 'package:restaurant/app/widget/text_widget.dart';

class EmptyDisplay extends StatelessWidget {
  const EmptyDisplay({super.key});

  @override
  Widget build(BuildContext context) {
    return  Center(child: TextCustom(title:'No documents found'));
  }
}
