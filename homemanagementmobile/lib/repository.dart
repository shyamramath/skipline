import 'models.dart';

/// Where the app gets its data. The backend version will implement this too,
/// so the screens won't need to change.
abstract class Repository {
  Future<List<Home>> searchHomes(String query);
  Future<List<Home>> myHomes();
  Future<void> addHome(Home home);
  Future<List<Inspection>> myInspections();
  Future<void> schedule(Inspection inspection);
}

/// Made-up data held in memory. It resets when the app restarts.
class SampleRepository implements Repository {
  static const _allHomes = [
    Home(
      assessorId: 'SAMPLE-1',
      addressLine1: '100 Sample Oak Ln',
      city: 'Austin',
      state: 'TX',
      zipCode: '78701',
      propertyType: 'Single Family',
      bedrooms: 3,
      bathrooms: 2,
      squareFootage: 1850,
      yearBuilt: 1998,
    ),
    Home(
      assessorId: 'SAMPLE-2',
      addressLine1: '200 Sample Creek Dr',
      city: 'Round Rock',
      state: 'TX',
      zipCode: '78664',
      propertyType: 'Townhouse',
      bathrooms: 2.5,
      squareFootage: 1420,
      yearBuilt: 2012,
    ),
    Home(
      assessorId: 'SAMPLE-3',
      addressLine1: '300 Sample Ridge Ct',
      city: 'Leander',
      state: 'TX',
      zipCode: '78641',
      propertyType: 'Single Family',
      bedrooms: 4,
      bathrooms: 3.5,
      squareFootage: 3100,
      yearBuilt: 2016,
    ),
  ];

  final _homes = <Home>[_allHomes.first];
  final _inspections = <Inspection>[];

  @override
  Future<List<Home>> searchHomes(String query) async {
    final text = query.trim().toLowerCase();
    return _allHomes
        .where((home) => home.fullAddress.toLowerCase().contains(text))
        .toList();
  }

  @override
  Future<List<Home>> myHomes() async => List.of(_homes);

  @override
  Future<void> addHome(Home home) async => _homes.add(home);

  @override
  Future<List<Inspection>> myInspections() async =>
      _inspections.reversed.toList();

  @override
  Future<void> schedule(Inspection inspection) async =>
      _inspections.add(inspection);
}
