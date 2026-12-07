// ignore_for_file: deprecated_member_use

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

import 'backend/api_server.dart';
import 'backend/database.dart';
import 'screens/knowledge_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final supportDirectory = await getApplicationSupportDirectory();
  await Directory(supportDirectory.path).create(recursive: true);
  final databasePath = p.join(supportDirectory.path, 'knowledge.sqlite3');
  final database = KnowledgeDatabase(databasePath);
  final api = KnowledgeApiServer(database);

  await api.start();

  runApp(KnowledgeApp(
    apiBaseUrl: api.baseUrl,
    onDispose: () async {
      await api.stop();
      database.close();
    },
  ));
}
