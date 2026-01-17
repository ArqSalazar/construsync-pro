// ================================================
// Core Enums for ConstrusyncPro
// All enums used across the domain layer
// ================================================

/// EVENT TYPES
/// Comprehensive list of all event types in the system
/// Used in event sourcing to identify event variants
enum EventType {
  // ================================================
  // ACTIVO EVENTS
  // ================================================
  activoCreated,
  activoUpdated,
  activoArchived,
  activoLinked,
  activoUnlinked,

  // ================================================
  // WORK ORDER EVENTS
  // ================================================
  workOrderCreated,
  workOrderAssigned,
  workOrderStatusChanged,
  workOrderClosed,
  workOrderReopened,

  // ================================================
  // CHECKLIST EVENTS
  // ================================================
  checklistCreated,
  checklistItemCompleted,
  checklistApproved,
  checklistRejected,

  // ================================================
  // FINANCIAL EVENTS
  // ================================================
  expenseRecorded,
  expenseApproved,
  expenseRejected,
  paymentMarked,
  invoiceCreated,
  invoiceApproved,
  invoicePaid,

  // ================================================
  // PURCHASE EVENTS
  // ================================================
  purchaseOrderCreated,
  purchaseOrderApproved,
  purchaseOrderReceived,
  requisitionCreated,
  requisitionApproved,

  // ================================================
  // INVENTORY EVENTS
  // ================================================
  itemAdded,
  itemTransferred,
  itemConsumed,
  stockAdjusted,
  warehouseCreated,

  // ================================================
  // PERSONNEL EVENTS
  // ================================================
  timesheetSubmitted,
  timesheetApproved,
  timesheetRejected,
  attendanceRecorded,
  crewFormed,

  // ================================================
  // DOCUMENT EVENTS
  // ================================================
  fileUploaded,
  fileDeleted,
  fileShared,
  fileVersionCreated,

  // ================================================
  // COMMUNICATION EVENTS
  // ================================================
  noteAdded,
  commentAdded,
  mentionCreated,
  activityViewed,

  // ================================================
  // FORWARD COMPATIBILITY
  // ================================================
  unknown,
}

/// SYNC STATUS
/// Status of event synchronization with server
enum SyncStatus {
  /// Event is waiting to be synced
  pending,

  /// Event is currently being synced
  syncing,

  /// Event was successfully synced to server
  synced,

  /// Event sync failed (will retry)
  failed,
}

/// WORK ORDER STATUS
enum WorkOrderStatus {
  /// Newly created, not started
  open,

  /// Currently being worked on
  inProgress,

  /// Blocked by external dependency
  blocked,

  /// Completed and closed (requires evidence)
  closed,

  /// Cancelled/not needed
  cancelled,
}

/// ACTIVO TYPE
/// Only two valid types as per business rules
enum ActivoType {
  /// Construction project
  obra,

  /// Property/building
  inmueble,
}

/// CHECKLIST RESULT
enum ChecklistResult {
  /// Item passed inspection
  pass,

  /// Item failed inspection
  fail,

  /// Passed with conditions/notes
  conditional,

  /// Not applicable
  notApplicable,
}

/// PAYMENT STATUS
enum PaymentStatus {
  /// Payment not yet made
  pending,

  /// Payment completed (requires evidence)
  paid,

  /// Payment overdue
  overdue,

  /// Payment cancelled
  cancelled,
}

/// EXPENSE STATUS
enum ExpenseStatus {
  /// Expense recorded, awaiting approval
  pending,

  /// Expense approved
  approved,

  /// Expense rejected
  rejected,

  /// Expense paid (requires evidence)
  paid,
}

/// PURCHASE ORDER STATUS
enum PurchaseOrderStatus {
  /// Draft PO, not sent
  draft,

  /// PO approved internally
  approved,

  /// PO sent to vendor
  sent,

  /// Items received
  received,

  /// PO cancelled
  cancelled,
}

/// TIMESHEET STATUS
enum TimesheetStatus {
  /// Timesheet being filled
  draft,

  /// Submitted for approval
  submitted,

  /// Approved by supervisor
  approved,

  /// Rejected, needs correction
  rejected,
}

/// PRIORITY LEVEL
enum Priority { low, medium, high, urgent }

/// FILE STATUS
enum FileStatus {
  /// File is active and accessible
  active,

  /// File has been deleted (soft delete)
  deleted,
}

/// ENTITY STATUS (Generic)
enum EntityStatus { active, archived, deleted }

// ================================================
// EXTENSION METHODS FOR SERIALIZATION
// ================================================

extension EventTypeExtension on EventType {
  /// Convert enum to SCREAMING_SNAKE_CASE for JSON serialization
  String toScreamingSnake() {
    // Convert camelCase to SCREAMING_SNAKE_CASE
    return name
        .replaceAllMapped(RegExp(r'[A-Z]'), (match) => '_${match.group(0)}')
        .toUpperCase()
        .substring(1);
  }

  /// Convert SCREAMING_SNAKE_CASE string back to enum
  static EventType fromScreamingSnake(String value) {
    // Convert SCREAMING_SNAKE_CASE to camelCase
    final parts = value.toLowerCase().split('_');
    final camelCase =
        parts.first +
        parts.skip(1).map((word) {
          if (word.isEmpty) return '';
          return word[0].toUpperCase() + word.substring(1);
        }).join();

    // Find matching enum or return unknown
    return EventType.values.firstWhere(
      (e) => e.name == camelCase,
      orElse: () => EventType.unknown,
    );
  }
}

extension SyncStatusExtension on SyncStatus {
  String get displayName {
    switch (this) {
      case SyncStatus.pending:
        return 'Pendiente';
      case SyncStatus.syncing:
        return 'Sincronizando';
      case SyncStatus.synced:
        return 'Sincronizado';
      case SyncStatus.failed:
        return 'Fallido';
    }
  }
}

extension WorkOrderStatusExtension on WorkOrderStatus {
  String get displayName {
    switch (this) {
      case WorkOrderStatus.open:
        return 'Abierta';
      case WorkOrderStatus.inProgress:
        return 'En Progreso';
      case WorkOrderStatus.blocked:
        return 'Bloqueada';
      case WorkOrderStatus.closed:
        return 'Cerrada';
      case WorkOrderStatus.cancelled:
        return 'Cancelada';
    }
  }

  bool get isActive =>
      this == WorkOrderStatus.open || this == WorkOrderStatus.inProgress;
}

extension ActivoTypeExtension on ActivoType {
  String get displayName {
    switch (this) {
      case ActivoType.obra:
        return 'Obra';
      case ActivoType.inmueble:
        return 'Inmueble';
    }
  }
}

extension PriorityExtension on Priority {
  String get displayName {
    switch (this) {
      case Priority.low:
        return 'Baja';
      case Priority.medium:
        return 'Media';
      case Priority.high:
        return 'Alta';
      case Priority.urgent:
        return 'Urgente';
    }
  }

  int get sortOrder {
    switch (this) {
      case Priority.low:
        return 0;
      case Priority.medium:
        return 1;
      case Priority.high:
        return 2;
      case Priority.urgent:
        return 3;
    }
  }
}
