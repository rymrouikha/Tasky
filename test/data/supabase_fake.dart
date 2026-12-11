import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// A tiny in-process Supabase for repository tests: a real [SupabaseClient]
/// whose HTTP calls are answered here, so the repositories run their real
/// queries without a network or a mocking package.
///
/// Supports what the auth / users repositories use: phone OTP, sign-out,
/// table reads with `eq`, `neq`, `in` and jsonb `cs` filters, inserts,
/// updates and RPCs. Every request is kept in [requests].
class FakeSupabase {
  FakeSupabase() {
    client = SupabaseClient(
      'https://fake.supabase.co',
      'sb_publishable_test',
      httpClient: MockClient(_handle),
      authOptions: const AuthClientOptions(
        autoRefreshToken: false,
        authFlowType: AuthFlowType.implicit,
      ),
    );
  }

  late final SupabaseClient client;

  /// Rows of each table or view, by name.
  final Map<String, List<Map<String, dynamic>>> tables = {};

  /// Answers of each SQL function, from the JSON body of the call.
  final Map<String, Object? Function(Map<String, dynamic> params)> rpcs = {};

  /// Postgres errors to return instead, keyed "METHOD name" such as
  /// "PATCH users" or "POST rpc/submit_verification".
  final Map<String, String> errors = {};

  /// The Supabase Auth user that a correct code signs in.
  ({String id, String phone})? authUser;

  /// When set, /verify fails with this Supabase Auth error code.
  String? verifyErrorCode;

  final List<http.Request> requests = [];

  /// Ids for inserts that let the database generate them (our repositories
  /// remove `id` from the row, like a real `default gen_random_uuid()`).
  int _nextId = 0;

  /// Requests to one table or function, e.g. `to('users')`.
  List<http.Request> to(String name) => [
    for (final r in requests)
      if (r.url.path.endsWith('/$name')) r,
  ];

  /// Signs [client] in as [id] through the phone-code flow.
  Future<void> signIn(String id, {String phone = '213555000111'}) async {
    authUser = (id: id, phone: phone);
    await client.auth.verifyOTP(
      type: OtpType.sms,
      phone: '+$phone',
      token: '123456',
    );
  }

  Future<http.Response> _handle(http.Request request) async {
    requests.add(request);
    final response = _respond(request);
    return http.Response.bytes(
      response.bodyBytes,
      response.statusCode,
      headers: response.headers,
      request: request,
    );
  }

  http.Response _respond(http.Request request) {
    final path = request.url.path;
    if (path.startsWith('/auth/v1/')) return _auth(request);

    final name = path.substring('/rest/v1/'.length);
    final error = errors['${request.method} $name'];
    if (error != null) {
      return _json({
        'code': error,
        'message': 'fake $error',
        'details': null,
        'hint': null,
      }, status: 400);
    }
    if (name.startsWith('rpc/')) {
      final answer = rpcs[name.substring(4)];
      if (answer == null) {
        return _json({'message': 'no rpc $name'}, status: 404);
      }
      final decoded = request.body.isEmpty ? null : jsonDecode(request.body);
      final params = decoded is Map<String, dynamic>
          ? decoded
          : <String, dynamic>{};
      return _json(answer(params));
    }

    final rows = tables.putIfAbsent(name, () => []);
    final single =
        request.headers['Accept']?.contains('vnd.pgrst.object') ?? false;
    if (request.method == 'HEAD') {
      final count = rows.where((r) => _matches(r, request.url)).length;
      return http.Response('', 200, headers: {'content-range': '0-0/$count'});
    }
    List<Map<String, dynamic>> result;
    switch (request.method) {
      case 'GET':
        result = rows.where((r) => _matches(r, request.url)).toList();
      case 'POST':
        final body = jsonDecode(request.body);
        final incoming = [
          for (final row in body is List ? body : [body])
            Map<String, dynamic>.from(row as Map),
        ];
        final ignoreDuplicates =
            request.headers['Prefer']?.contains(
              'resolution=ignore-duplicates',
            ) ??
            false;
        result = [];
        for (final row in incoming) {
          final duplicate =
              ignoreDuplicates &&
              rows.any(
                (existing) =>
                    row.entries.every((e) => existing[e.key] == e.value),
              );
          if (duplicate) continue;
          row['id'] ??= 'fake_${++_nextId}';
          rows.add(row);
          result.add(row);
        }
      case 'PATCH':
        final changes = jsonDecode(request.body) as Map<String, dynamic>;
        result = [
          for (final row in rows)
            if (_matches(row, request.url)) row..addAll(changes),
        ];
      case 'DELETE':
        result = [
          for (final row in rows)
            if (_matches(row, request.url)) row,
        ];
        rows.removeWhere((row) => _matches(row, request.url));
      default:
        return _json({'message': 'unsupported'}, status: 405);
    }
    result = [for (final row in result) _select(row, request.url)];
    if (!single) return _json(result);
    if (result.length != 1) {
      return _json({
        'code': 'PGRST116',
        'message': 'JSON object requested, multiple (or no) rows returned',
        'details': 'Results contain ${result.length} rows',
        'hint': null,
      }, status: 406);
    }
    return _json(result.single);
  }

