/// Delivery date & time-slot rules for checkout.
///
/// - Regular orders need [regularLeadHours] before a slot starts (same-day OK
///   while there is time left today).
/// - Orders containing a custom cake need [customCakeLeadHours] notice.
class DeliverySlot {
  const DeliverySlot(this.label, this.startHour);
  final String label;
  final int startHour; // 24h clock
}

class DeliverySchedule {
  DeliverySchedule._();

  static const int regularLeadHours = 3;
  static const int customCakeLeadHours = 48;
  static const int daysAhead = 14;

  static const List<DeliverySlot> slots = [
    DeliverySlot('11:00 AM – 2:00 PM', 11),
    DeliverySlot('2:00 PM – 5:00 PM', 14),
    DeliverySlot('5:00 PM – 8:00 PM', 17),
    DeliverySlot('8:00 PM – 10:00 PM', 20),
  ];

  static Duration lead({required bool hasCustomCake}) => Duration(
        hours: hasCustomCake ? customCakeLeadHours : regularLeadHours,
      );

  /// Slots still bookable on [day] given the current time and lead.
  static List<DeliverySlot> slotsFor(
    DateTime day, {
    required bool hasCustomCake,
    DateTime? now,
  }) {
    final earliest = (now ?? DateTime.now()).add(lead(hasCustomCake: hasCustomCake));
    return slots
        .where((s) => DateTime(day.year, day.month, day.day, s.startHour)
            .isAfter(earliest))
        .toList();
  }

  /// Next [daysAhead] days that still have at least one open slot.
  static List<DateTime> availableDates({
    required bool hasCustomCake,
    DateTime? now,
  }) {
    final n = now ?? DateTime.now();
    final today = DateTime(n.year, n.month, n.day);
    return [
      for (var i = 0; i < daysAhead + 3; i++) today.add(Duration(days: i)),
    ]
        .where((d) => slotsFor(d, hasCustomCake: hasCustomCake, now: n).isNotEmpty)
        .take(daysAhead)
        .toList();
  }

  static String isoDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
