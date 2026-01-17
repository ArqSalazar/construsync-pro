import 'package:freezed_annotation/freezed_annotation.dart';
import '../enums/core_enums.dart';

part 'payloads.freezed.dart';
part 'payloads.g.dart';

// ================================================
// EVENT PAYLOADS
// Strongly-typed, immutable payload objects for each event type
// ================================================

/// ACTIVO CREATED PAYLOAD
@freezed
class ActivoCreatedPayload with _$ActivoCreatedPayload {
  const factory ActivoCreatedPayload({
    required String orgId,
    required String name,
    required ActivoType activoType,
    String? address,
    double? budget,
    @Default('MXN') String currency,
  }) = _ActivoCreatedPayload;

  factory ActivoCreatedPayload.fromJson(Map<String, dynamic> json) =>
      _$ActivoCreatedPayloadFromJson(json);
}

/// WORK ORDER CREATED PAYLOAD
@freezed
class WorkOrderCreatedPayload with _$WorkOrderCreatedPayload {
  const factory WorkOrderCreatedPayload({
    required String activoId,
    required String title,
    String? description,
    @Default(WorkOrderStatus.open) WorkOrderStatus initialStatus,
    Priority? priority,
    String? assignedTo,
    DateTime? dueDate,
  }) = _WorkOrderCreatedPayload;

  factory WorkOrderCreatedPayload.fromJson(Map<String, dynamic> json) =>
      _$WorkOrderCreatedPayloadFromJson(json);
}

/// WORK ORDER STATUS CHANGED PAYLOAD
@freezed
class WorkOrderStatusChangedPayload with _$WorkOrderStatusChangedPayload {
  const factory WorkOrderStatusChangedPayload({
    required String workOrderId,
    required WorkOrderStatus oldStatus,
    required WorkOrderStatus newStatus,
    String? evidenceFileId, // REQUIRED when newStatus = CLOSED
    String? gpsLocation,
    String? note,
  }) = _WorkOrderStatusChangedPayload;

  factory WorkOrderStatusChangedPayload.fromJson(Map<String, dynamic> json) =>
      _$WorkOrderStatusChangedPayloadFromJson(json);
}

/// CHECKLIST ITEM COMPLETED PAYLOAD
@freezed
class ChecklistItemCompletedPayload with _$ChecklistItemCompletedPayload {
  const factory ChecklistItemCompletedPayload({
    required String checklistId,
    required String itemId,
    required ChecklistResult result,
    String? evidenceFileId,
    String? note,
    DateTime? completedAt,
  }) = _ChecklistItemCompletedPayload;

  factory ChecklistItemCompletedPayload.fromJson(Map<String, dynamic> json) =>
      _$ChecklistItemCompletedPayloadFromJson(json);
}

/// NOTE ADDED PAYLOAD
@freezed
class NoteAddedPayload with _$NoteAddedPayload {
  const factory NoteAddedPayload({
    required String noteId,
    required String text,
    @Default([]) List<String> mentions, // User IDs mentioned
    @Default([]) List<String> attachmentFileIds,
    String? parentNoteId, // For threaded comments
  }) = _NoteAddedPayload;

  factory NoteAddedPayload.fromJson(Map<String, dynamic> json) =>
      _$NoteAddedPayloadFromJson(json);
}

/// FILE UPLOADED PAYLOAD
@freezed
class FileUploadedPayload with _$FileUploadedPayload {
  const factory FileUploadedPayload({
    required String fileId,
    required String fileName,
    required String fileHash, // SHA256
    required int fileSize,
    required String mimeType,
    String? storagePath,
    Map<String, dynamic>? metadata, // GPS, dimensions, etc.
  }) = _FileUploadedPayload;

  factory FileUploadedPayload.fromJson(Map<String, dynamic> json) =>
      _$FileUploadedPayloadFromJson(json);
}

/// EXPENSE RECORDED PAYLOAD
@freezed
class ExpenseRecordedPayload with _$ExpenseRecordedPayload {
  const factory ExpenseRecordedPayload({
    required String expenseId,
    required double amount,
    @Default('MXN') String currency,
    required String description,
    String? vendorId,
    String? costCode,
    DateTime? expenseDate,
    @Default([]) List<String> receiptFileIds, // Evidence
  }) = _ExpenseRecordedPayload;

  factory ExpenseRecordedPayload.fromJson(Map<String, dynamic> json) =>
      _$ExpenseRecordedPayloadFromJson(json);
}

/// PAYMENT MARKED PAYLOAD
@freezed
class PaymentMarkedPayload with _$PaymentMarkedPayload {
  const factory PaymentMarkedPayload({
    required String expenseId,
    required double amountPaid,
    required DateTime paidAt,
    required String evidenceFileId, // REQUIRED
    String? paymentMethod,
    String? referenceNumber,
    String? note,
  }) = _PaymentMarkedPayload;

  factory PaymentMarkedPayload.fromJson(Map<String, dynamic> json) =>
      _$PaymentMarkedPayloadFromJson(json);
}

/// CHECKLIST CREATED PAYLOAD
@freezed
class ChecklistCreatedPayload with _$ChecklistCreatedPayload {
  const factory ChecklistCreatedPayload({
    required String activoId,
    required String title,
    String? templateId,
    DateTime? dueDate,
  }) = _ChecklistCreatedPayload;

  factory ChecklistCreatedPayload.fromJson(Map<String, dynamic> json) =>
      _$ChecklistCreatedPayloadFromJson(json);
}

/// TIMESHEET SUBMITTED PAYLOAD
@freezed
class TimesheetSubmittedPayload with _$TimesheetSubmittedPayload {
  const factory TimesheetSubmittedPayload({
    required String timesheetId,
    required String employeeId,
    required DateTime periodStart,
    required DateTime periodEnd,
    required double totalHours,
  }) = _TimesheetSubmittedPayload;

  factory TimesheetSubmittedPayload.fromJson(Map<String, dynamic> json) =>
      _$TimesheetSubmittedPayloadFromJson(json);
}

/// PURCHASE ORDER CREATED PAYLOAD
@freezed
class PurchaseOrderCreatedPayload with _$PurchaseOrderCreatedPayload {
  const factory PurchaseOrderCreatedPayload({
    required String activoId,
    required String poNumber,
    String? vendorId,
    required double totalAmount,
    @Default('MXN') String currency,
    @Default([]) List<POItemData> items,
  }) = _PurchaseOrderCreatedPayload;

  factory PurchaseOrderCreatedPayload.fromJson(Map<String, dynamic> json) =>
      _$PurchaseOrderCreatedPayloadFromJson(json);
}

/// PO ITEM DATA (nested in PO payload)
@freezed
class POItemData with _$POItemData {
  const factory POItemData({
    required String itemId,
    required String description,
    required double quantity,
    required String unit,
    required double unitPrice,
  }) = _POItemData;

  factory POItemData.fromJson(Map<String, dynamic> json) =>
      _$POItemDataFromJson(json);
}

/// ACTIVO LINKED PAYLOAD
@freezed
class ActivoLinkedPayload with _$ActivoLinkedPayload {
  const factory ActivoLinkedPayload({
    required String parentActivoId,
    required String childActivoId,
    @Default('CONSTRUCTION_OF')
    String linkType, // CONSTRUCTION_OF, MAINTAINS, etc.
  }) = _ActivoLinkedPayload;

  factory ActivoLinkedPayload.fromJson(Map<String, dynamic> json) =>
      _$ActivoLinkedPayloadFromJson(json);
}
