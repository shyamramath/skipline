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
  });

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
