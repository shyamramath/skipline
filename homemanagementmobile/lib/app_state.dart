import 'package:flutter/widgets.dart';

import 'models.dart';
import 'repository.dart';

class AppState extends ChangeNotifier {
  AppState(this._repository);

  final Repository _repository;

  bool signedIn = false;

  /// True until we know whether there is a login from last time.
  bool starting = false;

  /// Shown on the login screen, for example after a login has expired.
  String? notice;

  List<Home> homes = const [];
  List<Inspection> inspections = const [];

  Future<void> restore() async {
    starting = true;
    notifyListeners();
    try {
      if (await _repository.restore()) await _enter();
    } on SessionExpired {
      await _expire();
    } catch (error) {
      // Keeps the saved login, because the backend may only be unreachable
      notice = 'We couldn\'t reach HandyNeighbour. Please try again later.';
    }
    starting = false;
    notifyListeners();
  }

  Future<void> signIn(String googleIdToken) async {
    await _repository.signIn(googleIdToken);
    await _enter();
    notifyListeners();
  }

  /// Looks around without an account.
  Future<void> startPreview() async {
    await _repository.signOut();
    await _enter();
    notifyListeners();
  }

  Future<void> signOut() async {
    _leave();
    notifyListeners();
    await _repository.signOut();
  }

  bool get hasAccount => _repository.hasAccount;

  Future<void> deleteAccount() => _change(() async {
    await _repository.deleteAccount();
    _leave();
    notice = 'Your account has been deleted.';
  });

  Future<void> _enter() async {
    homes = await _repository.myHomes();
    inspections = await _repository.myInspections();
    notice = null;
    signedIn = true;
  }

  void _leave() {
    signedIn = false;
    homes = const [];
    inspections = const [];
  }

  Future<void> _expire() async {
    _leave();
    notice = 'Please log in again. Your session has expired.';
    notifyListeners();
    await _repository.signOut();
  }

  /// Returns to the login screen if the backend no longer accepts our login.
  Future<void> _change(Future<void> Function() action) async {
    try {
      await action();
    } on SessionExpired {
      await _expire();
      rethrow;
    }
    notifyListeners();
  }

  bool owns(Home home) =>
      homes.any((owned) => owned.assessorId == home.assessorId);

  Future<List<Address>> searchAddresses(String query) =>
      _repository.searchAddresses(query);

  Future<Home?> findHome(Address address) => _repository.findHome(address);

  Future<void> addHome(Home home) async {
    if (owns(home)) return;
    await _change(() async {
      await _repository.addHome(home);
      homes = await _repository.myHomes();
    });
  }

  Future<void> schedule(Inspection inspection) async {
    await _change(() => _repository.schedule(inspection));
    // It's booked by now, so a failed refresh must not invite a second booking
    try {
      inspections = await _repository.myInspections();
    } catch (_) {
      inspections = [inspection, ...inspections];
    }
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
