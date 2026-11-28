import 'package:customer/constant/global_controller.dart';
import 'package:customer/themes/app_theme_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('HexColor parses opaque RGB and ARGB values', () {
    expect(HexColor.fromHex('#FF790F'), AppThemeData.brandPrimary);
    expect(HexColor.fromHex('FF112233'), const Color(0xFFFF112233));
  });

  test(
      'HexColor falls back to Koolbox primary for invalid or transparent values',
      () {
    expect(HexColor.fromHex('not-a-color'), AppThemeData.brandPrimary);
    expect(HexColor.fromHex('#00112233'), AppThemeData.brandPrimary);
    expect(HexColor.fromHex('#12345'), AppThemeData.brandPrimary);
  });
}
