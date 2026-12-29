import 'dart:convert';

import 'package:aneighbour/api_repository.dart';
import 'package:aneighbour/app_state.dart';
import 'package:aneighbour/models.dart';
import 'package:aneighbour/repository.dart';
import 'package:aneighbour/token_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class MemoryTokenStore implements TokenStore {
  MemoryTokenStore([this.token]);

  String? token;

  @override
  Future<String?> read() async => token;

  @override
  Future<void> write(String token) async => this.token = token;

  @override
  Future<void> clear() async => token = null;
}

const _address = Address(
  street: '1 Main St',
  unit: 'Apt 4',
  city: 'Austin',
  state: 'TX',
  zipCode: '78701',
);

ApiRepository _answering(int status, Object body, [List<http.Request>? log]) =>
    ApiRepository(
      tokens: MemoryTokenStore(),
      baseUrl: 'http://test/api',
      client: MockClient((request) async {
        log?.add(request);
        return http.Response(jsonEncode(body), status);
      }),
    );

void main() {
  test('reads address suggestions', () async {
    final requests = <http.Request>[];
    final results = await _answering(200, [
      {
        'street_line': '1 Main St',
        'secondary': 'Apt 4',
        'city': 'Austin',
        'state': 'TX',
        'zipcode': '78701',
        'entries': 1,
      },
      {
        'street_line': '2 Main St',
        'secondary': 'Apt',
        'city': 'Austin',
        'state': 'TX',
        'zipcode': '78701',
        'entries': 12,
      },
    ], requests).searchAddresses(' 1 Main & Oak ');

    expect(requests.single.url.queryParameters['search'], '1 Main & Oak');
    expect(results.first.full, '1 Main St, Apt 4, Austin, TX 78701');
    expect(results.last.full, '2 Main St, Austin, TX 78701');
  });

  test('reads a home with missing details', () async {
    final requests = <http.Request>[];
    final home = await _answering(200, [
      {
        'id': 'rentcast-id',
        'addressLine1': '1 Main St',
        'addressLine2': null,
        'city': 'Austin',
        'state': 'TX',
        'zipCode': '78701',
        'bathrooms': 2,
      },
    ], requests).findHome(_address);

    expect(jsonDecode(requests.single.body), {'address': _address.full});
    expect(home!.assessorId, 'rentcast-id');
    expect(home.bathrooms, 2.0);
    expect(home.bedrooms, isNull);
  });

  test('reads the owner, or leaves it empty when hidden', () async {
    Future<Home?> find(Map<String, Object?> json) =>
        _answering(200, [json]).findHome(_address);

    final shown = await find({
      'id': '1',
      'ownerOccupied': false,
      'owner': {
        'names': ['Pat Doe'],
        'mailingAddress': {'formattedAddress': '9 Oak St, Austin, TX 78702'},
      },
    });
    expect(shown!.ownerNames, ['Pat Doe']);
    expect(shown.ownerMailingAddress, '9 Oak St, Austin, TX 78702');
    expect(shown.ownerOccupied, isFalse);

    final hidden = await find({'id': '1'});
    expect(hidden!.ownerNames, isEmpty);
    expect(hidden.ownerMailingAddress, isNull);
  });

  test('tells "not found" apart from a failure', () async {
    expect(await _answering(404, {}).findHome(_address), isNull);
    expect(await _answering(200, []).findHome(_address), isNull);
    expect(_answering(401, {}).findHome(_address), throwsException);
    expect(_answering(502, {}).searchAddresses('main'), throwsException);
  });

  group('logged in', () {
    late List<http.Request> requests;
    late MemoryTokenStore tokens;
    late Map<String, (int, Object)> answers;
    late AppState state;

    setUp(() {
      requests = [];
      tokens = MemoryTokenStore();
      answers = {
        '/auth/mobile/google': (200, {'token': 'our-token'}),
        '/auth/mobile/logout': (204, ''),
        '/home/myhomes': (
          200,
          [
            {
              'assessorID': 'A1',
              'addressLine1': '1 Main St',
              'owner': {'ownerName': 'Pat Doe'},
            },
          ],
        ),
        '/inspection/my': (
          200,
          [
            {
              'assessorId': 'A1',
              'propertyAddress': '1 Main St',
              'inspectionTypes': 'roof,pest-control',
              'scheduledDate': '2027-01-05',
              'timeSlot': '9:00 AM – 12:00 PM',
              'status': 'IN-PROGRESS',
            },
          ],
        ),
        '/home/save': (200, 'saved'),
        '/user': (204, ''),
        '/inspection/schedule': (200, 'scheduled'),
      };
      state = AppState(
        ApiRepository(
          tokens: tokens,
          baseUrl: 'http://test/api',
          client: MockClient((request) async {
            requests.add(request);
            final path = request.url.path.replaceFirst('/api', '');
            final (status, body) = answers[path]!;
            return http.Response.bytes(utf8.encode(jsonEncode(body)), status);
          }),
        ),
      );
    });

    final booking = Inspection(
      assessorId: 'A1',
      address: '1 Main St',
      types: {InspectionType.pestControl},
      date: DateTime(2027, 1, 5),
      timeSlot: '9:00 AM – 12:00 PM',
    );

    test('loads real homes and inspections', () async {
      await state.signIn('google-token');
      expect(tokens.token, 'our-token');
      expect(requests.last.headers['Authorization'], 'Bearer our-token');
      expect(state.homes.single.ownerNames, ['Pat Doe']);
      expect(state.inspections.single.typeLabels, 'Roof, Pest Control');
      expect(state.inspections.single.status, InspectionStatus.inProgress);

      await state.signOut();
      expect(tokens.token, isNull);
      expect(state.homes, isEmpty);
    });

    test('saves every detail of a home, and explains duplicates', () async {
      await state.signIn('google-token');
      final home = Home.fromJson({
        'id': 'rentcast-id',
        'addressLine1': '2 Oak St',
        'propertyTaxes': {
          '2025': {'total': 100},
        },
      });
      await state.addHome(home);
      final save = requests.firstWhere((r) => r.url.path.endsWith('/save'));
      expect(jsonDecode(save.body), {
        ...home.json,
        'assessorID': 'rentcast-id',
      });

      answers['/home/save'] = (409, 'exists');
      await expectLater(state.addHome(home), throwsA(isA<UserMessage>()));
    });

    test('books an inspection in the backend format', () async {
      await state.signIn('google-token');
      await state.schedule(booking);
      final sent = requests.firstWhere((r) => r.url.path.endsWith('/schedule'));
      expect(jsonDecode(sent.body), {
        'assessorId': 'A1',
        'inspectionTypes': ['pest-control'],
        'date': '2027-01-05',
        'time': '9:00 AM – 12:00 PM',
        'notes': '',
      });
    });

    test('returns to the login screen when the login expires', () async {
      await state.signIn('google-token');
      answers['/inspection/schedule'] = (401, '');
      await expectLater(
        state.schedule(booking),
        throwsA(isA<SessionExpired>()),
      );
      expect(state.signedIn, isFalse);
      expect(state.notice, contains('log in again'));
      expect(tokens.token, isNull);
    });

    test('deletes the account, and stays logged in if that fails', () async {
      await state.signIn('google-token');
      expect(state.hasAccount, isTrue);
      answers['/user'] = (500, '');
      await expectLater(state.deleteAccount(), throwsException);
      expect(state.signedIn, isTrue);
      expect(tokens.token, 'our-token');

      answers['/user'] = (204, '');
      await state.deleteAccount();
      expect(requests.last.method, 'DELETE');
      expect(requests.last.headers['Authorization'], 'Bearer our-token');
      expect(tokens.token, isNull);
      expect(state.signedIn, isFalse);
      expect(state.hasAccount, isFalse);
      expect(state.homes, isEmpty);
    });

    test('stays logged in after a restart, even if offline once', () async {
      tokens.token = 'our-token';
      answers['/home/myhomes'] = (502, '');
      await state.restore();
      expect(state.signedIn, isFalse);
      expect(tokens.token, 'our-token');

      answers['/home/myhomes'] = (200, []);
      await state.restore();
      expect(state.signedIn, isTrue);
    });

    test('the preview never sends homes or bookings', () async {
      await state.startPreview();
      await state.addHome(
        const Home(
          assessorId: 'X',
          addressLine1: '',
          city: '',
          state: '',
          zipCode: '',
        ),
      );
      await state.schedule(booking);
      expect(requests, isEmpty);
    });
  });
}
