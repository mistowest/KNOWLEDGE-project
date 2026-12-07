import 'package:sqlite3/sqlite3.dart';

class KnowledgeDatabase {
  KnowledgeDatabase(String databasePath) : _db = sqlite3.open(databasePath) {
    _db.execute('PRAGMA foreign_keys = ON');
    _db.execute('''
      CREATE TABLE IF NOT EXISTS categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        description TEXT NOT NULL DEFAULT '',
        created_at TEXT NOT NULL
      )
    ''');
    _db.execute('''
      CREATE TABLE IF NOT EXISTS articles (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        content TEXT NOT NULL DEFAULT '',
        category_id INTEGER,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE SET NULL
      )
    ''');
    _db.execute('''
      CREATE TABLE IF NOT EXISTS knowledge_references (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        url TEXT NOT NULL,
        description TEXT NOT NULL DEFAULT '',
        article_id INTEGER,
        created_at TEXT NOT NULL,
        FOREIGN KEY (article_id) REFERENCES articles(id) ON DELETE CASCADE
      )
    ''');
    _db.execute('CREATE INDEX IF NOT EXISTS idx_articles_category ON articles(category_id)');
    _db.execute('CREATE INDEX IF NOT EXISTS idx_references_article ON knowledge_references(article_id)');
  }

  final Database _db;

  List<Map<String, Object?>> query(String sql, [List<Object?> parameters = const []]) {
    final result = _db.select(sql, parameters);
    return result.map((row) => Map<String, Object?>.from(row)).toList();
  }

  int insert(String sql, [List<Object?> parameters = const []]) {
    _db.execute(sql, parameters);
    return _db.lastInsertRowId;
  }

  void execute(String sql, [List<Object?> parameters = const []]) {
    _db.execute(sql, parameters);
  }

  void close() => _db.dispose();
}
