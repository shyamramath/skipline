import 'dart:convert';

import 'package:aneighbour/api_repository.dart';
import 'package:aneighbour/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _address = Address(
  street: '1 Main St',
  unit: 'Apt 4',
  city: 'Austin',
  state: 'TX',
  zipCode: '78701',
);

ApiRepository _answering(int status, Object body, [List<http.Request>? log]) =>
    ApiRepository(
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
}
