import 'dart:convert';

import 'package:collection/collection.dart';
import 'package:evostream/data/sync/merge.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Answers as the server of a team does, with the account "edzo" whose
/// password is "titkos-jelszo". See server/README.md.
class FakeServer {
  final records = <String, Map<String, dynamic>>{};
  int rev = 0;

  final tokens = <String>{};

  /// The requests served, by route.
  final requests = <String>[];

  /// Makes every request fail with this error.
  String? error;

  /// The role of the account.
  String role = 'coach';

  int pageSize = 3;

  /// The accounts, as the devices request gives them.
  final accounts = <Map<String, dynamic>>[];

  late final http.Client client = MockClient(handle);

  Map<String, dynamic> get user => {
    'id': 1,
    'username': 'edzo',
    'role': role,
    'profileId': '00000000-0000-4000-8000-000000000001',
    'name': 'Edit',
  };

  Future<http.Response> handle(http.Request request) async {
    final route = request.url.queryParameters['r']!;
    requests.add(route);
    final token = request.headers['Authorization']?.split(' ').last;
    final body = request.body.isEmpty
        ? const <String, dynamic>{}
        : jsonDecode(request.body) as Map<String, dynamic>;
    if (error != null) return _answer(503, {'error': error});
    final signedIn = tokens.contains(token);
    return switch (route) {
      'info' => _answer(200, {
        'app': 'evostream',
        'api': 1,
        'installed': true,
        'authorization': token != null,
      }),
      'login' when body['password'] != 'titkos-jelszo' => _answer(401, {
        'error': 'wrong_credentials',
      }),
      'join' when body['code'] != 'ABCDE-12345' => _answer(403, {
        'error': 'wrong_code',
      }),
      'login' || 'join' => _answer(200, {'token': _signIn(), 'user': user}),
      _ when !signedIn => _answer(401, {'error': 'unauthorized'}),
      'logout' => _answer(200, {'done': tokens.remove(token)}),
      'sync/push' => _answer(200, {
        'results': [
          for (final record in body['records'] as List)
            _save(record as Map<String, dynamic>),
        ],
      }),
      'sync/pull' => _answer(
        200,
        _pull(int.parse(request.url.queryParameters['since']!)),
      ),
      'invites' when request.method == 'POST' => _answer(200, {
        'code': 'ABCDE-12345',
        'expiresAt': DateTime(2027).millisecondsSinceEpoch,
      }),
      'invites' => _answer(200, {'invites': <Object>[]}),
      'devices' => _answer(200, {'accounts': accounts}),
      _ => _answer(404, {'error': 'not_found'}),
    };
  }

  http.Response _answer(int status, Map<String, dynamic> body) =>
      http.Response.bytes(utf8.encode(jsonEncode(body)), status);

  String _signIn() {
    final token = 'token-${tokens.length}';
    tokens.add(token);
    return token;
  }

  Map<String, dynamic> _save(Map<String, dynamic> record) {
    final uuid = record['uuid'] as String;
    final stored = records[uuid];
    if (stored == null && record['data'] == null) return {'rev': null};
    if (stored != null) {
      if (sameData(stored['data'], record['data'])) {
        return {'rev': stored['rev']};
      }
      if (stored['rev'] != record['rev']) return {'conflict': stored};
    }
    records[uuid] = {...record, 'rev': ++rev};
    return {'rev': rev};
  }

  Map<String, dynamic> _pull(int since) {
    final changes = records.values
        .where((record) => (record['rev'] as int) > since)
        .sortedBy((record) => record['rev'] as int);
    final page = changes.take(pageSize).toList();
    return {
      'records': page,
      'rev': page.isEmpty ? since : page.last['rev'],
      'more': changes.length > pageSize,
    };
  }
}
