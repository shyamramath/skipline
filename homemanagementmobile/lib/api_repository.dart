import 'dart:convert';

import 'package:http/http.dart' as http;

import 'models.dart';
import 'repository.dart';
import 'token_store.dart';

const _defaultUrl = String.fromEnvironment(
  'API_URL',
  defaultValue: 'http://localhost:8080/api',
);

/// Talks to the Spring Boot backend. Address search always does; homes and
/// inspections do once logged in, and use the in-memory sample in the preview.
class ApiRepository extends SampleRepository {
  ApiRepository({
    required this.tokens,
    http.Client? client,
    this.baseUrl = _defaultUrl,
  }) : _client = client ?? http.Client();

  static const _timeout = Duration(seconds: 20);

  final TokenStore tokens;
  final http.Client _client;
  final String baseUrl;
  String? _token;

  @override
  Future<void> signIn(String googleIdToken) async {
    final response = await _post('/auth/mobile/google', {
      'idToken': googleIdToken,
    });
    if (response.statusCode == 401) {
      throw const UserMessage('Google login failed. Please try again.');
    }
    _check(response);
    final token = (_decode(response) as Map<String, dynamic>)['token'];
    _token = token as String;
    await tokens.write(token);
  }

  @override
  Future<bool> restore() async => (_token = await tokens.read()) != null;

  @override
  Future<void> signOut() async {
    if (_token == null) return;
    try {
      await _post('/auth/mobile/logout', const {});
    } catch (_) {
      // Offline: still log out on this phone. The backend's copy will expire.
    } finally {
      _token = null;
      await tokens.clear();
    }
  }

  @override
  bool get hasAccount => _token != null;

  @override
  Future<void> deleteAccount() async {
    final response = await _client
        .delete(Uri.parse('$baseUrl/user'), headers: _headers)
        .timeout(_timeout);
    if (response.statusCode != 204) _check(response);
    // The backend has already ended every login of this account
    _token = null;
    await tokens.clear();
  }

  @override
  Future<List<Address>> searchAddresses(String query) async {
    final response = await _get('/address/suggestions', {
      'search': query.trim(),
    });
    _check(response);
    return _list(response, Address.fromJson);
  }

  @override
  Future<Home?> findHome(Address address) async {
    final response = await _post('/home/property', {'address': address.full});
    if (response.statusCode == 404) return null;
    // Here a 401 is about the backend's RentCast key, not the user's login
    if (response.statusCode == 401) throw http.ClientException('RentCast key');
    _check(response);
    return _list(response, Home.fromJson).firstOrNull;
  }

  @override
  Future<List<Home>> myHomes() async {
    if (_token == null) return super.myHomes();
    final response = await _get('/home/myhomes');
    _check(response);
    return _list(response, Home.fromJson);
  }

  @override
  Future<void> addHome(Home home) async {
    if (_token == null) return super.addHome(home);
    final response = await _post('/home/save', {
      ...home.json,
      'assessorID': home.assessorId,
    });
    if (response.statusCode == 409) {
      throw const UserMessage('This home has already been added.');
    }
    _check(response);
  }

  @override
  Future<List<Inspection>> myInspections() async {
    if (_token == null) return super.myInspections();
    final response = await _get('/inspection/my');
    _check(response);
    return _list(response, Inspection.fromJson);
  }

  @override
  Future<void> schedule(Inspection inspection) async {
    if (_token == null) return super.schedule(inspection);
    _check(await _post('/inspection/schedule', inspection.toRequest()));
  }

  Map<String, String> get _headers => {
    'Accept': 'application/json',
    if (_token != null) 'Authorization': 'Bearer $_token',
  };

  Future<http.Response> _get(String path, [Map<String, String>? query]) =>
      _client
          .get(
            Uri.parse('$baseUrl$path').replace(queryParameters: query),
            headers: _headers,
          )
          .timeout(_timeout);

  Future<http.Response> _post(String path, Map<String, dynamic> body) => _client
      .post(
        Uri.parse('$baseUrl$path'),
        headers: {..._headers, 'Content-Type': 'application/json'},
        body: jsonEncode(body),
      )
      .timeout(_timeout);

  static void _check(http.Response response) {
    if (response.statusCode == 401) throw SessionExpired();
    if (response.statusCode != 200) {
      throw http.ClientException('Status ${response.statusCode}');
    }
  }

  // Reads the bytes as UTF-8, whatever character set the header claims
  static Object? _decode(http.Response response) =>
      jsonDecode(utf8.decode(response.bodyBytes));

  static List<T> _list<T>(
    http.Response response,
    T Function(Map<String, dynamic>) fromJson,
  ) => [
    for (final item in _decode(response) as List)
      fromJson(item as Map<String, dynamic>),
  ];
}
