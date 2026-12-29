import 'models.dart';

/// A problem with a message that is safe to show as it is.
class UserMessage implements Exception {
  const UserMessage(this.text);

  final String text;
}

/// The backend no longer accepts our login.
class SessionExpired implements Exception {}

String errorText(Object error) => error is UserMessage
    ? error.text
    : 'Something went wrong. Please try again.';

/// Where the app gets its data.
abstract class Repository {
  /// Logs in with the token from Google.
  Future<void> signIn(String googleIdToken);

  /// Picks up the login from last time. Returns false if there isn't one.
  Future<bool> restore();

  Future<void> signOut();

  /// False in the preview, where there is no account to delete.
  bool get hasAccount;

  /// Permanently deletes the account and logs out.
  Future<void> deleteAccount();

  Future<List<Address>> searchAddresses(String query);

  /// Returns null when there are no details for this address.
  Future<Home?> findHome(Address address);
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
      ownerNames: ['Sample Owner', 'Second Owner'],
      ownerMailingAddress: '200 Sample Creek Dr, Round Rock, TX 78664',
      ownerOccupied: true,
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

  @override
  Future<void> signIn(String googleIdToken) async {}

  @override
  Future<bool> restore() async => false;

  @override
  Future<void> signOut() async {}

  @override
  bool get hasAccount => false;

  @override
  Future<void> deleteAccount() async {}

  final _homes = <Home>[_allHomes.first];
  final _inspections = <Inspection>[];

  @override
  Future<List<Address>> searchAddresses(String query) async {
    final text = query.trim().toLowerCase();
    return [
      for (final home in _allHomes)
        if (home.fullAddress.toLowerCase().contains(text))
          Address(
            street: home.addressLine1,
            city: home.city,
            state: home.state,
            zipCode: home.zipCode,
          ),
    ];
  }

  @override
  Future<Home?> findHome(Address address) async =>
      _allHomes.where((home) => home.fullAddress == address.full).firstOrNull;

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
