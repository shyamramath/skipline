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
    this.json = const {},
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
      // Search results list every owner; saved homes keep only the first
      ownerNames: [
        ...(owner['names'] as List? ?? [owner['ownerName']])
            .whereType<String>(),
      ],
      ownerMailingAddress: mailing?['formattedAddress'] as String?,
      ownerOccupied: json['ownerOccupied'] as bool?,
      json: json,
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

  /// Everything the backend sent, so that saving a home keeps the details
  /// this app doesn't show, such as tax history.
  final Map<String, dynamic> json;

  String get cityLine => '$city, $state $zipCode';
  String get fullAddress => '$addressLine1, $cityLine';
}

enum InspectionType {
  general('general', 'General'),
  roof('roof', 'Roof'),
  hvac('hvac', 'HVAC'),
  plumbing('plumbing', 'Plumbing'),
  electrical('electrical', 'Electrical'),
  pestControl('pest-control', 'Pest Control');

  const InspectionType(this.id, this.label);

  /// The value the backend uses
  final String id;
  final String label;
}

enum InspectionStatus {
  scheduled('SCHEDULED', 'Scheduled'),
  inProgress('IN-PROGRESS', 'In Progress'),
  completed('COMPLETED', 'Completed');

  const InspectionStatus(this.id, this.label);

  /// The value the backend uses
  final String id;
  final String label;
}

const timeSlots = [
  '9:00 AM – 12:00 PM',
  '12:00 PM – 3:00 PM',
  '3:00 PM – 6:00 PM',
  '6:00 PM – 8:00 PM',
];

const _slotStartHours = [9, 12, 15, 18];

/// The arrival windows on [date] that haven't started yet.
List<String> openTimeSlots(DateTime date, DateTime now) => [
  for (final (index, slot) in timeSlots.indexed)
    if (DateTime(
      date.year,
      date.month,
      date.day,
      _slotStartHours[index],
    ).isAfter(now))
      slot,
];

class Inspection {
  const Inspection({
    required this.assessorId,
    required this.address,
    required this.types,
    required this.date,
    required this.timeSlot,
    this.notes = '',
    this.status = InspectionStatus.scheduled,
  });

  factory Inspection.fromJson(Map<String, dynamic> json) {
    final types = (json['inspectionTypes'] as String? ?? '').split(',');
    return Inspection(
      assessorId: json['assessorId'] as String? ?? '',
      address: json['propertyAddress'] as String? ?? '',
      types: InspectionType.values
          .where((type) => types.contains(type.id))
          .toSet(),
      date: DateTime.parse(json['scheduledDate'] as String),
      timeSlot: json['timeSlot'] as String? ?? '',
      notes: json['notes'] as String? ?? '',
      status: InspectionStatus.values.firstWhere(
        (status) => status.id == json['status'],
        orElse: () => InspectionStatus.scheduled,
      ),
    );
  }

  final String assessorId;
  final String address;
  final Set<InspectionType> types;
  final DateTime date;
  final String timeSlot;
  final String notes;
  final InspectionStatus status;

  String get typeLabels => InspectionType.values
      .where(types.contains)
      .map((type) => type.label)
      .join(', ');

  /// What the backend expects when booking
  Map<String, dynamic> toRequest() => {
    'assessorId': assessorId,
    'inspectionTypes': [for (final type in types) type.id],
    'date': date.toIso8601String().substring(0, 10),
    'time': timeSlot,
    'notes': notes,
  };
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
