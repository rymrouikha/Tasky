import 'package:flutter_test/flutter_test.dart';
import 'package:tasky/core/constants/app_constants.dart';

void main() {
  test('nearestLaunchCity picks the closest launch city', () {
    expect(nearestLaunchCity(36.75, 3.06), 'Alger');
    expect(nearestLaunchCity(36.75, 5.06), 'Béjaïa');
    expect(nearestLaunchCity(35.70, -0.63), 'Oran');
  });

  test('nearestLaunchCity still returns a launch city for a far point', () {
    expect(kLaunchCities, contains(nearestLaunchCity(0, 0)));
  });
}
