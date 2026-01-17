import 'package:drift/drift.dart';
import 'package:drift/wasm.dart';

/// Creates a database connection for web platform
/// Uses WASM-based SQLite with browser storage
///
/// IMPORTANT: Web storage is limited and can be cleared by the browser
/// Typically limited to 50MB-250MB depending on browser
Future<QueryExecutor> createDatabaseConnection(String dbName) async {
  print('[DB] Web database: $dbName');

  // Use WasmDatabase for web platform
  // This requires sqlite3.wasm and drift_worker.js in the web/ directory
  return WasmDatabase.open(
    databaseName: dbName,
    // Path to sqlite3.wasm file (must be in web/ directory)
    sqlite3Uri: Uri.parse('sqlite3.wasm'),
    // Path to drift worker script (must be in web/ directory)
    driftWorkerUri: Uri.parse('drift_worker.js'),
  );
}
