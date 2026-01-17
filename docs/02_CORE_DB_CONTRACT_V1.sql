-- ================================================
-- ConstrusyncPro - Core DB Contract v1
-- Supabase/Postgres Schema + RLS + RPCs
-- ================================================
--
-- CRITICAL DESIGN PRINCIPLES:
-- 1. Everything belongs to an Activo (no orphaned data)
-- 2. Multi-tenant isolation via org_id + membership
-- 3. Event log as single source of truth
-- 4. Evidence required for financial state changes
-- 5. Immutable audit trail (created_at, created_by, version)
--
-- ================================================

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Enable pg_cron for scheduled tasks (optional)
CREATE EXTENSION IF NOT EXISTS pg_cron;

-- ================================================
-- CORE TABLES
-- ================================================

-- Organizations (Constructoras)
CREATE TABLE IF NOT EXISTS organizations (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    name TEXT NOT NULL,
    status TEXT NOT NULL DEFAULT 'ACTIVE', -- ACTIVE, SUSPENDED, ARCHIVED
    settings JSONB DEFAULT '{}',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_organizations_status ON organizations(status);

-- Clients (Workspaces)
CREATE TABLE IF NOT EXISTS clients (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    org_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    status TEXT NOT NULL DEFAULT 'ACTIVE',
    metadata JSONB DEFAULT '{}',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_clients_org ON clients(org_id, status);

-- Activos (OBRA or INMUEBLE)
CREATE TABLE IF NOT EXISTS activos (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    org_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
    client_id UUID REFERENCES clients(id) ON DELETE SET NULL,
    name TEXT NOT NULL,
    activo_type TEXT NOT NULL CHECK (activo_type IN ('OBRA', 'INMUEBLE')),
    status TEXT NOT NULL DEFAULT 'ACTIVE', -- ACTIVE, COMPLETED, ARCHIVED
    address TEXT,
    budget NUMERIC(15,2),
    currency TEXT DEFAULT 'MXN',
    metadata JSONB DEFAULT '{}',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    created_by UUID NOT NULL, -- auth.users reference
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    version INTEGER NOT NULL DEFAULT 1
);

CREATE INDEX idx_activos_org ON activos(org_id, status);
CREATE INDEX idx_activos_client ON activos(client_id);
CREATE INDEX idx_activos_type ON activos(activo_type);

-- Activo Links (OBRA <-> INMUEBLE relationships)
CREATE TABLE IF NOT EXISTS activo_links (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    parent_activo_id UUID NOT NULL REFERENCES activos(id) ON DELETE CASCADE,
    child_activo_id UUID NOT NULL REFERENCES activos(id) ON DELETE CASCADE,
    link_type TEXT NOT NULL, -- CONSTRUCTION_OF, MAINTAINS, MANAGES, etc.
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    created_by UUID NOT NULL,
    UNIQUE(parent_activo_id, child_activo_id, link_type)
);

CREATE INDEX idx_activo_links_parent ON activo_links(parent_activo_id);
CREATE INDEX idx_activo_links_child ON activo_links(child_activo_id);

-- Client Members (workspace access)
CREATE TABLE IF NOT EXISTS client_members (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    client_id UUID NOT NULL REFERENCES clients(id) ON DELETE CASCADE,
    user_id UUID NOT NULL, -- auth.users reference
    role TEXT NOT NULL, -- ADMIN, MANAGER, MEMBER, VIEWER
    permissions JSONB DEFAULT '{}',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    created_by UUID NOT NULL,
    UNIQUE(client_id, user_id)
);

CREATE INDEX idx_client_members_client ON client_members(client_id);
CREATE INDEX idx_client_members_user ON client_members(user_id);

-- Activo Members (activo-specific access)
CREATE TABLE IF NOT EXISTS activo_members (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    activo_id UUID NOT NULL REFERENCES activos(id) ON DELETE CASCADE,
    user_id UUID NOT NULL, -- auth.users reference
    role TEXT NOT NULL, -- OWNER, MANAGER, FIELD_SUPERVISOR, VIEWER
    permissions JSONB DEFAULT '{}',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    created_by UUID NOT NULL,
    UNIQUE(activo_id, user_id)
);

CREATE INDEX idx_activo_members_activo ON activo_members(activo_id);
CREATE INDEX idx_activo_members_user ON activo_members(user_id);

-- ================================================
-- EVENT LOG (Append-Only, SSOT)
-- ================================================

CREATE TABLE IF NOT EXISTS feed_events (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    event_id UUID NOT NULL UNIQUE, -- client-generated UUID
    org_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
    activo_id UUID REFERENCES activos(id) ON DELETE CASCADE, -- nullable for org-level events
    aggregate_id UUID NOT NULL, -- the entity being changed
    event_type TEXT NOT NULL, -- WORK_ORDER_STATUS_CHANGED, etc.
    schema_version INTEGER NOT NULL DEFAULT 1,
    occurred_at TIMESTAMPTZ NOT NULL, -- client timestamp
    actor_id UUID NOT NULL, -- who did it
    device_id UUID, -- which device
    payload JSONB NOT NULL, -- polymorphic event data
    server_received_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    server_sequence BIGSERIAL NOT NULL, -- monotonic server sequence
    metadata JSONB DEFAULT '{}'
);

CREATE INDEX idx_feed_events_org ON feed_events(org_id, server_sequence);
CREATE INDEX idx_feed_events_activo ON feed_events(activo_id, occurred_at);
CREATE INDEX idx_feed_events_aggregate ON feed_events(aggregate_id, occurred_at);
CREATE INDEX idx_feed_events_type ON feed_events(event_type);
CREATE INDEX idx_feed_events_sequence ON feed_events(server_sequence);

-- ================================================
-- FILES & EVIDENCE
-- ================================================

CREATE TABLE IF NOT EXISTS files (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    org_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
    activo_id UUID REFERENCES activos(id) ON DELETE CASCADE,
    file_name TEXT NOT NULL,
    file_hash TEXT NOT NULL, -- SHA256 hash for deduplication & integrity
    file_size BIGINT NOT NULL,
    mime_type TEXT NOT NULL,
    storage_path TEXT, -- Supabase Storage path
    uploaded_by UUID NOT NULL,
    uploaded_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    status TEXT NOT NULL DEFAULT 'ACTIVE', -- ACTIVE, DELETED
    metadata JSONB DEFAULT '{}' -- dimensions, GPS, etc.
);

CREATE INDEX idx_files_org ON files(org_id);
CREATE INDEX idx_files_activo ON files(activo_id);
CREATE INDEX idx_files_hash ON files(file_hash);

-- ================================================
-- CATALOGS
-- ================================================

-- Cost Codes
CREATE TABLE IF NOT EXISTS cost_codes (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    org_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
    code TEXT NOT NULL,
    description TEXT NOT NULL,
    parent_id UUID REFERENCES cost_codes(id) ON DELETE SET NULL,
    status TEXT NOT NULL DEFAULT 'ACTIVE',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE(org_id, code)
);

CREATE INDEX idx_cost_codes_org ON cost_codes(org_id, status);

-- Vendors
CREATE TABLE IF NOT EXISTS vendors (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    org_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    contact_email TEXT,
    contact_phone TEXT,
    address TEXT,
    status TEXT NOT NULL DEFAULT 'ACTIVE',
    metadata JSONB DEFAULT '{}',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_vendors_org ON vendors(org_id, status);

-- ================================================
-- WORK ORDERS
-- ================================================

CREATE TABLE IF NOT EXISTS work_orders (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    org_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
    activo_id UUID NOT NULL REFERENCES activos(id) ON DELETE CASCADE,
    work_order_number TEXT NOT NULL,
    title TEXT NOT NULL,
    description TEXT,
    work_order_type TEXT, -- CORRECTIVE, PREVENTIVE, PROJECT
    priority TEXT, -- LOW, MEDIUM, HIGH, URGENT
    status TEXT NOT NULL DEFAULT 'OPEN', -- OPEN, IN_PROGRESS, BLOCKED, CLOSED, CANCELLED
    assigned_to UUID, -- user_id
    due_date TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    created_by UUID NOT NULL,
    closed_at TIMESTAMPTZ,
    closed_by UUID,
    evidence_file_id UUID REFERENCES files(id), -- REQUIRED for CLOSED status
    metadata JSONB DEFAULT '{}',
    version INTEGER NOT NULL DEFAULT 1
);

CREATE INDEX idx_work_orders_activo ON work_orders(activo_id, status);
CREATE INDEX idx_work_orders_assigned ON work_orders(assigned_to, status);
CREATE INDEX idx_work_orders_status ON work_orders(status);

-- ================================================
-- CHECKLISTS
-- ================================================

CREATE TABLE IF NOT EXISTS checklist_templates (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    org_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    description TEXT,
    items_schema JSONB NOT NULL, -- array of questions/items
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    created_by UUID NOT NULL
);

CREATE INDEX idx_checklist_templates_org ON checklist_templates(org_id);

CREATE TABLE IF NOT EXISTS checklists (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    org_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
    activo_id UUID NOT NULL REFERENCES activos(id) ON DELETE CASCADE,
    template_id UUID REFERENCES checklist_templates(id) ON DELETE SET NULL,
    title TEXT NOT NULL,
    status TEXT NOT NULL DEFAULT 'PENDING', -- PENDING, IN_PROGRESS, COMPLETED, APPROVED, REJECTED
    due_date TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    created_by UUID NOT NULL,
    approved_at TIMESTAMPTZ,
    approved_by UUID
);

CREATE INDEX idx_checklists_activo ON checklists(activo_id, status);

CREATE TABLE IF NOT EXISTS checklist_items (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    checklist_id UUID NOT NULL REFERENCES checklists(id) ON DELETE CASCADE,
    item_order INTEGER NOT NULL,
    question TEXT NOT NULL,
    expected_result TEXT,
    actual_result TEXT,
    pass_fail TEXT, -- PASS, FAIL, CONDITIONAL, N/A
    evidence_file_id UUID REFERENCES files(id),
    notes TEXT,
    completed_at TIMESTAMPTZ,
    completed_by UUID
);

CREATE INDEX idx_checklist_items_checklist ON checklist_items(checklist_id);

-- ================================================
-- EXPENSES & INVOICES
-- ================================================

CREATE TABLE IF NOT EXISTS expenses (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    org_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
    activo_id UUID NOT NULL REFERENCES activos(id) ON DELETE CASCADE,
    expense_number TEXT NOT NULL,
    amount NUMERIC(15,2) NOT NULL,
    currency TEXT NOT NULL DEFAULT 'MXN',
    description TEXT NOT NULL,
    expense_date DATE NOT NULL,
    vendor_id UUID REFERENCES vendors(id) ON DELETE SET NULL,
    cost_code TEXT,
    status TEXT NOT NULL DEFAULT 'PENDING', -- PENDING, APPROVED, REJECTED, PAID
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    created_by UUID NOT NULL,
    approved_at TIMESTAMPTZ,
    approved_by UUID,
    receipt_file_id UUID REFERENCES files(id) -- evidence
);

CREATE INDEX idx_expenses_activo ON expenses(activo_id, status);
CREATE INDEX idx_expenses_vendor ON expenses(vendor_id);

CREATE TABLE IF NOT EXISTS invoices (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    org_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
    activo_id UUID NOT NULL REFERENCES activos(id) ON DELETE CASCADE,
    invoice_number TEXT NOT NULL,
    vendor_id UUID REFERENCES vendors(id) ON DELETE SET NULL,
    amount NUMERIC(15,2) NOT NULL,
    currency TEXT NOT NULL DEFAULT 'MXN',
    due_date DATE,
    status TEXT NOT NULL DEFAULT 'PENDING', -- PENDING, APPROVED, PAID, OVERDUE
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    paid_at TIMESTAMPTZ,
    evidence_file_id UUID REFERENCES files(id) -- REQUIRED for PAID status
);

CREATE INDEX idx_invoices_activo ON invoices(activo_id, status);

CREATE TABLE IF NOT EXISTS payments (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    org_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
    expense_id UUID REFERENCES expenses(id) ON DELETE CASCADE,
    invoice_id UUID REFERENCES invoices(id) ON DELETE CASCADE,
    amount NUMERIC(15,2) NOT NULL,
    payment_date DATE NOT NULL,
    payment_method TEXT,
    reference_number TEXT,
    evidence_file_id UUID NOT NULL REFERENCES files(id), -- REQUIRED
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    created_by UUID NOT NULL,
    CHECK (expense_id IS NOT NULL OR invoice_id IS NOT NULL)
);

CREATE INDEX idx_payments_expense ON payments(expense_id);
CREATE INDEX idx_payments_invoice ON payments(invoice_id);

-- ================================================
-- PURCHASE ORDERS & INVENTORY
-- ================================================

CREATE TABLE IF NOT EXISTS warehouses (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    org_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
    activo_id UUID REFERENCES activos(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    location TEXT,
    status TEXT NOT NULL DEFAULT 'ACTIVE',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_warehouses_activo ON warehouses(activo_id);

CREATE TABLE IF NOT EXISTS items (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    org_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
    item_code TEXT NOT NULL,
    name TEXT NOT NULL,
    description TEXT,
    unit TEXT NOT NULL, -- PIECE, METER, LITER, etc.
    category TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE(org_id, item_code)
);

CREATE INDEX idx_items_org ON items(org_id);

CREATE TABLE IF NOT EXISTS purchase_orders (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    org_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
    activo_id UUID NOT NULL REFERENCES activos(id) ON DELETE CASCADE,
    po_number TEXT NOT NULL,
    vendor_id UUID REFERENCES vendors(id) ON DELETE SET NULL,
    total_amount NUMERIC(15,2) NOT NULL,
    currency TEXT NOT NULL DEFAULT 'MXN',
    status TEXT NOT NULL DEFAULT 'DRAFT', -- DRAFT, APPROVED, SENT, RECEIVED, CANCELLED
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    approved_at TIMESTAMPTZ,
    received_at TIMESTAMPTZ
);

CREATE INDEX idx_purchase_orders_activo ON purchase_orders(activo_id, status);

-- ================================================
-- TIMESHEETS & PERSONNEL
-- ================================================

CREATE TABLE IF NOT EXISTS employees (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    org_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
    employee_number TEXT NOT NULL,
    full_name TEXT NOT NULL,
    position TEXT,
    status TEXT NOT NULL DEFAULT 'ACTIVE',
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    UNIQUE(org_id, employee_number)
);

CREATE INDEX idx_employees_org ON employees(org_id, status);

CREATE TABLE IF NOT EXISTS timesheets (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    org_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
    activo_id UUID NOT NULL REFERENCES activos(id) ON DELETE CASCADE,
    employee_id UUID NOT NULL REFERENCES employees(id) ON DELETE CASCADE,
    period_start DATE NOT NULL,
    period_end DATE NOT NULL,
    total_hours NUMERIC(6,2) NOT NULL,
    status TEXT NOT NULL DEFAULT 'DRAFT', -- DRAFT, SUBMITTED, APPROVED, REJECTED
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    submitted_at TIMESTAMPTZ,
    approved_at TIMESTAMPTZ,
    approved_by UUID
);

CREATE INDEX idx_timesheets_activo ON timesheets(activo_id, status);
CREATE INDEX idx_timesheets_employee ON timesheets(employee_id);

-- ================================================
-- COMMENTS & ACTIVITY
-- ================================================

CREATE TABLE IF NOT EXISTS comments (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    org_id UUID NOT NULL REFERENCES organizations(id) ON DELETE CASCADE,
    activo_id UUID REFERENCES activos(id) ON DELETE CASCADE,
    parent_id UUID REFERENCES comments(id) ON DELETE CASCADE, -- for threads
    reference_id UUID, -- linked entity (work_order_id, checklist_id, etc.)
    reference_type TEXT, -- WORK_ORDER, CHECKLIST, EXPENSE, etc.
    comment_text TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    created_by UUID NOT NULL
);

CREATE INDEX idx_comments_activo ON comments(activo_id, created_at DESC);
CREATE INDEX idx_comments_reference ON comments(reference_id, reference_type);

-- ================================================
-- RLS POLICIES
-- ================================================

-- Enable RLS on all tables
ALTER TABLE organizations ENABLE ROW LEVEL SECURITY;
ALTER TABLE clients ENABLE ROW LEVEL SECURITY;
ALTER TABLE activos ENABLE ROW LEVEL SECURITY;
ALTER TABLE activo_links ENABLE ROW LEVEL SECURITY;
ALTER TABLE client_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE activo_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE feed_events ENABLE ROW LEVEL SECURITY;
ALTER TABLE files ENABLE ROW LEVEL SECURITY;
ALTER TABLE cost_codes ENABLE ROW LEVEL SECURITY;
ALTER TABLE vendors ENABLE ROW LEVEL SECURITY;
ALTER TABLE work_orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE checklists ENABLE ROW LEVEL SECURITY;
ALTER TABLE checklist_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE expenses ENABLE ROW LEVEL SECURITY;
ALTER TABLE invoices ENABLE ROW LEVEL SECURITY;
ALTER TABLE payments ENABLE ROW LEVEL SECURITY;
ALTER TABLE warehouses ENABLE ROW LEVEL SECURITY;
ALTER TABLE items ENABLE ROW LEVEL SECURITY;
ALTER TABLE purchase_orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE employees ENABLE ROW LEVEL SECURITY;
ALTER TABLE timesheets ENABLE ROW LEVEL SECURITY;
ALTER TABLE comments ENABLE ROW LEVEL SECURITY;

-- Helper function: check if user is member of org
CREATE OR REPLACE FUNCTION is_org_member(org_uuid UUID)
RETURNS BOOLEAN AS $$
BEGIN
    RETURN EXISTS (
        SELECT 1 FROM client_members cm
        JOIN clients c ON c.id = cm.client_id
        WHERE c.org_id = org_uuid AND cm.user_id = auth.uid()
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Helper function: check if user is member of activo
CREATE OR REPLACE FUNCTION is_activo_member(activo_uuid UUID)
RETURNS BOOLEAN AS $$
BEGIN
    RETURN EXISTS (
        SELECT 1 FROM activo_members
        WHERE activo_id = activo_uuid AND user_id = auth.uid()
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- RLS Policy: Activos (user must be activo_member or client_member of parent client)
CREATE POLICY activos_select_policy ON activos
    FOR SELECT USING (
        is_activo_member(id) OR is_org_member(org_id)
    );

CREATE POLICY activos_insert_policy ON activos
    FOR INSERT WITH CHECK (
        is_org_member(org_id)
    );

CREATE POLICY activos_update_policy ON activos
    FOR UPDATE USING (
        is_activo_member(id)
    );

-- RLS Policy: Work Orders
CREATE POLICY work_orders_select_policy ON work_orders
    FOR SELECT USING (
        is_activo_member(activo_id)
    );

CREATE POLICY work_orders_insert_policy ON work_orders
    FOR INSERT WITH CHECK (
        is_activo_member(activo_id)
    );

CREATE POLICY work_orders_update_policy ON work_orders
    FOR UPDATE USING (
        is_activo_member(activo_id)
    );

-- RLS Policy: Feed Events
CREATE POLICY feed_events_select_policy ON feed_events
    FOR SELECT USING (
        is_org_member(org_id) AND (activo_id IS NULL OR is_activo_member(activo_id))
    );

CREATE POLICY feed_events_insert_policy ON feed_events
    FOR INSERT WITH CHECK (
        is_org_member(org_id) AND (activo_id IS NULL OR is_activo_member(activo_id))
    );

-- Similar policies for all other tables...
-- (repeat pattern: check org_member OR activo_member based on table scope)

-- ================================================
-- CORE RPC FUNCTIONS
-- ================================================

-- RPC 1: publish_event
-- Validates schema, enforces permissions, inserts into feed_events
CREATE OR REPLACE FUNCTION publish_event(
    p_event_id UUID,
    p_aggregate_id UUID,
    p_event_type TEXT,
    p_schema_version INTEGER,
    p_occurred_at TIMESTAMPTZ,
    p_actor_id UUID,
    p_device_id UUID,
    p_payload JSONB,
    p_org_id UUID,
    p_activo_id UUID DEFAULT NULL
)
RETURNS TABLE(event_record JSONB) AS $$
DECLARE
    v_event_record RECORD;
BEGIN
    -- Validation: check if user is member
    IF p_activo_id IS NOT NULL THEN
        IF NOT is_activo_member(p_activo_id) THEN
            RAISE EXCEPTION 'User is not a member of this activo';
        END IF;
    ELSIF NOT is_org_member(p_org_id) THEN
        RAISE EXCEPTION 'User is not a member of this organization';
    END IF;

    -- Validation: schema_version (for now just check >= 1)
    IF p_schema_version < 1 THEN
        RAISE EXCEPTION 'Invalid schema_version: %', p_schema_version;
    END IF;

    -- Insert event
    INSERT INTO feed_events (
        event_id, org_id, activo_id, aggregate_id, event_type,
        schema_version, occurred_at, actor_id, device_id, payload
    ) VALUES (
        p_event_id, p_org_id, p_activo_id, p_aggregate_id, p_event_type,
        p_schema_version, p_occurred_at, p_actor_id, p_device_id, p_payload
    )
    RETURNING * INTO v_event_record;

    -- Return event record
    RETURN QUERY SELECT row_to_json(v_event_record)::JSONB;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- RPC 2: link_activo_to_activo
-- Creates activo_links + emits event
CREATE OR REPLACE FUNCTION link_activo_to_activo(
    p_parent_activo_id UUID,
    p_child_activo_id UUID,
    p_link_type TEXT
)
RETURNS TABLE(link_record JSONB) AS $$
DECLARE
    v_link RECORD;
    v_event_id UUID;
    v_org_id UUID;
BEGIN
    -- Check permissions on both activos
    IF NOT is_activo_member(p_parent_activo_id) THEN
        RAISE EXCEPTION 'User is not a member of parent activo';
    END IF;
    IF NOT is_activo_member(p_child_activo_id) THEN
        RAISE EXCEPTION 'User is not a member of child activo';
    END IF;

    -- Get org_id from parent
    SELECT org_id INTO v_org_id FROM activos WHERE id = p_parent_activo_id;

    -- Create link
    INSERT INTO activo_links (parent_activo_id, child_activo_id, link_type, created_by)
    VALUES (p_parent_activo_id, p_child_activo_id, p_link_type, auth.uid())
    RETURNING * INTO v_link;

    -- Emit event
    v_event_id := uuid_generate_v4();
    INSERT INTO feed_events (
        event_id, org_id, activo_id, aggregate_id, event_type,
        schema_version, occurred_at, actor_id, device_id, payload
    ) VALUES (
        v_event_id, v_org_id, p_parent_activo_id, p_parent_activo_id, 'ACTIVO_LINKED',
        1, NOW(), auth.uid(), NULL, jsonb_build_object(
            'parent_activo_id', p_parent_activo_id,
            'child_activo_id', p_child_activo_id,
            'link_type', p_link_type
        )
    );

    RETURN QUERY SELECT row_to_json(v_link)::JSONB;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- RPC 3: close_work_order_with_evidence
-- Validates evidence exists, changes status, emits event
CREATE OR REPLACE FUNCTION close_work_order_with_evidence(
    p_work_order_id UUID,
    p_evidence_file_id UUID,
    p_note TEXT DEFAULT NULL
)
RETURNS TABLE(work_order_record JSONB) AS $$
DECLARE
    v_work_order RECORD;
    v_event_id UUID;
    v_org_id UUID;
    v_activo_id UUID;
BEGIN
    -- Get work order
    SELECT * INTO v_work_order FROM work_orders WHERE id = p_work_order_id;
    
    IF v_work_order IS NULL THEN
        RAISE EXCEPTION 'Work order not found: %', p_work_order_id;
    END IF;

    -- Check permissions
    IF NOT is_activo_member(v_work_order.activo_id) THEN
        RAISE EXCEPTION 'User is not a member of this activo';
    END IF;

    -- Validate evidence exists
    IF NOT EXISTS (SELECT 1 FROM files WHERE id = p_evidence_file_id AND status = 'ACTIVE') THEN
        RAISE EXCEPTION 'Evidence file not found or deleted: %', p_evidence_file_id;
    END IF;

    -- Close work order
    UPDATE work_orders
    SET status = 'CLOSED',
        closed_at = NOW(),
        closed_by = auth.uid(),
        evidence_file_id = p_evidence_file_id,
        version = version + 1
    WHERE id = p_work_order_id
    RETURNING * INTO v_work_order;

    -- Emit event
    v_event_id := uuid_generate_v4();
    v_org_id := v_work_order.org_id;
    v_activo_id := v_work_order.activo_id;

    INSERT INTO feed_events (
        event_id, org_id, activo_id, aggregate_id, event_type,
        schema_version, occurred_at, actor_id, device_id, payload
    ) VALUES (
        v_event_id, v_org_id, v_activo_id, p_work_order_id, 'WORK_ORDER_CLOSED',
        1, NOW(), auth.uid(), NULL, jsonb_build_object(
            'work_order_id', p_work_order_id,
            'evidence_file_id', p_evidence_file_id,
            'note', p_note
        )
    );

    RETURN QUERY SELECT row_to_json(v_work_order)::JSONB;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ================================================
-- MATERIALIZED VIEWS / PROJECTIONS (for Dashboard)
-- ================================================

-- Example: Activo Summary (recalculated from events)
CREATE MATERIALIZED VIEW IF NOT EXISTS mv_activo_summary AS
SELECT
    a.id AS activo_id,
    a.name AS activo_name,
    COUNT(DISTINCT wo.id) AS total_work_orders,
    COUNT(DISTINCT wo.id) FILTER (WHERE wo.status IN ('OPEN', 'IN_PROGRESS')) AS open_work_orders,
    COALESCE(SUM(e.amount), 0) AS total_expenses,
    a.budget,
    CASE WHEN a.budget > 0 THEN (COALESCE(SUM(e.amount), 0) / a.budget * 100) ELSE 0 END AS budget_usage_percent,
    MAX(fe.occurred_at) AS last_activity_at
FROM activos a
LEFT JOIN work_orders wo ON wo.activo_id = a.id
LEFT JOIN expenses e ON e.activo_id = a.id AND e.status = 'APPROVED'
LEFT JOIN feed_events fe ON fe.activo_id = a.id
WHERE a.status = 'ACTIVE'
GROUP BY a.id, a.name, a.budget;

CREATE UNIQUE INDEX idx_mv_activo_summary_id ON mv_activo_summary(activo_id);

-- Refresh function (call from cron or manually)
CREATE OR REPLACE FUNCTION refresh_activo_summary()
RETURNS VOID AS $$
BEGIN
    REFRESH MATERIALIZED VIEW CONCURRENTLY mv_activo_summary;
END;
$$ LANGUAGE plpgsql;

-- ================================================
-- END OF CORE DB CONTRACT V1
-- ================================================