  http.Response _auth(http.Request request) {
    final path = request.url.path;
    if (path.endsWith('/otp')) return _json(<String, dynamic>{});
    if (path.endsWith('/logout')) return http.Response('', 204);
    if (path.endsWith('/verify')) {
      final code = verifyErrorCode;
      final user = authUser;
      if (code != null || user == null) {
        return _json({
          'code': 403,
          'error_code': code ?? 'otp_expired',
          'msg': 'Token has expired or is invalid',
        }, status: 403);
      }
      final userJson = {
        'id': user.id,
        'aud': 'authenticated',
        'role': 'authenticated',
        'phone': user.phone,
        'app_metadata': <String, dynamic>{},
        'user_metadata': <String, dynamic>{},
        'created_at': '2026-12-01T00:00:00Z',
      };
      return _json({
        'access_token': _jwt(user.id, user.phone),
        'token_type': 'bearer',
        'expires_in': 3600,
        'refresh_token': 'refresh',
        'user': userJson,
      });
    }
    return _json({'message': 'unsupported'}, status: 404);
  }

  /// PostgREST filters used by the repositories (others are ignored).
  bool _matches(Map<String, dynamic> row, Uri url) {
    for (final entry in url.queryParameters.entries) {
      final key = entry.key;
      if (key == 'select' || key == 'limit' || key == 'order') continue;
      if (key == 'or') {
        // PostgREST `or=(a.eq."x",b.eq."y")`: at least one condition holds.
        final body = entry.value
            .replaceFirst('(', '')
            .replaceFirst(RegExp(r'\)$'), '');
        final ok = body.split(',').any((part) {
          final first = part.indexOf('.');
          if (first < 0) return false;
          final column = part.substring(0, first);
          final rest = part.substring(first + 1);
          final second = rest.indexOf('.');
          if (second < 0) return false;
          final op = rest.substring(0, second);
          final value = rest.substring(second + 1).replaceAll('"', '');
          final cell = row[column];
          return switch (op) {
            'eq' => '$cell' == value,
            'neq' => '$cell' != value,
            _ => false,
          };
        });
        if (!ok) return false;
        continue;
      }
      final dot = entry.value.indexOf('.');
      final op = entry.value.substring(0, dot);
      final value = entry.value.substring(dot + 1);
      final cell = row[key];
      final ok = switch (op) {
        'eq' => '$cell' == value,
        'neq' => '$cell' != value,
        'in' =>
          value
              .substring(1, value.length - 1)
              .split(',')
              .map((v) => v.replaceAll('"', ''))
              .contains('$cell'),
        'cs' => _jsonContains(cell, jsonDecode(value)),
        _ => throw UnsupportedError('filter $op'),
      };
      if (!ok) return false;
    }
    return true;
  }

  static bool _jsonContains(Object? cell, Object? wanted) => switch (wanted) {
    final List<dynamic> list => cell is List && list.every(cell.contains),
    final Map<String, dynamic> map =>
      cell is Map && map.entries.every((e) => cell[e.key] == e.value),
    _ => cell == wanted,
  };

  static Map<String, dynamic> _select(Map<String, dynamic> row, Uri url) {
    final columns = url.queryParameters['select'];
    if (columns == null || columns == '*') return Map.of(row);
    return {for (final c in columns.split(',')) c.trim(): row[c.trim()]};
  }

  static http.Response _json(Object? body, {int status = 200}) =>
      http.Response.bytes(
        utf8.encode(jsonEncode(body)),
        status,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );

  /// An unsigned JWT: Supabase only decodes it for the expiry and claims.
  static String _jwt(String sub, String phone) {
    String part(Map<String, Object> json) =>
        base64Url.encode(utf8.encode(jsonEncode(json))).replaceAll('=', '');
    final exp = DateTime.now().add(const Duration(hours: 1));
    return '${part({'alg': 'HS256', 'typ': 'JWT'})}.'
        '${part({'sub': sub, 'phone': phone, 'role': 'authenticated', 'exp': exp.millisecondsSinceEpoch ~/ 1000})}.'
        'signature';
  }
}
