# 💰 FINANZAS MODULE - MASTER SPEC

## Overview

The **Finanzas** module manages all financial aspects of an Activo, including expense recording, invoice management, payment tracking, and budget control. It enforces evidence-based workflows where financial state changes (marking expenses as paid) require mandatory evidence attachment.

## Product Context

### Users & Permissions
- **Field Workers**: Record minor expenses with receipts
- **Office Staff**: Create invoices, manage budget lines
- **Finance Team**: Approve expenses, mark payments
- **Activo Owner**: View financial reports, budget vs actual

### Business Rules

1. **Evidence Required**: Marking any expense or invoice as "Paid" or "Collected" requires attaching evidence (photo of receipt, payment confirmation, wire transfer proof)
2. **Budget Control**: All expenses must reference a cost_code; if budget line exists, warn when overspent
3. **Multi-Currency**: Support MXN, USD, EUR with currency field on each transaction
4. **Approval Workflow**: Expenses above threshold require approval before payment
5. **Offline Recording**: Field workers must be able to record expenses completely offline

---

## Entities

### 1. Expense

**Purpose**: Record of a cost incurred on the Activo

**Attributes**:
```dart
class Expense {
  final String id;                  // UUID
  final String activoId;            // Parent activo
  final String expenseNumber;       // Auto-generated (EXP-2024-001)
  final double amount;              //decimal(15,2)
  final String currency;            // MXN, USD, EUR
  final String description;         // What was purchased
  final DateTime expenseDate;       // When expense occurred
  final String? vendorId;           // Optional vendor reference
  final String? costCode;           // Budget category
  final ExpenseStatus status;       // PENDING, APPROVED, REJECTED, PAID
  final String createdBy;           // User ID
  final DateTime createdAt;
  final String? approvedBy;
  final DateTime? approvedAt;
  final String? receiptFileId;      // Evidence file ID
}
```

**State Machine**:
```
PENDING -> APPROVED -> PAID
        -> REJECTED (terminal)
```

### 2. Invoice

**Purpose**: Formal billing document from vendor

**Attributes**:
```dart
class Invoice {
  final String id;
  final String activoId;
  final String invoiceNumber;       // Vendor's invoice #
  final String vendorId;
  final double amount;
  final String currency;
  final DateTime? dueDate;
  final PaymentStatus status;       // PENDING, APPROVED, PAID, OVERDUE
  final DateTime createdAt;
  final DateTime? paidAt;
  final String? evidenceFileId;     // REQUIRED when status = PAID
}
```

### 3. Payment

**Purpose**: Record of actual payment made

**Attributes**:
```dart
class Payment {
  final String id;
  final String? expenseId;          // Either expense or invoice
  final String? invoiceId;
  final double amount;
  final DateTime paymentDate;
  final String? paymentMethod;      // CASH, TRANSFER, CHECK, etc.
  final String? referenceNumber;
  final String evidenceFileId;      // REQUIRED
  final String createdBy;
  final DateTime createdAt;
}
```

### 4. BudgetLine

**Purpose**: Budgeted amount per cost code for the Activo

**Attributes**:
```dart
class BudgetLine {
  final String id;
  final String activoId;
  final String costCode;
  final double budgetedAmount;
  final double spentAmount;         // Updated from projection
  final String currency;
  final DateTime createdAt;
}
```

---

## Events Produced

### 1. EXPENSE_RECORDED
```json
{
  "event_type": "EXPENSE_RECORDED",
  "aggregate_id": "<expense_id>",
  "payload": {
    "expense_id": "uuid",
    "activo_id": "uuid",
    "amount": 1500.50,
    "currency": "MXN",
    "description": "Materiales de construcción",
    "vendor_id": "uuid",
    "cost_code": "MAT-001",
    "expense_date": "2024-01-15",
    "receipt_file_ids": ["uuid1", "uuid2"]
  }
}
```

### 2. EXPENSE_APPROVED
```json
{
  "event_type": "EXPENSE_APPROVED",
  "aggregate_id": "<expense_id>",
  "payload": {
    "expense_id": "uuid",
    "approved_by": "uuid",
    "approved_at": "2024-01-16T10:00:00Z",
    "note": "Approved for payment"
  }
}
```

### 3. PAYMENT_MARKED
```json
{
  "event_type": "PAYMENT_MARKED",
  "aggregate_id": "<expense_id>",
  "payload": {
    "expense_id": "uuid",
    "amount_paid": 1500.50,
    "paid_at": "2024-01-20T14:30:00Z",
    "evidence_file_id": "uuid",  // REQUIRED
    "payment_method": "TRANSFER",
    "reference_number": "TRF-123456"
  }
}
```

### 4. INVOICE_CREATED, INVOICE_APPROVED, INVOICE_PAID

Similar structure to expense events.

---

## Events Consumed

- **FILE_UPLOADED**: Link receipts and payment evidence to expenses/invoices
- **ACTIVO_CREATED**: Initialize budget lines for new activo

---

## UI Routes

