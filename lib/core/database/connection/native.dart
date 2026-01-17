import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:sqlite3/sqlite3.dart';
import 'package:sqlite3_flutter_libs/sqlite3_flutter_libs.dart';

/// Creates a database connection for native platforms (iOS, Android, macOS, Windows)
/// Uses FFI-based SQLite with optimizations for offline-first architecture
Future<QueryExecutor> createDatabaseConnection(String dbName) async {
  // Android-specific: Apply workaround for older Android versions
  if (Platform.isAndroid) {
    await applyWorkaroundToOpenSqlite3OnOldAndroidVersions();
  }

  // Get the application documents directory
  // This ensures persistence across app restarts
  final appDir = await getApplicationDocumentsDirectory();
  final dbPath = p.join(appDir.path, dbName);

  print('[DB] Native database path: $dbPath');

  // Create file reference
  final file = File(dbPath);

  // Return NativeDatabase with background isolate for better performance
  return NativeDatabase.createInBackground(
    file,
    setup: (database) {
      // ================================================
      // SQLite Performance Optimizations
      // ================================================

      // Enable Write-Ahead Logging (WAL) mode
      // Benefits:
      // - Allows concurrent reads while writing
      // - Faster performance for write operations
      // - Better crash recovery
      database.execute('PRAGMA journal_mode = WAL;');

      // Set cache size to 10MB (10,000 pages of 1KB each)
      // Negative value means KB instead of pages
      // This significantly improves query performance
      database.execute('PRAGMA cache_size = -10000;');

      // Enable foreign key constraints
      // Critical for maintaining referential integrity
      database.execute('PRAGMA foreign_keys = ON;');

      // Set synchronous mode to NORMAL for better performance
      // Still provides crash safety with WAL mode
      database.execute('PRAGMA synchronous = NORMAL;');

      // Set temp_store to MEMORY for faster temp table operations
      database.execute('PRAGMA temp_store = MEMORY;');

      // Increase page size to 4096 for better I/O performance
      // Must be set before any tables are created
      database.execute('PRAGMA page_size = 4096;');

      // Auto vacuum to reclaim space (incremental mode)
      database.execute('PRAGMA auto_vacuum = INCREMENTAL;');

      print('[DB] Native database initialized with performance optimizations');
    },
  );
}
