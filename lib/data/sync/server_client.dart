import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

/// What went wrong with a request, by the code the server gave or one of
/// these.
class ServerException implements Exception {
  const ServerException(this.code);

  /// No answer came.
  static const unreachable = 'unreachable';

  /// What answered is not a server of the app.
  static const notAServer = 'not_a_server';

  /// The server needs a newer app.
  static const appTooOld = 'app_too_old';

  /// The web server drops the header with the token.
  static const noAuthorization = 'no_authorization';

  /// The token is not valid any more.
  static const unauthorized = 'unauthorized';

  /// The server was updated, but its database was not.
  static const migrationNeeded = 'migration_needed';

  final String code;

  @override
  String toString() => 'ServerException($code)';
}

/// The address of a server, and the invite code if there is one, from what
/// the user typed or scanned. Null when it is not an address.
({Uri server, String? code})? parseServerLink(String text) {
  text = text.trim();
  final uri = Uri.tryParse(text.contains('://') ? text : 'https://$text');
  // What cannot be in a host name is encoded.
  if (uri == null || uri.host.isEmpty || uri.host.contains('%')) return null;
  final path = uri.path.replaceFirst(RegExp(r'(index|install)\.php$'), '');
  return (
    server: Uri(
      // Passwords must not travel in the open. A server on the local network,
      // to try the app with, has no certificate.
      scheme: _isLocal(uri.host) ? 'http' : 'https',
      host: uri.host,
      port: uri.hasPort ? uri.port : null,
      path: path.endsWith('/') ? path : '$path/',
    ),
    code: uri.queryParameters['code'],
  );
}

/// What a QR code has in it to join the team of [server].
Uri inviteLink(Uri server, String code) =>
    server.replace(queryParameters: {'code': code});

bool _isLocal(String host) =>
    host == 'localhost' ||
    RegExp(
      r'^(127|10|192\.168|172\.(1[6-9]|2\d|3[01]))(\.\d{1,3})+$',
    ).hasMatch(host);

/// Talks to the server of a team. See server/README.md for the requests.
class ServerClient {
  ServerClient(this.server, {required this._http, this.token});

  final Uri server;
  final http.Client _http;

  /// Null until the login.
  final String? token;

  /// The requests of the app this version knows.
  static const _api = 1;

  ServerClient withToken(String? token) =>
      ServerClient(server, http: _http, token: token);

  /// Throws unless there is a server the app can work with.
  Future<void> check() async {
    final info = await withToken('test').get('info');
    if (info['app'] != 'evostream' || info['installed'] != true) {
      throw const ServerException(ServerException.notAServer);
    }
    if (info['api'] != _api) {
      throw const ServerException(ServerException.appTooOld);
    }
    if (info['authorization'] != true) {
      throw const ServerException(ServerException.noAuthorization);
    }
  }

  Future<Map<String, dynamic>> get(
    String route, [
    Map<String, String> query = const {},
  ]) => _send('GET', route, query, null);

  Future<Map<String, dynamic>> post(
    String route, [
    Map<String, dynamic> body = const {},
  ]) => _send('POST', route, const {}, body);

  Future<Map<String, dynamic>> _send(
    String method,
    String route,
    Map<String, String> query,
    Map<String, dynamic>? body,
  ) async {
    final request =
        http.Request(
            method,
            server
                .resolve('index.php')
                .replace(queryParameters: {'r': route, ...query}),
          )
          // The token must not go anywhere else.
          ..followRedirects = false;
    if (token != null) request.headers['Authorization'] = 'Bearer $token';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json; charset=utf-8';
      request.body = jsonEncode(body);
    }

    final http.Response response;
    try {
      response = await _http
          .send(request)
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 30));
    } on Exception {
      throw const ServerException(ServerException.unreachable);
    }

    final Object? json;
    try {
      json = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw const ServerException(ServerException.notAServer);
    }
    if (json is! Map<String, dynamic>) {
      throw const ServerException(ServerException.notAServer);
    }
    if (response.statusCode != 200) {
      throw ServerException(json['error']?.toString() ?? 'server_error');
    }
    return json;
  }
}