### Primary Routes
- `/activos/:id/finanzas` - Finance dashboard for activo
- `/activos/:id/finanzas/gastos` - Expense list & create
- `/activos/:id/finanzas/facturas` - Invoice list & create
- `/activos/:id/finanzas/presupuesto` - Budget vs Actual view

### Detail Routes
- `/activos/:id/finanzas/gastos/:expenseId` - Expense detail & approval
- `/activos/:id/finanzas/facturas/:invoiceId` - Invoice detail & payment

---

## Boundaries (What This Module Does NOT Do)

- ❌ Does NOT handle payroll or employee salaries (see Personal module)
- ❌ Does NOT manage bank accounts or accounting GL entries
- ❌ Does NOT generate tax reports (future: Integrations module)
- ❌ Does NOT handle purchase orders (see Compras module)

---

## Offline Behavior

### Critical Offline Paths

1. **Record Expense**: Field worker takes photo of receipt, fills expense form, saves offline
   - Event: `EXPENSE_RECORDED` stored in local outbox
   - Receipt image stored locally with hash
   - UI shows "Pending sync" badge
   - On reconnect: upload receipt, then publish event

2. **View Budget Status**: Cache budget lines and spent projections
   - Refresh on sync but allow stale data offline

3. **Approve Expense**: Manager can approve offline (event queued)

### Sync Strategy

- **Push Priority**: High (financial data is critical)
- **Conflict Resolution**: Last-write-wins by `occurred_at` (rare for expenses)
- **Evidence Upload**: Must complete before marking PAID

---

## Dashboard Projections/KPIs

### Finance Dashboard Widgets

1. **Budget vs Spent**
   ```
   Card showing:
   - Total Budget: $100,000
   - Total Spent: $65,000
   - Remaining: $35,000
   - Progress bar (65% used)
   ```

2. **Pending Approvals**
   - Count of expenses awaiting approval
   - Total amount pending

3. **Invoices Due**
   - Count of unpaid invoices
   - Total amount due
   - Overdue count (past due_date)

4. **Top 5 Expenses This Month**
   - Bar chart by cost_code

5. **Cash Flow Timeline**
   - Line chart: expenses over time

### Projection Queries

```sql
-- Projection: Budget usage per cost code
SELECT 
  bl.cost_code,
  bl.budgeted_amount,
  COALESCE(SUM(e.amount), 0) as spent_amount,
  bl.budgeted_amount - COALESCE(SUM(e.amount), 0) as remaining
FROM budget_lines bl
LEFT JOIN expenses e ON e.cost_code = bl.cost_code AND e.status = 'APPROVED'
WHERE bl.activo_id = ?
GROUP BY bl.cost_code;

-- Projection: Pending approvals
SELECT COUNT(*), SUM(amount)
FROM expenses
WHERE activo_id = ? AND status = 'PENDING';
```

---

## Data Model (Supabase)

### Tables

```sql
-- Expenses
CREATE TABLE expenses (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  org_id UUID NOT NULL REFERENCES organizations(id),
  activo_id UUID NOT NULL REFERENCES activos(id),
  expense_number TEXT NOT NULL,
  amount NUMERIC(15,2) NOT NULL,
  currency TEXT NOT NULL DEFAULT 'MXN',
  description TEXT NOT NULL,
  expense_date DATE NOT NULL,
  vendor_id UUID REFERENCES vendors(id),
  cost_code TEXT,
  status TEXT NOT NULL DEFAULT 'PENDING',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  created_by UUID NOT NULL,
  approved_at TIMESTAMPTZ,
  approved_by UUID,
  receipt_file_id UUID REFERENCES files(id)
);

CREATE INDEX idx_expenses_activo ON expenses(activo_id, status);
CREATE INDEX idx_expenses_vendor ON expenses(vendor_id);
CREATE INDEX idx_expenses_cost_code ON expenses(cost_code);

-- Invoices
CREATE TABLE invoices (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  org_id UUID NOT NULL REFERENCES organizations(id),
  activo_id UUID NOT NULL REFERENCES activos(id),
  invoice_number TEXT NOT NULL,
  vendor_id UUID REFERENCES vendors(id),
  amount NUMERIC(15,2) NOT NULL,
  currency TEXT NOT NULL DEFAULT 'MXN',
  due_date DATE,
  status TEXT NOT NULL DEFAULT 'PENDING',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  paid_at TIMESTAMPTZ,
  evidence_file_id UUID REFERENCES files(id) -- REQUIRED when paid
);

-- Payments
CREATE TABLE payments (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  org_id UUID NOT NULL REFERENCES organizations(id),
  expense_id UUID REFERENCES expenses(id),
  invoice_id UUID REFERENCES invoices(id),
  amount NUMERIC(15,2) NOT NULL,
  payment_date DATE NOT NULL,
  payment_method TEXT,
  reference_number TEXT,
  evidence_file_id UUID NOT NULL REFERENCES files(id), -- REQUIRED
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  created_by UUID NOT NULL,
  CHECK (expense_id IS NOT NULL OR invoice_id IS NOT NULL)
);

-- Budget Lines
CREATE TABLE budget_lines (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  org_id UUID NOT NULL REFERENCES organizations(id),
  activo_id UUID NOT NULL REFERENCES activos(id),
  cost_code TEXT NOT NULL,
  budgeted_amount NUMERIC(15,2) NOT NULL,
  spent_amount NUMERIC(15,2) DEFAULT 0,
  currency TEXT NOT NULL DEFAULT 'MXN',
  created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_budget_lines_activo ON budget_lines(activo_id);
```

