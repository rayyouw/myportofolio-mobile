import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:myportofolio_mobile/models/education.dart';
import 'package:myportofolio_mobile/models/project.dart';
import 'package:myportofolio_mobile/services/api_client.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';

import 'helpers/fake_api.dart';

void main() {
  group('Project', () {
    test('fromJson maps snake_case keys and defaults missing image URL', () {
      final project = Project.fromJson({
        'id': 7,
        'title': 'App',
        'description': 'Desc',
        'tech_stack': 'Flutter',
        'project_url': 'https://example.com',
        'project_image_url': null,
      });

      expect(project.id, 7);
      expect(project.techStack, 'Flutter');
      expect(project.projectUrl, 'https://example.com');
      expect(project.projectImageUrl, '');
    });

    test('toJson omits the server-assigned id', () {
      const project = Project(
        id: 3,
        title: 'App',
        description: 'Desc',
        techStack: 'Flutter',
        projectUrl: 'https://example.com',
      );

      final json = project.toJson();
      expect(json.containsKey('id'), isFalse);
      expect(json['tech_stack'], 'Flutter');
      expect(json['project_image_url'], '');
    });
  });

  group('Education', () {
    test('fromJson maps the DRF payload and defaults optional fields', () {
      final education = Education.fromJson({
        'id': 4,
        'institution': 'UI',
        'degree': 'Computer Science',
        'period': '2025 - Now',
        'courses': null,
        'thumbnail': null,
      });

      expect(education.id, 4);
      expect(education.courses, isEmpty);
      expect(education.thumbnail, '');
      expect(education.order, 0);
    });

    test('toJson omits the server-assigned id', () {
      const education = Education(
        id: 4,
        institution: 'UI',
        degree: 'Computer Science',
        period: '2025 - Now',
        courses: ['PBP'],
      );

      expect(education.toJson(), {
        'institution': 'UI',
        'degree': 'Computer Science',
        'period': '2025 - Now',
        'courses': ['PBP'],
        'thumbnail': '',
        'order': 0,
      });
    });
  });

  group('ApiClient', () {
    test('getProjects decodes the project list', () async {
      final projects = await fakeApiClient().getProjects();
      expect(projects, hasLength(1));
      expect(projects.first.title, 'MyPortfolio');
    });

    test('createProject sends the token header and JSON body', () async {
      final requests = <http.Request>[];
      final api = fakeApiClient(requests: requests);

      final created = await api.createProject(
        const Project(
          title: 'New',
          description: 'Desc',
          techStack: 'Dart',
          projectUrl: 'https://example.com',
        ),
        token: 'test-token',
      );

      expect(created.id, 99);
      final request = requests.single;
      expect(request.headers['Authorization'], 'Token test-token');
      expect(jsonDecode(request.body)['title'], 'New');
    });

    test('getEducation is a public GET without a token', () async {
      final requests = <http.Request>[];
      final items = await fakeApiClient(requests: requests).getEducation();

      expect(items.single.institution, 'Universitas Indonesia');
      expect(items.single.courses, ['PBP', 'SDA']);
      expect(requests.single.headers.containsKey('Authorization'), isFalse);
    });

    test('getEducation decodes UTF-8 text', () async {
      final api = ApiClient(
        client: MockClient(
          (_) async => http.Response.bytes(
            utf8.encode(
              '[{"id":1,"institution":"Université","degree":"S1",'
              '"period":"2025 - Now","courses":[],"thumbnail":"","order":0}]',
            ),
            200,
          ),
        ),
        baseUrl: 'http://test',
      );

      expect((await api.getEducation()).single.institution, 'Université');
    });

    test(
      'createEducation sends the token and returns the saved entry',
      () async {
        final requests = <http.Request>[];
        final created = await fakeApiClient(requests: requests).createEducation(
          const Education(
            institution: 'UI',
            degree: 'CS',
            period: '2025 - Now',
          ),
          token: 'test-token',
        );

        expect(created.id, isNotNull);
        final request = requests.single;
        expect(request.headers['Authorization'], 'Token test-token');
        expect(request.headers['Content-Type'], contains('application/json'));
        expect(jsonDecode(request.body)['period'], '2025 - Now');
      },
    );

    test('deleteEducation calls the detail URL with the token', () async {
      final requests = <http.Request>[];
      await fakeApiClient(requests: requests)
          .deleteEducation(1, token: 'test-token');

      expect(requests.single.method, 'DELETE');
      expect(requests.single.url.path, '/api/v1/education/1/');
    });

    test('education writes with a bad token throw a 401 ApiException', () {
      expect(
        () => fakeApiClient().deleteEducation(1, token: 'revoked'),
        throwsA(
          isA<ApiException>().having((e) => e.statusCode, 'statusCode', 401),
        ),
      );
    });

    test('a 500 on the list throws instead of returning null', () {
      expect(
        () => fakeApiClient(failEducationGet: 1).getEducation(),
        throwsA(
          isA<ApiException>().having((e) => e.statusCode, 'statusCode', 500),
        ),
      );
    });

    test('non-2xx responses throw ApiException', () async {
      final api = fakeApiClient();
      expect(
        () => api.createProject(
          const Project(
            title: 'New',
            description: 'Desc',
            techStack: 'Dart',
            projectUrl: 'https://example.com',
          ),
          token: 'bad',
        ),
        throwsA(
          isA<ApiException>().having((e) => e.statusCode, 'statusCode', 401),
        ),
      );
    });
  });

  group('AuthState', () {
    test('login stores the token and logout clears it', () async {
      final auth = AuthState(fakeApiClient());
      expect(auth.isLoggedIn, isFalse);

      await auth.login('me', 'secret');
      expect(auth.token, 'test-token');

      await auth.logout();
      expect(auth.isLoggedIn, isFalse);
    });

    test('logout clears the token even when the server fails', () async {
      final api = ApiClient(
        client: MockClient((_) async => http.Response('', 401)),
        baseUrl: 'http://test',
      );
      final auth = AuthState(api, initialToken: 'expired');

      await auth.logout();
      expect(auth.isLoggedIn, isFalse);
    });
  });
}
