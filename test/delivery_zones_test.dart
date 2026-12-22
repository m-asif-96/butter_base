import 'package:butter_base/src/core/constants/delivery_zones.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('only Rawalpindi and Islamabad are served', () {
    expect(DeliveryZones.cities.toSet(), {'Rawalpindi', 'Islamabad'});
  });

  test('fee comes from the area zone', () {
    expect(DeliveryZones.feeFor('Islamabad', 'F-7', 2000), 250);
    expect(DeliveryZones.feeFor('Islamabad', 'Bahria Enclave', 2000), 400);
    expect(DeliveryZones.feeFor('Rawalpindi', 'Saddar', 2000), 250);
  });

  test('free above threshold, null when area unknown', () {
    expect(DeliveryZones.feeFor('Islamabad', 'F-7', 5000), 0);
    expect(DeliveryZones.feeFor('Islamabad', 'Saddar', 2000), isNull);
    expect(DeliveryZones.feeFor('Lahore', 'Gulberg', 2000), isNull);
  });

  test('no area is listed twice in a city', () {
    for (final city in DeliveryZones.cities) {
      final areas = DeliveryZones.areasFor(city);
      expect(areas.toSet().length, areas.length, reason: city);
    }
  });
}