### RLS Policies

```sql
-- Expenses RLS
CREATE POLICY expenses_select_policy ON expenses
  FOR SELECT USING (is_activo_member(activo_id));

CREATE POLICY expenses_insert_policy ON expenses
  FOR INSERT WITH CHECK (is_activo_member(activo_id));

-- Similar for invoices, payments, budget_lines
```

---

## Use Cases

### 1. Record Expense (Offline)

**Actor**: Field Worker

**Preconditions**: User has activo access

**Flow**:
1. User navigates to `/activos/:id/finanzas/gastos`
2. Taps "Nuevo Gasto"
3. Fills form:
   - Description
   - Amount & Currency
   - Cost Code (dropdown from catalog)
   - Expense Date
   - Takes photo of receipt (camera or gallery)
4. Taps "Guardar"
5. System:
   - Generates expense_id (UUID)
   - Calculates file hash for receipt
   - Stores receipt locally
   - Creates `EXPENSE_RECORDED` event in outbox as PENDING
   - Updates UI optimistically
6. When online:
   - Upload receipt to Supabase Storage
   - Publish `EXPENSE_RECORDED` event via RPC
   - Mark event as SYNCED

**Postconditions**: Expense visible in list, marked "Pending Approval"

### 2. Approve Expense

**Actor**: Finance Manager

**Preconditions**: Expense in PENDING status

**Flow**:
1. Manager reviews expense detail
2. Verifies receipt photo
3. Taps "Aprobar"
4. System:
   - Creates `EXPENSE_APPROVED` event
   - Updates local projection
   - Syncs to server

### 3. Mark Payment

**Actor**: Finance Team

**Preconditions**: Expense in APPROVED status, evidence file uploaded

**Flow**:
1. User navigates to expense detail
2. Taps "Marcar como Pagado"
3. Fills payment form:
   - Payment Date
   - Payment Method
   - Reference Number
   - Upload evidence (bank confirmation, transfer receipt)
4. Taps "Guardar"
5. System:
   - Validates evidence_file_id exists
   - Creates `PAYMENT_MARKED` event with evidence
   - Updates expense status to PAID
   - Syncs

**Validation**: If no evidence, show error: "Evidencia de pago es requerida"

---

## BLoC Architecture

### ExpenseBloc

**Events**:
- `LoadExpenses`
- `CreateExpense`
- `ApproveExpense`
- `RejectExpense`
- `MarkExpensePaid`
- `FilterExpensesByStatus`

**States**:
- `ExpenseInitial`
- `ExpenseLoading`
- `ExpenseLoaded(List<Expense> expenses, filter)`
- `ExpenseError(String message)`
- `ExpenseCreated(Expense expense)` - for navigation

### BudgetBloc

**Events**:
- `LoadBudgetSummary`
- `UpdateBudgetLine`

**States**:
- `BudgetLoading`
- `BudgetLoaded(List<BudgetLine> lines, Map<String, double> spent)`
- `BudgetError`

---

## UI Mockup

### Finance Dashboard

```
┌────────────────────────────────────────────┐
│  Finanzas - Obra San Pedro                 │
├────────────────────────────────────────────┤
│  Budget vs Spent                           │
│  ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━ 65%      │
│  $65,000 / $100,000                        │
│  Remaining: $35,000                        │
├────────────────────────────────────────────┤
│  Pending Approvals          5 │ $12,500    │
│  Invoices Due               3 │ $8,000     │
│  Overdue                    1 │ $2,000     │
├────────────────────────────────────────────┤
│  Top Expenses This Month                   │
│  MAT-001  ████████████  $25,000            │
│  LAB-001  ██████       $15,000             │
│  EQP-001  ████          $10,000            │
└────────────────────────────────────────────┘
```

---

## Testing Strategy

### Unit Tests
- Expense creation with/without cost_code
- Payment validation (requires evidence)
- Budget calculation logic

### Integration Tests
- Offline expense recording + sync
- Evidence upload before payment
- RLS policy enforcement

### E2E Tests
- Full expense lifecycle (create -> approve -> pay)
- Budget overspend warning

---

## Future Enhancements

1. **Recurrent Expenses**: Monthly rent, utilities
2. **Multi-Approval Workflow**: Require 2+ approvals for large expenses
3. **Currency Conversion**: Auto-convert to base currency with exchange rates
4. **Tax Calculations**: IVA/VAT tracking
5. **Export to ERP**: Integration with accounting systems

---

## Related Modules

- **Compras**: Purchase orders feed into expenses
- **Documentos**: File storage for receipts and payment evidence
- **Dashboard**: Financial KPIs and health score
- **Config/Admin**: Cost code catalog management
