import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:provider/provider.dart';

/// Sample project payload in the shape returned by the Django API.
const sampleProjectJson = <String, dynamic>{
  'id': 1,
  'title': 'MyPortfolio',
  'description': 'Personal portfolio built with Django.',
  'tech_stack': 'Django, Tailwind',
  'project_url': 'https://github.com/example/myportfolio',
  'project_image_url': '',
};

/// Sample education payload in the shape returned by the Django API.
const sampleEducationJson = <String, dynamic>{
  'id': 1,
  'institution': 'Universitas Indonesia',
  'degree': 'Bachelor of Computer Science',
  'period': '2025 - Now',
  'courses': ['PBP', 'SDA'],
  'thumbnail': '',
  'order': 0,
};

/// Builds an [ApiClient] backed by an in-memory fake of the Django backend.
///
/// Every request is appended to [requests] so tests can inspect it. The
/// education list is stateful: POST adds to it and DELETE removes from it,
/// so a refresh after a write shows the change. Only `Token test-token` is
/// accepted for writes. [failEducationGet] makes the first N education list
/// requests fail with a 500 to exercise the error and Retry states.
ApiClient fakeApiClient({
  List<Map<String, dynamic>> projects = const [sampleProjectJson],
  List<Map<String, dynamic>> education = const [sampleEducationJson],
  String validPassword = 'secret',
  List<http.Request>? requests,
  int failEducationGet = 0,
}) {
  final educationRows = [...education];
  var nextId = 100;
  var educationGetFailures = failEducationGet;

  bool authorized(http.Request request) =>
      request.headers['Authorization'] == 'Token test-token';
  http.Response unauthorized() =>
      http.Response('{"detail":"Invalid token."}', 401);

  final client = MockClient((request) async {
    requests?.add(request);
    final path = request.url.path;

    if (path == '/api/v1/projects/' && request.method == 'GET') {
      return http.Response(jsonEncode(projects), 200);
    }
    if (path == '/api/v1/projects/' && request.method == 'POST') {
      if (!authorized(request)) return unauthorized();
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      return http.Response(jsonEncode({...body, 'id': 99}), 201);
    }
    if (path == '/api/v1/education/' && request.method == 'GET') {
      if (educationGetFailures > 0) {
        educationGetFailures--;
        return http.Response('Server error', 500);
      }
      return http.Response(jsonEncode(educationRows), 200);
    }
    if (path == '/api/v1/education/' && request.method == 'POST') {
      if (!authorized(request)) return unauthorized();
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      final created = {...body, 'id': nextId++};
      educationRows.add(created);
      return http.Response(jsonEncode(created), 201);
    }
    final detail = RegExp(r'^/api/v1/education/(\d+)/$').firstMatch(path);
    if (detail != null && request.method == 'DELETE') {
      if (!authorized(request)) return unauthorized();
      final id = int.parse(detail.group(1)!);
      educationRows.removeWhere((row) => row['id'] == id);
      return http.Response('', 204);
    }
    if (path == '/api/v1/auth/token/') {
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      if (body['password'] == validPassword) {
        return http.Response('{"token":"test-token"}', 200);
      }
      return http.Response('{"non_field_errors":["Bad credentials"]}', 400);
    }
    if (path == '/api/v1/auth/logout/') {
      return http.Response('', 204);
    }
    return http.Response('Not found', 404);
  });
  return ApiClient(client: client, baseUrl: 'http://test');
}

/// Wraps [home] with the same providers as `MyApp`, optionally starting
/// with an already stored [token] (e.g. a revoked one).
Widget providedApp(ApiClient api, Widget home, {String? token}) {
  return MultiProvider(
    providers: [
      Provider.value(value: api),
      ChangeNotifierProvider(
        create: (_) => AuthState(api, initialToken: token),
      ),
    ],
    child: MaterialApp(home: home),
  );
}

/// Fills the login screen with valid credentials and submits it.
Future<void> logIn(WidgetTester tester, {String password = 'secret'}) async {
  await tester.enterText(find.widgetWithText(TextFormField, 'Username'), 'me');
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Password'),
    password,
  );
  await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
  await tester.pumpAndSettle();
}
