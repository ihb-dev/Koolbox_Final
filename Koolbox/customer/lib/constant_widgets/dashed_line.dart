import 'package:customer/themes/app_theme_data.dart';
import 'package:flutter/material.dart';

class DashedLine extends StatelessWidget {
  final double width;
  final Axis direction;
  final Color color;
  final double dashWidth;
  final double dashSpacing;
  final double thickness;

  const DashedLine({
    super.key,
    this.width = double.infinity,
    this.direction = Axis.horizontal,
    this.color = AppThemeData.lightBorder,
    this.dashWidth = 5,
    this.dashSpacing = 3,
    this.thickness = 1,
  });

  @override
  Widget build(BuildContext context) {
    return direction == Axis.horizontal
        ? SizedBox(
            width: width,
            height: thickness,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final dashCount =
                    (constraints.maxWidth / (dashWidth + dashSpacing)).floor();

                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(dashCount, (_) {
                    return SizedBox(
                      width: dashWidth,
                      height: thickness,
                      child: DecoratedBox(
                        decoration: BoxDecoration(color: color),
                      ),
                    );
                  }),
                );
              },
            ),
          )
        : SizedBox(
            height: width,
            width: thickness,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final dashCount =
                    (constraints.maxHeight / (dashWidth + dashSpacing)).floor();

                return Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(dashCount, (_) {
                    return SizedBox(
                      height: dashWidth,
                      width: thickness,
                      child: DecoratedBox(
                        decoration: BoxDecoration(color: color),
                      ),
                    );
                  }),
                );
              },
            ),
          );
  }
}
