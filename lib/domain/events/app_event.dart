import 'package:freezed_annotation/freezed_annotation.dart';
import '../enums/core_enums.dart';
import 'payloads.dart';

part 'app_event.freezed.dart';
part 'app_event.g.dart';

// ================================================
// APP EVENT - FREEZED UNION
// Strongly-typed event system with envelope pattern
// ================================================

/// Base event envelope with polymorphic payload
/// Uses Freezed union with SCREAMING_SNAKE_CASE unionKey
///
/// All events follow the canonical envelope structure:
/// - event_id: UUID (client-generated)
/// - aggregate_id: UUID of the entity being changed
/// - event_type: SCREAMING_SNAKE_CASE string (auto-generated from union)
/// - schema_version: Integer for forward compatibility
/// - occurred_at: ISO8601 timestamp (client time)
/// - actor_id: UUID of user who triggered the event
/// - device_id: UUID of device where event was created
/// - payload: Polymorphic based on event_type
@Freezed(
  unionKey: 'event_type',
  unionValueCase: FreezedUnionCase.screamingSnake,
)
sealed class AppEvent with _$AppEvent {
  // ================================================
  // ACTIVO EVENTS
  // ================================================

  const factory AppEvent.activoCreated({
    required String eventId,
    required String aggregateId,
    @Default(1) int schemaVersion,
    required DateTime occurredAt,
    required String actorId,
    required String deviceId,
    required ActivoCreatedPayload payload,
  }) = ActivoCreatedEvent;

  const factory AppEvent.activoLinked({
    required String eventId,
    required String aggregateId,
    @Default(1) int schemaVersion,
    required DateTime occurredAt,
    required String actorId,
    required String deviceId,
    required ActivoLinkedPayload payload,
  }) = ActivoLinkedEvent;

  // ================================================
  // WORK ORDER EVENTS
  // ================================================

  const factory AppEvent.workOrderCreated({
    required String eventId,
    required String aggregateId,
    @Default(1) int schemaVersion,
    required DateTime occurredAt,
    required String actorId,
    required String deviceId,
    required WorkOrderCreatedPayload payload,
  }) = WorkOrderCreatedEvent;

  const factory AppEvent.workOrderStatusChanged({
    required String eventId,
    required String aggregateId,
    @Default(1) int schemaVersion,
    required DateTime occurredAt,
    required String actorId,
    required String deviceId,
    required WorkOrderStatusChangedPayload payload,
  }) = WorkOrderStatusChangedEvent;

  // ================================================
  // CHECKLIST EVENTS
  // ================================================

  const factory AppEvent.checklistCreated({
    required String eventId,
    required String aggregateId,
    @Default(1) int schemaVersion,
    required DateTime occurredAt,
    required String actorId,
    required String deviceId,
    required ChecklistCreatedPayload payload,
  }) = ChecklistCreatedEvent;

  const factory AppEvent.checklistItemCompleted({
    required String eventId,
    required String aggregateId,
    @Default(1) int schemaVersion,
    required DateTime occurredAt,
    required String actorId,
    required String deviceId,
    required ChecklistItemCompletedPayload payload,
  }) = ChecklistItemCompletedEvent;

  // ================================================
  // COMMUNICATION EVENTS
  // ================================================

  const factory AppEvent.noteAdded({
    required String eventId,
    required String aggregateId,
    @Default(1) int schemaVersion,
    required DateTime occurredAt,
    required String actorId,
    required String deviceId,
    required NoteAddedPayload payload,
  }) = NoteAddedEvent;

  // ================================================
  // DOCUMENT EVENTS
  // ================================================

  const factory AppEvent.fileUploaded({
    required String eventId,
    required String aggregateId,
    @Default(1) int schemaVersion,
    required DateTime occurredAt,
    required String actorId,
    required String deviceId,
    required FileUploadedPayload payload,
  }) = FileUploadedEvent;

