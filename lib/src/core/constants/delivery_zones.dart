/// Delivery coverage: Rawalpindi & Islamabad only.
///
/// Each area belongs to a zone with a flat delivery fee. Edit fees/areas here.
/// Orders at or above [freeDeliveryThreshold] ship free in every zone.
class DeliveryZone {
  const DeliveryZone({
    required this.name,
    required this.fee,
    required this.areas,
  });

  final String name;
  final double fee;
  final List<String> areas;
}

class DeliveryZones {
  DeliveryZones._();

  static const double freeDeliveryThreshold = 5000;

  static const Map<String, List<DeliveryZone>> byCity = {
    'Islamabad': [
      DeliveryZone(
        name: 'Islamabad Central',
        fee: 250,
        areas: [
          'Blue Area', 'E-7', 'E-11', 'F-6', 'F-7', 'F-8', 'F-10', 'F-11',
          'G-6', 'G-7', 'G-8', 'G-9', 'G-10', 'G-11',
        ],
      ),
      DeliveryZone(
        name: 'Islamabad Outer',
        fee: 350,
        areas: [
          'G-13', 'G-14', 'G-15', 'H-8', 'H-13', 'I-8', 'I-9', 'I-10',
          'I-11', 'I-14', 'D-12', 'B-17', 'Gulberg Greens',
          'PWD / Police Foundation', 'Bani Gala', 'Chak Shahzad',
        ],
      ),
      DeliveryZone(
        name: 'DHA / Bahria (Islamabad side)',
        fee: 350,
        areas: [
          'DHA Phase 1', 'DHA Phase 2', 'Bahria Enclave',
          'Bahria Town Phase 1-6', 'Gulberg Residencia',
        ],
      ),
    ],
    'Rawalpindi': [
      DeliveryZone(
        name: 'Rawalpindi City',
        fee: 250,
        areas: [
          'Saddar', 'Satellite Town', 'Commercial Market', 'Committee Chowk',
          'Raja Bazar', 'Murree Road', '6th Road', 'Chandni Chowk',
          'Peshawar Road', 'Westridge', 'Tench Bhatta',
        ],
      ),
      DeliveryZone(
        name: 'Rawalpindi Cantt & Chaklala',
        fee: 300,
        areas: [
          'Rawalpindi Cantt', 'Chaklala Scheme 1-3', 'Askari Colonies',
          'Lalazar', 'Gulistan Colony', 'Harley Street',
        ],
      ),
      DeliveryZone(
        name: 'Rawalpindi Outer',
        fee: 350,
        areas: [
          'Bahria Town Phase 7-8', 'DHA Phase 2 (GT Road side)',
          'Adiala Road', 'Gulraiz', 'Media Town', 'PWD Housing',
          'Airport Housing Society', 'Soan Garden',
        ],
      ),
    ],
  };

  static List<String> get cities => byCity.keys.toList();

  static List<String> areasFor(String city) =>
      [for (final z in byCity[city] ?? const <DeliveryZone>[]) ...z.areas];

  static DeliveryZone? zoneFor(String city, String area) {
    for (final z in byCity[city] ?? const <DeliveryZone>[]) {
      if (z.areas.contains(area)) return z;
    }
    return null;
  }

  /// Fee for an order; null when the area is not selected / not covered.
  static double? feeFor(String city, String area, double subtotal) {
    final zone = zoneFor(city, area);
    if (zone == null) return null;
    if (subtotal <= 0 || subtotal >= freeDeliveryThreshold) return 0;
    return zone.fee;
  }
}
