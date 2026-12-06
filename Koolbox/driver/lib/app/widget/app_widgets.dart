// ignore_for_file: depend_on_referenced_packages

import 'dart:developer' as developer;
import 'package:intl/intl.dart';

String commonPrice(num price) {
  try {
    var formatter = NumberFormat('#,##,000.00');
    return formatter.format(price);
  } catch (e, stack) {
    developer.log("Error in commonPrice: $e", error: e, stackTrace: stack);
    return price.toString();
  }
}
