import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:myportofolio_mobile/main.dart';
import 'package:myportofolio_mobile/screens/education_list_screen.dart';
import 'package:myportofolio_mobile/widgets/date_field.dart';

import 'helpers/fake_api.dart';

void useTallSurface(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

int educationGets(List<http.Request> requests) => requests
    .where((r) => r.method == 'GET' && r.url.path == '/api/v1/education/')
    .length;

void main() {
  testWidgets('logged-out users can browse the list and open the detail', (
    tester,
  ) async {
    useTallSurface(tester);
    final requests = <http.Request>[];
    await tester.pumpWidget(
      MyApp(apiClient: fakeApiClient(requests: requests)),
    );

    await tester.tap(find.text('View Education'));
    await tester.pumpAndSettle();

    expect(find.text('Universitas Indonesia'), findsOneWidget);
    expect(
      find.text('Bachelor of Computer Science\n2025 - Now'),
      findsOneWidget,
    );
    expect(requests.single.headers.containsKey('Authorization'), isFalse);

    await tester.tap(find.text('Universitas Indonesia'));
    await tester.pumpAndSettle();

    expect(find.text('Degree'), findsOneWidget);
    expect(find.text('Bachelor of Computer Science'), findsOneWidget);
    expect(find.text('2025 - Now'), findsOneWidget);
    expect(find.widgetWithText(Chip, 'PBP'), findsOneWidget);
    expect(find.widgetWithText(Chip, 'SDA'), findsOneWidget);
    expect(find.text('Display Order'), findsOneWidget);
    // Deleting is only offered to logged-in users.
    expect(find.byTooltip('Delete'), findsNothing);
  });

  testWidgets('a spinner is shown while the list is loading', (tester) async {
    await tester.pumpWidget(
      providedApp(fakeApiClient(), const EducationListScreen()),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('a failed request shows the error with a working Retry', (
    tester,
  ) async {
    final requests = <http.Request>[];
    final api = fakeApiClient(requests: requests, failEducationGet: 1);
    await tester.pumpWidget(providedApp(api, const EducationListScreen()));
    await tester.pumpAndSettle();

    expect(
      find.text('Failed to load education. Server error (500).'),
      findsOneWidget,
    );

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Universitas Indonesia'), findsOneWidget);
    expect(educationGets(requests), 2);
  });

  testWidgets('an empty list shows a message and supports pull-to-refresh', (
    tester,
  ) async {
    final requests = <http.Request>[];
    final api = fakeApiClient(requests: requests, education: []);
    await tester.pumpWidget(providedApp(api, const EducationListScreen()));
    await tester.pumpAndSettle();

    expect(find.textContaining('No education entries yet.'), findsOneWidget);

    await tester.fling(
      find.textContaining('No education entries yet.'),
      const Offset(0, 400),
      1000,
    );
    await tester.pumpAndSettle();
    expect(educationGets(requests), 2);
  });

  testWidgets('rebuilding the list does not refetch the data', (tester) async {
    final requests = <http.Request>[];
    final api = fakeApiClient(requests: requests);
    await tester.pumpWidget(providedApp(api, const EducationListScreen()));
    await tester.pumpAndSettle();

    // Opening the drawer rebuilds the Scaffold but must reuse the Future.
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    expect(educationGets(requests), 1);
  });

  testWidgets('adding from the list logs in, POSTs and refreshes the list', (
    tester,
  ) async {
    useTallSurface(tester);
    final requests = <http.Request>[];
    final api = fakeApiClient(requests: requests);
    await tester.pumpWidget(providedApp(api, const EducationListScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add Education'));
    await tester.pumpAndSettle();
    await logIn(tester);
    expect(find.text('Add Education Form'), findsOneWidget);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Institution'),
      'SMA Negeri 8 Jakarta',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Degree'),
      'Science Program',
    );
    await tester.tap(find.widgetWithText(DateField, 'Start Date'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pump();

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('View List'));
    await tester.pumpAndSettle();

    expect(find.text('Education'), findsOneWidget);
    expect(find.text('SMA Negeri 8 Jakarta'), findsOneWidget);
    expect(educationGets(requests), 2);
  });

  testWidgets('the owner can delete an entry from the detail screen', (
    tester,
  ) async {
    final requests = <http.Request>[];
    final api = fakeApiClient(requests: requests);
    await tester.pumpWidget(
      providedApp(api, const EducationListScreen(), token: 'test-token'),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Universitas Indonesia'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete education?'), findsOneWidget);
    await tester.tap(find.widgetWithText(TextButton, 'Delete'));
    await tester.pumpAndSettle();

    final delete = requests.singleWhere((r) => r.method == 'DELETE');
    expect(delete.url.path, '/api/v1/education/1/');
    expect(delete.headers['Authorization'], 'Token test-token');
    expect(find.text('Education deleted.'), findsOneWidget);
    expect(find.textContaining('No education entries yet.'), findsOneWidget);
  });
}
