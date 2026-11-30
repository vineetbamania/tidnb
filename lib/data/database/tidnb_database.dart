import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// 100% offline-first SQLite database (§7).
class TidnbDatabase {
  TidnbDatabase({DatabaseFactory? factory, String? dbPath})
    : _customPath = dbPath {
    _factory = factory;
  }

  late final DatabaseFactory? _factory;
  final String? _customPath;
  Database? _db;

  static const int _schemaVersion = 2;

  Future<Database> get database async {
    final existing = _db;
    if (existing != null && existing.isOpen) return existing;

    final factory = _factory ?? databaseFactory;
    final path =
        _customPath ?? p.join(await factory.getDatabasesPath(), 'tidnb.db');

    final opened = await factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: _schemaVersion,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      ),
    );
    _db = opened;
    return opened;
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE baseline (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        monthly_take_home REAL NOT NULL,
        fixed_commitments REAL NOT NULL,
        free_hours_per_week REAL NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE urges (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        price REAL NOT NULL,
        usage_frequency TEXT NOT NULL,
        payment_mode TEXT NOT NULL,
        category TEXT NOT NULL,
        verdict TEXT NOT NULL,
        status TEXT NOT NULL,
        created_at TEXT NOT NULL,
        unlock_at TEXT NOT NULL,
        resolved_at TEXT,
        source_url TEXT,
        estimated_cost_per_use REAL,
        estimated_monthly_emi REAL,
        late_night_dampened INTEGER NOT NULL DEFAULT 0,
        repeat_penalty_applied INTEGER NOT NULL DEFAULT 0,
        ignored_checkins INTEGER NOT NULL DEFAULT 0,
        cravings_resisted_count INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE INDEX idx_urges_status ON urges(status)
    ''');

    await db.execute('''
      CREATE INDEX idx_urges_created_at ON urges(created_at)
    ''');

    await db.execute('''
      CREATE TABLE daily_checkins (
        date_key TEXT PRIMARY KEY,
        outcome TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        ALTER TABLE urges ADD COLUMN cravings_resisted_count INTEGER NOT NULL DEFAULT 0
      ''');
    }
  }

  Future<void> close() async {
    final existing = _db;
    if (existing != null && existing.isOpen) {
      await existing.close();
      _db = null;
    }
  }
}
