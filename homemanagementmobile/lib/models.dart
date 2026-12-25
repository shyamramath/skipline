/// A home, as returned by the backend's property and inventory endpoints.
class Home {
  const Home({
    required this.assessorId,
    required this.addressLine1,
    required this.city,
    required this.state,
    required this.zipCode,
    this.propertyType,
    this.bedrooms,
    this.bathrooms,
    this.squareFootage,
    this.yearBuilt,
    this.ownerNames = const [],
    this.ownerMailingAddress,
    this.ownerOccupied,
  });

  factory Home.fromJson(Map<String, dynamic> json) {
    final line1 = json['addressLine1'] as String? ?? '';
    final line2 = json['addressLine2'] as String? ?? '';
    // Left out by the backend when the user isn't allowed to see it
    final owner = json['owner'] as Map<String, dynamic>? ?? const {};
    final mailing = owner['mailingAddress'] as Map<String, dynamic>?;
    return Home(
      // Some counties have no assessor ID, so fall back to RentCast's own ID
      assessorId:
          json['assessorID'] as String? ??
          json['id'] as String? ??
          json['formattedAddress'] as String? ??
          line1,
      addressLine1: line2.isEmpty ? line1 : '$line1, $line2',
      city: json['city'] as String? ?? '',
      state: json['state'] as String? ?? '',
      zipCode: json['zipCode'] as String? ?? '',
      propertyType: json['propertyType'] as String?,
      bedrooms: (json['bedrooms'] as num?)?.toInt(),
      bathrooms: (json['bathrooms'] as num?)?.toDouble(),
      squareFootage: (json['squareFootage'] as num?)?.toInt(),
      yearBuilt: (json['yearBuilt'] as num?)?.toInt(),
      ownerNames: [...?(owner['names'] as List?)?.whereType<String>()],
      ownerMailingAddress: mailing?['formattedAddress'] as String?,
      ownerOccupied: json['ownerOccupied'] as bool?,
    );
  }

  final String assessorId;
  final String addressLine1;
  final String city;
  final String state;
  final String zipCode;
  final String? propertyType;
  final int? bedrooms;
  final double? bathrooms;
  final int? squareFootage;
  final int? yearBuilt;
  final List<String> ownerNames;
  final String? ownerMailingAddress;
  final bool? ownerOccupied;

  String get cityLine => '$city, $state $zipCode';
  String get fullAddress => '$addressLine1, $cityLine';
}

enum InspectionType {
  general('General'),
  roof('Roof'),
  hvac('HVAC'),
  plumbing('Plumbing'),
  electrical('Electrical'),
  pestControl('Pest Control');

  const InspectionType(this.label);
  final String label;
}

enum InspectionStatus {
  scheduled('Scheduled'),
  inProgress('In Progress'),
  completed('Completed');

  const InspectionStatus(this.label);
  final String label;
}

const timeSlots = [
  '9:00 AM – 12:00 PM',
  '12:00 PM – 3:00 PM',
  '3:00 PM – 6:00 PM',
  '6:00 PM – 8:00 PM',
];

class Inspection {
  const Inspection({
    required this.home,
    required this.types,
    required this.date,
    required this.timeSlot,
    this.notes = '',
    this.status = InspectionStatus.scheduled,
  });

  final Home home;
  final Set<InspectionType> types;
  final DateTime date;
  final String timeSlot;
  final String notes;
  final InspectionStatus status;

  String get typeLabels => InspectionType.values
      .where(types.contains)
      .map((type) => type.label)
      .join(', ');
}

/// A suggested address, before we know anything about the home.
class Address {
  const Address({
    required this.street,
    required this.city,
    required this.state,
    required this.zipCode,
    this.unit = '',
  });

  factory Address.fromJson(Map<String, dynamic> json) {
    // For a building with several units, "secondary" is only a word like "Apt"
    final units = json['entries'] as num? ?? 0;
    return Address(
      street: json['street_line'] as String? ?? '',
      unit: units > 1 ? '' : json['secondary'] as String? ?? '',
      city: json['city'] as String? ?? '',
      state: json['state'] as String? ?? '',
      zipCode: json['zipcode'] as String? ?? '',
    );
  }

  final String street;
  final String unit;
  final String city;
  final String state;
  final String zipCode;

  String get streetLine => unit.isEmpty ? street : '$street, $unit';
  String get cityLine => '$city, $state $zipCode'.trim();
  String get full => '$streetLine, $cityLine';
}