  // ================================================
  // FINANCIAL EVENTS
  // ================================================

  const factory AppEvent.expenseRecorded({
    required String eventId,
    required String aggregateId,
    @Default(1) int schemaVersion,
    required DateTime occurredAt,
    required String actorId,
    required String deviceId,
    required ExpenseRecordedPayload payload,
  }) = ExpenseRecordedEvent;

  const factory AppEvent.paymentMarked({
    required String eventId,
    required String aggregateId,
    @Default(1) int schemaVersion,
    required DateTime occurredAt,
    required String actorId,
    required String deviceId,
    required PaymentMarkedPayload payload,
  }) = PaymentMarkedEvent;

  // ================================================
  // PURCHASE EVENTS
  // ================================================

  const factory AppEvent.purchaseOrderCreated({
    required String eventId,
    required String aggregateId,
    @Default(1) int schemaVersion,
    required DateTime occurredAt,
    required String actorId,
    required String deviceId,
    required PurchaseOrderCreatedPayload payload,
  }) = PurchaseOrderCreatedEvent;

  // ================================================
  // PERSONNEL EVENTS
  // ================================================

  const factory AppEvent.timesheetSubmitted({
    required String eventId,
    required String aggregateId,
    @Default(1) int schemaVersion,
    required DateTime occurredAt,
    required String actorId,
    required String deviceId,
    required TimesheetSubmittedPayload payload,
  }) = TimesheetSubmittedEvent;

  // ================================================
  // FORWARD COMPATIBILITY
  // Unknown event type (for future server events not yet implemented in client)
  // ================================================

  const factory AppEvent.unknown({
    required String eventId,
    required String aggregateId,
    @Default(1) int schemaVersion,
    required DateTime occurredAt,
    required String actorId,
    required String deviceId,
    required Map<String, dynamic> payload,
  }) = UnknownEvent;

  // JSON serialization
  factory AppEvent.fromJson(Map<String, dynamic> json) =>
      _$AppEventFromJson(json);
}

// ================================================
// HELPER EXTENSIONS
// ================================================

extension AppEventExtension on AppEvent {
  /// Get the event type as a SCREAMING_SNAKE_CASE string
  String get eventType => map(
    activoCreated: (_) => 'ACTIVO_CREATED',
    activoLinked: (_) => 'ACTIVO_LINKED',
    workOrderCreated: (_) => 'WORK_ORDER_CREATED',
    workOrderStatusChanged: (_) => 'WORK_ORDER_STATUS_CHANGED',
    checklistCreated: (_) => 'CHECKLIST_CREATED',
    checklistItemCompleted: (_) => 'CHECKLIST_ITEM_COMPLETED',
    noteAdded: (_) => 'NOTE_ADDED',
    fileUploaded: (_) => 'FILE_UPLOADED',
    expenseRecorded: (_) => 'EXPENSE_RECORDED',
    paymentMarked: (_) => 'PAYMENT_MARKED',
    purchaseOrderCreated: (_) => 'PURCHASE_ORDER_CREATED',
    timesheetSubmitted: (_) => 'TIMESHEET_SUBMITTED',
    unknown: (_) => 'UNKNOWN',
  );

  /// Check if event requires evidence
  bool get requiresEvidence => map(
    workOrderStatusChanged: (event) =>
        event.payload.newStatus == WorkOrderStatus.closed,
    paymentMarked: (_) => true,
    checklistItemCompleted: (event) =>
        event.payload.result == ChecklistResult.fail ||
        event.payload.result == ChecklistResult.conditional,
    orElse: () => false,
  );

  /// Get activo ID from payload (if applicable)
  String? get activoId => maybeMap(
    activoCreated: (event) => event.aggregateId,
    workOrderCreated: (event) => event.payload.activoId,
    checklistCreated: (event) => event.payload.activoId,
    expenseRecorded: (event) => event.aggregateId,
    orElse: () => null,
  );
}
