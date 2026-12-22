import 'package:butter_base/src/core/utils/delivery_schedule.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('same-day slots respect 3h lead', () {
    final now = DateTime(2026, 12, 22, 12, 30);
    final slots = DeliverySchedule.slotsFor(now, hasCustomCake: false, now: now);
    // 14:00 is only 1.5h away -> excluded; 17:00 and 20:00 remain.
    expect(slots.map((s) => s.startHour), [17, 20]);
  });

  test('late night rolls to tomorrow', () {
    final now = DateTime(2026, 12, 22, 21, 0);
    final dates = DeliverySchedule.availableDates(hasCustomCake: false, now: now);
    expect(dates.first, DateTime(2026, 12, 23));
  });

  test('custom cake needs 48h notice', () {
    final now = DateTime(2026, 12, 22, 12, 0);
    final dates = DeliverySchedule.availableDates(hasCustomCake: true, now: now);
    expect(dates.first, DateTime(2026, 12, 24));
    final slots =
        DeliverySchedule.slotsFor(dates.first, hasCustomCake: true, now: now);
    expect(slots.first.startHour, 14);
  });

  test('isoDate pads', () {
    expect(DeliverySchedule.isoDate(DateTime(2026, 1, 5)), '2026-01-05');
  });
}
