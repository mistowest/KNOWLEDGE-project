import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:knowledge/backend/api_server.dart';
import 'package:knowledge/backend/database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('KNOWLEDGE REST API', () {
    late KnowledgeDatabase database;
    late KnowledgeApiServer server;
    late http.Client client;

    setUp(() async {
      database = KnowledgeDatabase(':memory:');
      server = KnowledgeApiServer(database);
      await server.start();
      client = http.Client();
    });

    tearDown(() async {
      client.close();
      await server.stop();
      database.close();
    });

    test('supports create, read, update and delete across resources', () async {
      final base = server.baseUrl;

      final categoryResponse = await client.post(
        Uri.parse('$base/api/categories'),
        headers: {'content-type': 'application/json'},
        body: jsonEncode({'name': 'Dart', 'description': 'Linguagem'}),
      );
      expect(categoryResponse.statusCode, 201);
      final category = jsonDecode(categoryResponse.body) as Map<String, dynamic>;

      final articleResponse = await client.post(
        Uri.parse('$base/api/articles'),
        headers: {'content-type': 'application/json'},
        body: jsonEncode({
          'title': 'Introdução ao Dart',
          'content': '# Dart',
          'category_id': category['id'],
        }),
      );
      expect(articleResponse.statusCode, 201);
      final article = jsonDecode(articleResponse.body) as Map<String, dynamic>;

      final referenceResponse = await client.post(
        Uri.parse('$base/api/references'),
        headers: {'content-type': 'application/json'},
        body: jsonEncode({
          'title': 'Documentação',
          'url': 'https://dart.dev',
          'description': 'Site oficial',
          'article_id': article['id'],
        }),
      );
      expect(referenceResponse.statusCode, 201);

      final listResponse = await client.get(Uri.parse('$base/api/articles'));
      expect(listResponse.statusCode, 200);
      expect(jsonDecode(listResponse.body), hasLength(1));

      final updateResponse = await client.put(
        Uri.parse('$base/api/articles/${article['id']}'),
        headers: {'content-type': 'application/json'},
        body: jsonEncode({
          'title': 'Dart atualizado',
          'content': 'Conteúdo revisado',
          'category_id': category['id'],
        }),
      );
      expect(updateResponse.statusCode, 200);
      expect(jsonDecode(updateResponse.body)['title'], 'Dart atualizado');

      final deleteResponse = await client.delete(
        Uri.parse('$base/api/articles/${article['id']}'),
      );
      expect(deleteResponse.statusCode, 204);

      final referencesResponse = await client.get(Uri.parse('$base/api/references'));
      expect(jsonDecode(referencesResponse.body), isEmpty);

      final categoryDelete = await client.delete(
        Uri.parse('$base/api/categories/${category['id']}'),
      );
      expect(categoryDelete.statusCode, 204);
    });

    test('rejects invalid reference URLs', () async {
      final response = await client.post(
        Uri.parse('${server.baseUrl}/api/references'),
        headers: {'content-type': 'application/json'},
        body: jsonEncode({
          'title': 'Inválida',
          'url': 'not-a-url',
          'description': '',
          'article_id': null,
        }),
      );
      expect(response.statusCode, 400);
    });
  });
}
