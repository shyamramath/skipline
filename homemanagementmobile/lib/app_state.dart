import 'package:flutter/widgets.dart';

import 'models.dart';
import 'repository.dart';

class AppState extends ChangeNotifier {
  AppState(this._repository);

  final Repository _repository;

  bool signedIn = false;
  List<Home> homes = const [];
  List<Inspection> inspections = const [];

  Future<void> signIn() async {
    homes = await _repository.myHomes();
    inspections = await _repository.myInspections();
    signedIn = true;
    notifyListeners();
  }

  void signOut() {
    signedIn = false;
    homes = const [];
    inspections = const [];
    notifyListeners();
  }

  bool owns(Home home) =>
      homes.any((owned) => owned.assessorId == home.assessorId);

  Future<List<Address>> searchAddresses(String query) =>
      _repository.searchAddresses(query);

  Future<Home?> findHome(Address address) => _repository.findHome(address);

  Future<void> addHome(Home home) async {
    if (owns(home)) return;
    await _repository.addHome(home);
    homes = await _repository.myHomes();
    notifyListeners();
  }

  Future<void> schedule(Inspection inspection) async {
    await _repository.schedule(inspection);
    inspections = await _repository.myInspections();
    notifyListeners();
  }
}

/// Makes [AppState] available to every screen, and rebuilds them on changes.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
    : super(notifier: state);

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}
