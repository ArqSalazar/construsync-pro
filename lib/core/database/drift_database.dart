import 'package:drift/drift.dart';
import 'connection/connection.dart';

part 'drift_database.g.dart';

// ================================================
// EVENT OUTBOX TABLE
// Local queue for events waiting to sync to server
// ================================================

@DataClassName('EventOutboxData')
class EventOutbox extends Table {
  /// Client-generated event ID (UUID)
  TextColumn get eventId => text()();

  /// The aggregate/entity being changed
  TextColumn get aggregateId => text()();

  /// Event type (WORK_ORDER_STATUS_CHANGED, ACTIVO_CREATED, etc.)
  TextColumn get eventType => text()();

  /// Schema version for forward compatibility
  IntColumn get schemaVersion => integer()();

  /// Client timestamp when event occurred
  DateTimeColumn get occurredAt => dateTime()();

  /// User who triggered the event
  TextColumn get actorId => text()();

  /// Device where event was created
  TextColumn get deviceId => text()();

  /// Event payload as JSON string
  TextColumn get payloadJson => text()();

  // ================================================
  // SYNC METADATA
  // ================================================

  /// Sync status: PENDING, SYNCING, SYNCED, FAILED
  TextColumn get syncStatus => text()();

  /// When event was created locally
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  /// When event was successfully synced to server
  DateTimeColumn get syncedAt => dateTime().nullable()();

  /// Number of times sync was retried
  IntColumn get retryCount => integer().withDefault(const Constant(0))();

  /// Error message if sync failed
  TextColumn get errorMessage => text().nullable()();

  @override
  Set<Column> get primaryKey => {eventId};
}

// ================================================
// ACTIVOS PROJECTION TABLE
// Local projection of activos for offline queries
// ================================================

@DataClassName('ActivoData')
class Activos extends Table {
  TextColumn get id => text()();
  TextColumn get orgId => text()();
  TextColumn get name => text()();
  TextColumn get activoType => text()(); // OBRA, INMUEBLE
  TextColumn get status => text()();
  TextColumn get address => text().nullable()();
  RealColumn get budget => real().nullable()();
  TextColumn get currency => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get createdBy => text()();
  DateTimeColumn get updatedAt => dateTime()();
  IntColumn get version => integer().withDefault(const Constant(1))();

  @override
  Set<Column> get primaryKey => {id};
}

// ================================================
// WORK ORDERS PROJECTION TABLE
// Local projection of work orders for offline queries
// ================================================

@DataClassName('WorkOrderData')
class WorkOrders extends Table {
  TextColumn get id => text()();
  TextColumn get activoId => text()();
  TextColumn get title => text()();
  TextColumn get description => text().nullable()();
  TextColumn get status => text()(); // OPEN, IN_PROGRESS, BLOCKED, CLOSED
  TextColumn get priority => text().nullable()();
  TextColumn get assignedTo => text().nullable()();
  DateTimeColumn get dueDate => dateTime().nullable()();
  DateTimeColumn get closedAt => dateTime().nullable()();
  TextColumn get evidenceFileId => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get createdBy => text()();

  @override
  Set<Column> get primaryKey => {id};
}

// ================================================
// CHECKLISTS PROJECTION TABLE
// ================================================

@DataClassName('ChecklistData')
class Checklists extends Table {
  TextColumn get id => text()();
  TextColumn get activoId => text()();
  TextColumn get title => text()();
  TextColumn get status =>
      text()(); // PENDING, IN_PROGRESS, COMPLETED, APPROVED
  DateTimeColumn get dueDate => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get createdBy => text()();
  DateTimeColumn get approvedAt => dateTime().nullable()();
  TextColumn get approvedBy => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// ================================================
// FILES PROJECTION TABLE
// Local metadata for files/evidence
// ================================================

@DataClassName('FileData')
class Files extends Table {
  TextColumn get id => text()();
  TextColumn get activoId => text().nullable()();
  TextColumn get fileName => text()();
  TextColumn get fileHash => text()(); // SHA256
  IntColumn get fileSize => integer()();
  TextColumn get mimeType => text()();
  TextColumn get storagePath => text().nullable()();
  TextColumn get uploadedBy => text()();
  DateTimeColumn get uploadedAt => dateTime()();
  TextColumn get status => text()(); // ACTIVE, DELETED
  TextColumn get metadataJson => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

// ================================================
// SYNC STATE TABLE
// Tracks last sync sequence from server
// ================================================

@DataClassName('SyncStateData')
class SyncState extends Table {
  /// Key identifier (e.g., 'last_server_sequence')
  TextColumn get key => text()();

  /// Last server sequence number received
  IntColumn get lastServerSequence => integer().nullable()();

  /// Last successful sync timestamp
  DateTimeColumn get lastSyncAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {key};
}

// ================================================
// DRIFT DATABASE DEFINITION
// ================================================

@DriftDatabase(
  tables: [EventOutbox, Activos, WorkOrders, Checklists, Files, SyncState],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        // Create all tables
        await m.createAll();

        // ================================================
        // CREATE INDEXES FOR PERFORMANCE
        // ================================================

        // Event Outbox indexes
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_outbox_sync_status '
          'ON event_outbox(sync_status, created_at);',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_outbox_aggregate '
          'ON event_outbox(aggregate_id, occurred_at);',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_outbox_type '
          'ON event_outbox(event_type);',
        );

        // Activos indexes
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_activos_org '
          'ON activos(org_id, status);',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_activos_type '
          'ON activos(activo_type);',
        );

        // Work Orders indexes
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_work_orders_activo '
          'ON work_orders(activo_id, status);',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_work_orders_assigned '
          'ON work_orders(assigned_to, status);',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_work_orders_status '
          'ON work_orders(status);',
        );

        // Files indexes
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_files_activo '
          'ON files(activo_id);',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_files_hash '
          'ON files(file_hash);',
        );

        print('[DB] Migration completed: tables and indexes created');
      },
      onUpgrade: (Migrator m, int from, int to) async {
        // Future schema migrations will go here
        print('[DB] Upgrading database from version $from to $to');
      },
    );
  }
}

/// Opens the database connection using platform-specific implementation
QueryExecutor _openConnection() {
  return LazyDatabase(() async {
    return await createDatabaseConnection('construsync_pro.db');
  });
}
