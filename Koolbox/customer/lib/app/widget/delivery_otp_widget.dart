import 'package:customer/app/widget/text_widget.dart';
import 'package:customer/themes/app_theme_data.dart';
import 'package:customer/utils/fire_store_utils.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class DeliveryOtpWidget extends StatelessWidget {
  const DeliveryOtpWidget({super.key, required this.orderId});

  final String orderId;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: FireStoreUtils.getOrderDeliveryOtp(orderId),
      builder: (context, snapshot) {
        final color = Theme.of(context).brightness == Brightness.dark
            ? AppThemeData.grey100
            : AppThemeData.grey1000;
        final otp = snapshot.data;
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextCustom(
              title: 'OTP : '.tr,
              color: color,
              fontSize: 14,
            ),
            if (snapshot.connectionState == ConnectionState.waiting)
              const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(strokeWidth: 1.5),
              )
            else if (otp == null || otp.isEmpty)
              TextCustom(
                title: 'Unavailable'.tr,
                color: AppThemeData.grey500,
                fontSize: 13,
              )
            else
              ...otp.split('').map(
                    (digit) => Container(
                      height: 24,
                      width: 20,
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: AppThemeData.grey500),
                      ),
                      child: TextCustom(
                        title: digit,
                        color: color,
                        fontSize: 14,
                      ),
                    ),
                  ),
          ],
        );
      },
    );
  }
}
