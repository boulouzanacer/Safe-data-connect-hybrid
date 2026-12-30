import 'package:flutter_test/flutter_test.dart';
import 'package:safe_data_connect_flutter/core/constants/app_constants.dart';

void main() {
  test('le code revendeur 0000 correspond a SAFE SOFT', () {
    expect(AppConstants.resellerCodes['0000'], 'SAFE SOFT');
  });

  test('un code revendeur inconnu n\'a pas de revendeur associe', () {
    expect(AppConstants.resellerCodes['9999'], isNull);
  });
}
