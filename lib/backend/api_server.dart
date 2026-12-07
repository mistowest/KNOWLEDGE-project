import 'dart:convert';
import 'dart:io';

import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_router/shelf_router.dart';

import 'database.dart';

class KnowledgeApiServer {
  KnowledgeApiServer(this.database);

  final KnowledgeDatabase database;
  HttpServer? _server;

  String get baseUrl {
    final server = _server;
    if (server == null) throw StateError('API server is not running');
    return 'http://127.0.0.1:${server.port}';
  }

  Future<void> start() async {
    if (_server != null) return;
    final router = Router();

    _registerResource(router, 'articles', const [
      'title', 'content', 'category_id'
    ], '''
      SELECT a.*, c.name AS category_name
      FROM articles a LEFT JOIN categories c ON c.id = a.category_id
      ORDER BY a.updated_at DESC
    ''', 'articles');
    _registerResource(router, 'categories', const [
      'name', 'description'
    ], 'SELECT * FROM categories ORDER BY name COLLATE NOCASE', 'categories');
    _registerResource(router, 'references', const [
      'title', 'url', 'description', 'article_id'
    ], '''
      SELECT r.*, a.title AS article_title
      FROM knowledge_references r LEFT JOIN articles a ON a.id = r.article_id
      ORDER BY r.created_at DESC
    ''', 'knowledge_references');

    router.get('/api/health', (Request request) =>
        _json({'status': 'ok', 'service': 'KNOWLEDGE API'}));

    final handler = Pipeline()
        .addMiddleware(logRequests())
        .addMiddleware(_cors())
        .addHandler(router.call);

    _server = await shelf_io.serve(
      handler,
      InternetAddress.loopbackIPv4,
      0,
      shared: true,
    );
  }

  Middleware _cors() => (Handler inner) {
    return (Request request) async {
      if (request.method == 'OPTIONS') {
        return Response.ok('', headers: _corsHeaders);
      }
      final response = await inner(request);
      return response.change(headers: _corsHeaders);
    };
  };

  static const _corsHeaders = {
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
    'Access-Control-Allow-Headers': 'Origin, Content-Type, Accept',
  };

  void _registerResource(
    Router router,
    String resource,
    List<String> fields,
    String listSql,
    String table,
  ) {
    router.get('/api/$resource', (Request request) {
      return _json(database.query(listSql));
    });

    router.get('/api/$resource/<id|[0-9]+>', (Request request, String id) {
      final rows = database.query(
        'SELECT * FROM $table WHERE id = ?',
        [int.parse(id)],
      );
      if (rows.isEmpty) return _error('Registro não encontrado', 404);
      return _json(rows.first);
    });

    router.post('/api/$resource', (Request request) async {
      final body = await _readBody(request);
      if (body is Response) return body;
      final validation = _validate(body as Map<String, dynamic>, fields);
      if (validation != null) return _error(validation, 400);

      final values = fields.map((field) => body[field]).toList();
      final insertFields = [...fields, 'created_at'];
      final insertValues = [...values, DateTime.now().toUtc().toIso8601String()];
      if (resource == 'articles') {
        insertFields.add('updated_at');
        insertValues.add(insertValues.last);
      }
      final placeholders = List.filled(insertFields.length, '?').join(', ');
      final id = database.insert(
        'INSERT INTO $table (${insertFields.join(', ')}) VALUES ($placeholders)',
        insertValues,
      );
      final created = database.query('SELECT * FROM $table WHERE id = ?', [id]).first;
      return _json(created, 201);
    });

    router.put('/api/$resource/<id|[0-9]+>', (Request request, String id) async {
      final body = await _readBody(request);
      if (body is Response) return body;
      final values = body as Map<String, dynamic>;
      final validation = _validate(values, fields);
      if (validation != null) return _error(validation, 400);
      final exists = database.query('SELECT id FROM $table WHERE id = ?', [int.parse(id)]);
      if (exists.isEmpty) return _error('Registro não encontrado', 404);

      final assignments = fields.map((field) => '$field = ?').toList();
      final parameters = fields.map((field) => values[field]).toList();
      if (resource == 'articles') {
        assignments.add('updated_at = ?');
        parameters.add(DateTime.now().toUtc().toIso8601String());
      }
      parameters.add(int.parse(id));
      database.execute(
        'UPDATE $table SET ${assignments.join(', ')} WHERE id = ?',
        parameters,
      );
      return _json(database.query('SELECT * FROM $table WHERE id = ?', [int.parse(id)]).first);
    });

    router.delete('/api/$resource/<id|[0-9]+>', (Request request, String id) {
      final existing = database.query('SELECT id FROM $table WHERE id = ?', [int.parse(id)]);
      if (existing.isEmpty) return _error('Registro não encontrado', 404);
      database.execute('DELETE FROM $table WHERE id = ?', [int.parse(id)]);
      return Response(204);
    });
  }

  String? _validate(Map<String, dynamic> body, List<String> fields) {
    for (final field in fields) {
      if (!body.containsKey(field)) return 'Campo obrigatório ausente: $field';
    }
    for (final field in ['title', 'name', 'url']) {
      if (body.containsKey(field) && (body[field] == null || body[field].toString().trim().isEmpty)) {
        return 'O campo $field não pode ficar vazio';
      }
    }
    if (body.containsKey('url')) {
      final uri = Uri.tryParse(body['url'].toString());
      if (uri == null || !['http', 'https'].contains(uri.scheme) || uri.host.isEmpty) {
        return 'Informe uma URL válida começando com http:// ou https://';
      }
    }
    for (final field in ['category_id', 'article_id']) {
      if (body.containsKey(field) && body[field] != null && int.tryParse(body[field].toString()) == null) {
        return 'O campo $field deve ser um número ou nulo';
      }
    }
    return null;
  }

  Future<Object> _readBody(Request request) async {
    try {
      final decoded = jsonDecode(await request.readAsString());
      if (decoded is! Map<String, dynamic>) return _error('O corpo deve ser um objeto JSON', 400);
      return decoded;
    } on FormatException {
      return _error('JSON inválido', 400);
    }
  }

  Response _json(Object? value, [int status = 200]) => Response(
    status,
    body: jsonEncode(value),
    headers: {'content-type': 'application/json; charset=utf-8'},
  );

  Response _error(String message, [int status = 400]) =>
      _json({'error': message}, status);

  Future<void> stop() async {
    await _server?.close(force: true);
    _server = null;
  }
}
