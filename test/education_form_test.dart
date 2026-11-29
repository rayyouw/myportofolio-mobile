import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/main.dart';
import 'package:myportofolio_mobile/screens/education_form.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/widgets/date_field.dart';

import 'helpers/fake_api.dart';

void useTallSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

/// Pumps the form on a tall surface so every field is on screen.
Future<void> pumpForm(
  WidgetTester tester, {
  ApiClient? api,
  String? token = 'test-token',
}) async {
  useTallSurface(tester);
  await tester.pumpWidget(
    providedApp(
      api ?? fakeApiClient(),
      const EducationFormPage(),
      token: token,
    ),
  );
}

Future<void> pickDate(WidgetTester tester, String label) async {
  await tester.tap(find.widgetWithText(DateField, label));
  await tester.pumpAndSettle();
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();
}

Future<void> fillValidForm(WidgetTester tester) async {
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Institution'),
    'Universitas Indonesia',
  );
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Degree'),
    'Bachelor of Computer Science',
  );
  await tester.enterText(
    find.widgetWithText(TextFormField, 'Courses'),
    'PBP, , SDA ',
  );
  await pickDate(tester, 'Start Date');
  await pickDate(tester, 'End Date');
}

void main() {
  final year = DateTime.now().year;

  testWidgets('Save with empty input shows an error next to each field', (
    tester,
  ) async {
    final requests = <http.Request>[];
    await pumpForm(tester, api: fakeApiClient(requests: requests));

    await tester.tap(find.text('Save'));
    await tester.pump();

    expect(find.text('Institution is required.'), findsOneWidget);
    expect(find.text('Degree is required.'), findsOneWidget);
    expect(find.text('Pick the start date.'), findsOneWidget);
    expect(find.text('Pick the end date.'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
    expect(requests, isEmpty);
  });

  testWidgets('whitespace-only input and invalid URLs are rejected', (
    tester,
  ) async {
    await pumpForm(tester);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Institution'),
      '   ',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Thumbnail URL (Optional)'),
      'not a url',
    );
    await tester.tap(find.text('Save'));
    await tester.pump();

    expect(find.text('Institution is required.'), findsOneWidget);
    expect(
      find.text('Enter a valid URL starting with http:// or https://'),
      findsOneWidget,
    );
  });

  testWidgets('valid input is POSTed with the token as snake_case JSON', (
    tester,
  ) async {
    final requests = <http.Request>[];
    await pumpForm(tester, api: fakeApiClient(requests: requests));

    await fillValidForm(tester);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Education added successfully!'), findsOneWidget);
    expect(find.text('Period: $year - $year'), findsOneWidget);
    expect(find.text('Courses: PBP, SDA'), findsOneWidget);

    final post = requests.single;
    expect(post.method, 'POST');
    expect(post.url.path, '/api/v1/education/');
    expect(post.headers['Authorization'], 'Token test-token');
    final body = jsonDecode(post.body) as Map<String, dynamic>;
    expect(body.containsKey('id'), isFalse);
    expect(body['institution'], 'Universitas Indonesia');
    expect(body['degree'], 'Bachelor of Computer Science');
    expect(body['courses'], ['PBP', 'SDA']);
    expect(body['thumbnail'], '');

    // "Add Another" closes the dialog and clears the form.
    await tester.tap(find.text('Add Another'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(
      tester
          .widget<TextFormField>(
            find.widgetWithText(TextFormField, 'Institution'),
          )
          .controller!
          .text,
      isEmpty,
    );
  });

  testWidgets('"Still studying here" sends an ongoing "Now" period', (
    tester,
  ) async {
    final requests = <http.Request>[];
    await pumpForm(tester, api: fakeApiClient(requests: requests));

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Institution'),
      'Universitas Indonesia',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Degree'),
      'Computer Science',
    );
    await pickDate(tester, 'Start Date');
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pump();

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(find.text('Period: $year - Now'), findsOneWidget);
    expect(jsonDecode(requests.single.body)['period'], '$year - Now');
  });

  testWidgets('a revoked token clears the session and asks to log in again', (
    tester,
  ) async {
    final requests = <http.Request>[];
    await pumpForm(
      tester,
      api: fakeApiClient(requests: requests),
      token: 'revoked-token',
    );

    await fillValidForm(tester);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    // 401 -> session cleared (logout called) -> login screen pushed.
    expect(
      find.text('Your session has expired. Please log in again.'),
      findsOneWidget,
    );
    expect(find.widgetWithText(ElevatedButton, 'Login'), findsOneWidget);
    expect(requests.map((r) => r.url.path), contains('/api/v1/auth/logout/'));

    await logIn(tester);

    // After a fresh login the POST is retried with the new token.
    expect(find.text('Education added successfully!'), findsOneWidget);
    final posts = requests.where(
      (r) => r.method == 'POST' && r.url.path == '/api/v1/education/',
    );
    expect(posts.map((r) => r.headers['Authorization']), [
      'Token revoked-token',
      'Token test-token',
    ]);
  });

  testWidgets('cancelling the re-login keeps the form and its input', (
    tester,
  ) async {
    await pumpForm(tester, token: 'revoked-token');

    await fillValidForm(tester);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.byType(EducationFormPage), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('Universitas Indonesia'), findsOneWidget);
  });

  testWidgets('a 403 from the server is shown in an error SnackBar', (
    tester,
  ) async {
    final api = ApiClient(
      client: MockClient(
        (_) async => http.Response('{"detail":"Forbidden"}', 403),
      ),
      baseUrl: 'http://test',
    );
    await pumpForm(tester, api: api);

    await fillValidForm(tester);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(
      find.text('Only the portfolio owner can add education (403).'),
      findsOneWidget,
    );
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('leaving with unsaved input asks for confirmation', (
    tester,
  ) async {
    await pumpForm(tester);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Institution'),
      'UI',
    );
    await tester.pump();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    expect(find.text('Discard changes?'), findsOneWidget);

    await tester.tap(find.text('Keep Editing'));
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsNothing);
    expect(find.byType(EducationFormPage), findsOneWidget);
  });

  testWidgets('home card and drawer require a login for Add Education', (
    tester,
  ) async {
    useTallSurface(tester);
    await tester.pumpWidget(MyApp(apiClient: fakeApiClient()));

    // Action card -> login screen first, then the form.
    await tester.tap(find.text('Add Education'));
    await tester.pumpAndSettle();
    expect(find.text('Add Education Form'), findsNothing);
    await logIn(tester);
    expect(find.text('Add Education Form'), findsOneWidget);

    // System back -> home.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Welcome to MyPortfolio Mobile!'), findsOneWidget);

    // Already logged in: the drawer opens the form directly.
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Add Education'));
    await tester.pumpAndSettle();
    expect(find.text('Add Education Form'), findsOneWidget);

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Home'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome to MyPortfolio Mobile!'), findsOneWidget);
  });

  testWidgets(
    'on a phone-sized screen with the keyboard open, Save is reachable',
    (tester) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      // Simulates the on-screen keyboard covering the bottom of the screen.
      tester.view.viewInsets = const FakeViewPadding(bottom: 280);
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetViewInsets);
      await tester.pumpWidget(
        providedApp(fakeApiClient(), const EducationFormPage()),
      );

      await tester.scrollUntilVisible(
        find.text('Save'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Save'));
      await tester.pump();

      expect(find.text('Institution is required.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );
}
