import 'dart:convert';

import 'package:http/http.dart' as http;

import 'models.dart';
import 'repository.dart';

const _defaultUrl = String.fromEnvironment(
  'API_URL',
  defaultValue: 'http://localhost:8080/api',
);

/// Address search and home details from the Spring Boot backend.
/// Everything else needs a login, so it still uses the in-memory sample.
class ApiRepository extends SampleRepository {
  ApiRepository({http.Client? client, this.baseUrl = _defaultUrl})
    : _client = client ?? http.Client();

  static const _timeout = Duration(seconds: 20);

  final http.Client _client;
  final String baseUrl;

  @override
  Future<List<Address>> searchAddresses(String query) async {
    final url = Uri.parse('$baseUrl/address/suggestions')
        .replace(queryParameters: {'search': query.trim()});
    final response = await _client.get(url).timeout(_timeout);
    _check(response);
    return [
      for (final item in _decode(response) as List)
        Address.fromJson(item as Map<String, dynamic>),
    ];
  }

  @override
  Future<Home?> findHome(Address address) async {
    final response = await _client
        .post(
          Uri.parse('$baseUrl/home/property'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'address': address.full}),
        )
        .timeout(_timeout);
    if (response.statusCode == 404) return null;
    _check(response);
    final homes = _decode(response) as List;
    return homes.isEmpty
        ? null
        : Home.fromJson(homes.first as Map<String, dynamic>);
  }

  static void _check(http.Response response) {
    if (response.statusCode != 200) {
      throw http.ClientException('Status ${response.statusCode}');
    }
  }

  // Reads the bytes as UTF-8, whatever character set the header claims
  static Object? _decode(http.Response response) =>
      jsonDecode(utf8.decode(response.bodyBytes));
}
