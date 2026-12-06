import 'package:get/get.dart';

/// Fail-closed gate shared by legacy checkout entry points. A gateway is not
/// considered usable merely because remote settings say it is active; Koolbox
/// has no approved server-verified processor integration yet.
String? missingPaymentGatewayConfig(String _selectedName) {
  return "Online payments are disabled until a provider is approved and verified on the server."
      .tr;
}
