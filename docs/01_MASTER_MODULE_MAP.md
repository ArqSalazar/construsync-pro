# 🗺️ ConstrusyncPro - Mapa de Módulos (MASTER MAP)

> **Sistema de Gestión de Construcción e Inmuebles - Offline-First, Event-Driven Architecture**

## Arquitectura General

```mermaid
graph TB
    subgraph "Frontend - Flutter Multiplatform"
        UI[UI Layer]
        BLOC[BLoC State Management]
        DOMAIN[Domain Layer - Pure Dart]
    end
    
    subgraph "Data Layer"
        LOCAL[Local SQLite - Drift]
        SYNC[Sync Engine]
        REMOTE[Supabase Client]
    end
    
    subgraph "Backend - Supabase"
        EVENTS[feed_events - Event Log]
        TABLES[Domain Tables]
        RLS[RLS Policies]
        RPC[RPC Functions]
    end
    
    UI --> BLOC
    BLOC --> DOMAIN
    DOMAIN --> LOCAL
    DOMAIN --> SYNC
    SYNC --> LOCAL
    SYNC --> REMOTE
    REMOTE --> RPC
    RPC --> EVENTS
    EVENTS --> TABLES
    RLS --> TABLES
```

---

## 1. 🏢 MÓDULO CORE - Workspaces, Activos & Membership

### Propósito
Fundamento del sistema: gestión de organizaciones, clientes (workspaces), activos (OBRA/INMUEBLE), y membresías con permisos.

### Usuarios Primarios
- **Admin**: Configuración de organizaciones
- **Office**: Creación y administración de activos
- **Field**: Visualización de activos asignados

### Entidades & Tablas

**Conceptual:**
- Organization (Constructora)
- Client (Workspace independiente por proyecto/grupo)
- Activo (OBRA o INMUEBLE)
- ActivoLink (vinculación entre activos)
- Membership (client_members, activo_members)

**Database:**
```sql
organizations (id, name, status, created_at)
clients (id, org_id, name, status, created_at)
activos (id, org_id, name, activo_type, status, address, budget, currency, created_at, created_by, updated_at, version)
activo_links (id, parent_activo_id, child_activo_id, link_type, created_at, created_by)
client_members (id, client_id, user_id, role, permissions, created_at)
activo_members (id, activo_id, user_id, role, permissions, created_at)
```

### Event Types Produced
- `ACTIVO_CREATED`
- `ACTIVO_UPDATED`
- `ACTIVO_ARCHIVED`
- `ACTIVO_LINKED`
- `ACTIVO_UNLINKED`
- `MEMBERSHIP_GRANTED`
- `MEMBERSHIP_REVOKED`

### Event Types Consumed
- None (base module)

### UI Routes
- `/workspace` - Lista de clientes/workspaces
- `/workspace/:clientId/activos` - Lista de activos del workspace
- `/activos/:id` - Detalle del activo (hub)
- `/activos/:id/settings` - Configuración y permisos

### Boundaries (Lo que NO hace)
- No maneja contenido específico de activos (construcción, mantenimiento, etc.)
- No implementa lógica de negocio de otros módulos
- Solo provee la estructura base y control de acceso

### Offline Behavior
- Cache completo de activos asignados
- Crear activos offline (pending sync)
- Modificar membresías offline (sincroniza después)
- Navegación entre activos sin conexión

### Dashboard Projections/KPIs
- Total activos activos
- Activos por tipo (OBRA vs INMUEBLE)
- Últimos activos creados
- Activos con más actividad reciente

---

## 2. 🔐 MÓDULO AUTH & IDENTITIES

### Propósito
Autenticación, autorización, gestión de usuarios, sesiones y dispositivos.

### Usuarios Primarios
- **Todos** (login/logout)
- **Admin** (gestión de usuarios)

### Entidades & Tablas

**Conceptual:**
- User (perfil)
- Session (sesión activa)
- Device (dispositivo registrado)

**Database:**
```sql
-- Supabase auth.users (built-in)
user_profiles (id, user_id, display_name, avatar_url, phone, position, metadata, created_at, updated_at)
devices (id, user_id, device_id, device_name, platform, last_seen, created_at)
```

### Event Types Produced
- `USER_LOGGED_IN`
- `USER_LOGGED_OUT`
- `DEVICE_REGISTERED`
- `PROFILE_UPDATED`

### Event Types Consumed
- None

### UI Routes
- `/login`
- `/profile`
- `/settings/devices`

### Boundaries
- No maneja permisos de datos (eso es RLS + Membership)
- Solo identifica quién es el usuario

### Offline Behavior
- Caché de perfil de usuario
- Session token almacenado localmente
- Registro de dispositivo offline (sync después)

### Dashboard Projections/KPIs
- Usuarios activos (últimas 24h)
- Dispositivos conectados

---

## 3. 🏗️ MÓDULO CONSTRUCCIÓN (Obra)

### Propósito
Bitácora diaria, avances de obra, incidencias, fotos de progreso, notas de campo.

### Usuarios Primarios
- **Field** (captura diaria)
- **Office** (revisión y reportes)
- **Owner** (visualización)

### Entidades & Tablas

**Conceptual:**
- DailyLog (bitácora diaria)
- ProgressEntry (avance de actividad)
- Incident (incidencia)
- FieldNote (nota de campo)

**Database:**
```sql
daily_logs (id, activo_id, log_date, weather, crew_count, summary, created_at, created_by)
progress_entries (id, activo_id, daily_log_id, activity_code, description, quantity, unit, percent_complete, created_at)
incidents (id, activo_id, incident_type, severity, description, location, status, created_at, created_by, resolved_at)
field_notes (id, activo_id, note_text, gps_location, created_at, created_by)
```

### Event Types Produced
- `DAILY_LOG_CREATED`
- `PROGRESS_RECORDED`
- `INCIDENT_REPORTED`
- `INCIDENT_RESOLVED`
- `FIELD_NOTE_ADDED`

### Event Types Consumed
- `FILE_UPLOADED` (para adjuntar fotos)
- `COMMENT_ADDED` (comentarios en bitácora)

### UI Routes
- `/activos/:id/construccion`
- `/activos/:id/construccion/bitacora`
- `/activos/:id/construccion/incidencias`

### Boundaries
- No maneja calidad (eso va en Calidad)
- No maneja mantenimiento (eso va en Mantenimiento)
- Solo para obras en fase de construcción

### Offline Behavior
- Captura completa offline (vital para campo)
- Fotos almacenadas localmente con hash
- Sincronización en segundo plano cuando hay red

### Dashboard Projections/KPIs
- Actividad diaria (# logs)
- Incidencias abiertas
- Progreso general (% completado)
- Timeline de hitos

---

## 4. ✅ MÓDULO CALIDAD - Checklists & Inspecciones

### Propósito
Checklists de calidad, inspecciones, punch lists, aprobaciones/rechazos.

### Usuarios Primarios
- **Field** (ejecutar checklists)
- **Quality Inspector** (aprobar/rechazar)
- **Office** (crear plantillas)

### Entidades & Tablas

**Conceptual:**
- ChecklistTemplate (plantilla reutilizable)
- Checklist (instancia de checklist)
- ChecklistItem (pregunta/verificación)
- Inspection (inspección formal)

**Database:**
```sql
checklist_templates (id, org_id, name, description, items_schema, created_at)
checklists (id, activo_id, template_id, title, status, due_date, created_at, created_by, approved_at, approved_by)
checklist_items (id, checklist_id, item_order, question, expected_result, actual_result, pass_fail, evidence_file_id, notes, completed_at, completed_by)
inspections (id, activo_id, inspection_type, inspector_id, status, findings, created_at, completed_at)
```

### Event Types Produced
- `CHECKLIST_CREATED`
- `CHECKLIST_ITEM_COMPLETED`
- `CHECKLIST_APPROVED`
- `CHECKLIST_REJECTED`
- `INSPECTION_SCHEDULED`
- `INSPECTION_COMPLETED`

### Event Types Consumed
- `FILE_UPLOADED` (evidencia)

### UI Routes
- `/activos/:id/calidad`
- `/activos/:id/calidad/checklists`
- `/activos/:id/calidad/inspections`

### Boundaries
- No maneja trabajo de mantenimiento (Work Orders)
- Solo verificaciones de calidad y cumplimiento

### Offline Behavior
- Checklists ejecutables offline
- Captura de evidencia fotográfica offline
- Sync al volver online

### Dashboard Projections/KPIs
- Checklists pendientes
- Tasa de aprobación
- Inspecciones del mes

---

## 5. 🔧 MÓDULO MANTENIMIENTO - Work Orders

### Propósito
Órdenes de trabajo (correctivo, preventivo), asignación, seguimiento, cierre con evidencia.

### Usuarios Primarios
- **Field** (ejecutar órdenes)
- **Office** (crear, asignar)
- **Manager** (aprobar cierres)

### Entidades & Tablas

**Conceptual:**
- WorkOrder (orden de trabajo)
- WorkOrderActivity (actividad/log de trabajo)

**Database:**
```sql
work_orders (id, activo_id, work_order_number, title, description, work_order_type, priority, status, assigned_to, due_date, created_at, created_by, closed_at, closed_by, evidence_file_id)
work_order_activities (id, work_order_id, activity_type, description, duration_hours, parts_used, created_at, created_by)
```

### Event Types Produced
- `WORK_ORDER_CREATED`
- `WORK_ORDER_ASSIGNED`
- `WORK_ORDER_STATUS_CHANGED`
- `WORK_ORDER_CLOSED`
- `WORK_ORDER_REOPENED`

### Event Types Consumed
- `FILE_UPLOADED` (evidencia de cierre)

### UI Routes
- `/activos/:id/mantenimiento`
- `/activos/:id/mantenimiento/ordenes/:woId`

### Boundaries
- No maneja construcción (eso es Construcción)
- Solo mantenimiento correctivo/preventivo

### Offline Behavior
- Crear órdenes offline
- Actualizar estado offline
- Captura de evidencia de cierre offline

### Dashboard Projections/KPIs
- Órdenes abiertas
- Órdenes vencidas
- Tiempo promedio de cierre
- Órdenes por prioridad

---

## 6. 💰 MÓDULO FINANZAS - Gastos, Facturas, Pagos

### Propósito
Registro de gastos, facturas, control de presupuesto, pagos/cobros con evidencia obligatoria.

### Usuarios Primarios
- **Field** (registrar gastos menores)
- **Office** (facturas, aprobaciones)
- **Finance** (pagos, cobros)
- **Owner** (reportes)

### Entidades & Tablas

**Conceptual:**
- Expense (gasto)
- Invoice (factura)
- Payment (pago/cobro)
- BudgetLine (línea presupuestal)

**Database:**
```sql
expenses (id, activo_id, expense_number, amount, currency, description, expense_date, vendor_id, cost_code, status, created_at, created_by, approved_at, approved_by)
invoices (id, activo_id, invoice_number, vendor_id, amount, currency, due_date, status, created_at, paid_at, evidence_file_id)
payments (id, expense_id, invoice_id, amount, payment_date, payment_method, reference_number, evidence_file_id, created_at, created_by)
budget_lines (id, activo_id, cost_code, budgeted_amount, spent_amount, currency, created_at)
```

### Event Types Produced
- `EXPENSE_RECORDED`
- `EXPENSE_APPROVED`
- `EXPENSE_REJECTED`
- `INVOICE_CREATED`
- `INVOICE_APPROVED`
- `PAYMENT_MARKED`
- `PAYMENT_COLLECTED`

### Event Types Consumed
- `FILE_UPLOADED` (recibos, facturas escaneadas)

### UI Routes
- `/activos/:id/finanzas`
- `/activos/:id/finanzas/gastos`
- `/activos/:id/finanzas/facturas`
- `/activos/:id/finanzas/presupuesto`

### Boundaries
- No maneja nómina (eso es Personal)
- Solo gastos directos del activo

### Offline Behavior
- Registro de gastos offline (común en campo)
- Captura de recibos/fotos offline
- Sync con validación de evidencia

### Dashboard Projections/KPIs
- Gasto vs presupuesto
- Facturas pendientes
- Flujo de caja proyectado
- Top 5 gastos del mes

---

## 7. 🛒 MÓDULO COMPRAS - Requisiciones & POs

### Propósito
Requisiciones de materiales, órdenes de compra, seguimiento de proveedores.

### Usuarios Primarios
- **Field** (solicitar materiales)
- **Office** (convertir en PO)
- **Procurement** (aprobar, negociar)

### Entidades & Tablas

**Conceptual:**
- Requisition (requisición)
- RequisitionItem (ítem de requisición)
- PurchaseOrder (orden de compra)
- POItem (ítem de PO)
- Vendor (proveedor)

**Database:**
```sql
vendors (id, org_id, name, contact_email, contact_phone, address, status, created_at)
requisitions (id, activo_id, requisition_number, requested_by, request_date, status, notes, created_at, approved_at, approved_by)
requisition_items (id, requisition_id, item_id, description, quantity, unit, estimated_cost, justification)
purchase_orders (id, activo_id, po_number, vendor_id, total_amount, currency, status, created_at, approved_at, received_at)
po_items (id, po_id, item_id, description, quantity, unit, unit_price, total_price)
```

### Event Types Produced
- `REQUISITION_CREATED`
- `REQUISITION_APPROVED`
- `REQUISITION_REJECTED`
- `PURCHASE_ORDER_CREATED`
- `PURCHASE_ORDER_APPROVED`
- `PURCHASE_ORDER_RECEIVED`

### Event Types Consumed
- `ITEM_ADDED` (from Inventario)
- `STOCK_ADJUSTED` (when PO received)

### UI Routes
- `/activos/:id/compras`
- `/activos/:id/compras/requisiciones`
- `/activos/:id/compras/ordenes`
- `/activos/:id/compras/proveedores`

### Boundaries
- No maneja inventario físico (eso es Inventario)
- Solo proceso de compra

### Offline Behavior
- Crear requisiciones offline
- Consultar proveedores offline (cache)

### Dashboard Projections/KPIs
- Requisiciones pendientes
- POs abiertas
- Tiempo promedio de aprobación

---

## 8. 📦 MÓDULO INVENTARIO - Almacenes & Stock

### Propósito
Control de almacenes, ítems, entradas/salidas, transferencias, consumos.

### Usuarios Primarios
- **Warehouse Manager** (entradas/salidas)
- **Field** (consumos)
- **Office** (reportes)

### Entidades & Tablas

**Conceptual:**
- Warehouse (almacén)
- Item (artículo/material)
- StockMovement (movimiento de inventario)
- Transfer (transferencia entre almacenes)

**Database:**
```sql
warehouses (id, activo_id, name, location, status, created_at)
items (id, org_id, item_code, name, description, unit, category, created_at)
stock_levels (id, warehouse_id, item_id, quantity, min_stock, max_stock, last_updated)
stock_movements (id, warehouse_id, item_id, movement_type, quantity, reference_id, reference_type, created_at, created_by)
transfers (id, from_warehouse_id, to_warehouse_id, status, created_at, created_by, received_at)
```

### Event Types Produced
- `ITEM_ADDED`
- `ITEM_TRANSFERRED`
- `ITEM_CONSUMED`
- `STOCK_ADJUSTED`
- `WAREHOUSE_CREATED`

### Event Types Consumed
- `PURCHASE_ORDER_RECEIVED` (entrada de stock)
- `WORK_ORDER_CLOSED` (consumo de materiales)

### UI Routes
- `/activos/:id/inventario`
- `/activos/:id/inventario/almacenes`
- `/activos/:id/inventario/movimientos`

### Boundaries
- No maneja compras (eso es Compras)
- Solo control de stock

### Offline Behavior
- Registrar consumos offline
- Transferencias offline
- Sync para actualizar niveles

### Dashboard Projections/KPIs
- Ítems bajo stock mínimo
- Movimientos del día
- Valor total de inventario

---

## 9. 👷 MÓDULO PERSONAL - Timesheets & Asistencia

### Propósito
Registro de asistencia, timesheets, cuadrillas, pre-nómina.

### Usuarios Primarios
- **Field Supervisor** (registrar asistencia)
- **HR** (revisar timesheets)
- **Finance** (pre-nómina)

### Entidades & Tablas

**Conceptual:**
- Employee (empleado)
- Crew (cuadrilla)
- Timesheet (hoja de tiempo)
- Attendance (asistencia)

**Database:**
```sql
employees (id, org_id, employee_number, full_name, position, status, created_at)
crews (id, activo_id, crew_name, supervisor_id, created_at)
crew_members (id, crew_id, employee_id, role, start_date, end_date)
timesheets (id, activo_id, employee_id, period_start, period_end, total_hours, status, created_at, submitted_at, approved_at)
attendance_records (id, activo_id, employee_id, attendance_date, clock_in, clock_out, break_duration, notes, created_at)
```

### Event Types Produced
- `TIMESHEET_SUBMITTED`
- `TIMESHEET_APPROVED`
- `TIMESHEET_REJECTED`
- `ATTENDANCE_RECORDED`
- `CREW_FORMED`

### Event Types Consumed
- None

### UI Routes
- `/activos/:id/personal`
- `/activos/:id/personal/asistencia`
- `/activos/:id/personal/timesheets`

### Boundaries
- No maneja pagos de nómina (eso es Finanzas o sistema externo)
- Solo captura de horas y asistencia

### Offline Behavior
- Registro de asistencia offline (crítico)
- Timesheets offline
- Sync periódico

### Dashboard Projections/KPIs
- Asistencia del día
- Timesheets pendientes de aprobación
- Horas trabajadas vs estimadas

---

## 10. 📄 MÓDULO DOCUMENTOS & EVIDENCIAS

### Propósito
Gestión de archivos, fotos, planos, PDFs, evidencias, hashes, control de versiones.

### Usuarios Primarios
- **Todos** (subir/ver documentos)
- **Office** (organización)

### Entidades & Tablas

**Conceptual:**
- File (archivo/evidencia)
- FileVersion (versión de archivo)
- FilePermission (permisos de acceso)

**Database:**
```sql
files (id, activo_id, file_name, file_hash, file_size, mime_type, storage_path, uploaded_by, uploaded_at, status, metadata)
file_versions (id, file_id, version_number, file_hash, uploaded_at, uploaded_by)
file_permissions (id, file_id, user_id, permission_level, granted_at)
```

### Event Types Produced
- `FILE_UPLOADED`
- `FILE_DELETED`
- `FILE_SHARED`
- `FILE_VERSION_CREATED`

### Event Types Consumed
- All (vinculación de evidencia)

### UI Routes
- `/activos/:id/documentos`
- `/activos/:id/documentos/:fileId`
- `/files` (vista global)

### Boundaries
- No interpreta contenido de archivos
- Solo almacenamiento y metadata

### Offline Behavior
- Descarga selectiva de archivos críticos
- Subida diferida de fotos/evidencias
- Cache local con límites de tamaño

### Dashboard Projections/KPIs
- Documentos subidos hoy
- Espacio utilizado
- Documentos sin permisos

---

## 11. 💬 MÓDULO COMUNICACIÓN - Comentarios & Actividad

### Propósito
Comentarios en bitácora, menciones, feed de actividad, notificaciones.

### Usuarios Primarios
- **Todos**

### Entidades & Tablas

**Conceptual:**
- Comment (comentario)
- Mention (mención @user)
- ActivityFeed (feed de eventos públicos)

**Database:**
```sql
comments (id, activo_id, parent_id, reference_id, reference_type, comment_text, created_at, created_by)
mentions (id, comment_id, user_id, mentioned_at)
activity_feed (id, activo_id, event_id, activity_type, summary, created_at, actor_id)
```

### Event Types Produced
- `COMMENT_ADDED`
- `MENTION_CREATED`
- `ACTIVITY_VIEWED`

### Event Types Consumed
- **All** (para generar feed)

### UI Routes
- `/activos/:id/feed`
- `/activos/:id/comentarios`

### Boundaries
- No maneja notificaciones push (futuro)
- Solo feed y comentarios

### Offline Behavior
- Comentarios offline (sync después)
- Feed cache últimos 30 días

### Dashboard Projections/KPIs
- Actividad reciente
- Comentarios sin leer

---

## 12. 📊 MÓDULO DASHBOARD - Proyecciones & Health Score

### Propósito
Dashboard ejecutivo, KPIs, health score del activo, proyecciones desde eventos.

### Usuarios Primarios
- **Owner** (vista ejecutiva)
- **Manager** (seguimiento)

### Entidades & Tablas

**Conceptual:**
- DashboardWidget (configuración)
- Projection (vista materializada)
- HealthScore (score del activo)

**Database:**
```sql
dashboard_widgets (id, user_id, widget_type, config, position, created_at)
health_scores (id, activo_id, score, factors, calculated_at)

-- Materialized views or projection tables
mv_activo_summary (activo_id, total_work_orders, open_work_orders, total_expenses, budget_usage, last_activity)
```

### Event Types Produced
- `DASHBOARD_CONFIGURED`
- `HEALTH_SCORE_CALCULATED`

### Event Types Consumed
- **All** (para proyecciones)

### UI Routes
- `/activos/:id/dashboard`
- `/dashboard` (vista global)

### Boundaries
- Solo visualización y agregaciones
- No modifica datos de dominio

### Offline Behavior
- Cache de métricas pre-calculadas
- Recalcula parcialmente offline

### Dashboard Projections/KPIs
- Health Score
- Budget vs Spent
- Timeline vs Real
- Open Issues Count
- Recent Activity

---

## 13. ⚙️ MÓDULO CONFIG/ADMIN - Catálogos & Settings

### Propósito
Configuración de catálogos (cost codes, categorías), roles, plantillas, settings.

### Usuarios Primarios
- **Admin**
- **Office** (algunos catálogos)

### Entidades & Tablas

**Conceptual:**
- CostCode (código de costo)
- Category (categorías)
- Role (roles y permisos)
- Template (plantillas)

**Database:**
```sql
cost_codes (id, org_id, code, description, parent_id, status, created_at)
categories (id, org_id, category_type, name, description, created_at)
roles (id, org_id, role_name, permissions, created_at)
templates (id, org_id, template_type, name, schema, created_at)
```

### Event Types Produced
- `COST_CODE_CREATED`
- `CATEGORY_CREATED`
- `ROLE_UPDATED`
- `TEMPLATE_CREATED`

### Event Types Consumed
- None

### UI Routes
- `/config`
- `/config/cost-codes`
- `/config/roles`
- `/config/templates`

### Boundaries
- No maneja datos de activos
- Solo configuración base

### Offline Behavior
- Cache completo de catálogos
- Solo lectura offline

### Dashboard Projections/KPIs
- N/A (módulo de configuración)

---

## 14. 🔌 MÓDULO INTEGRACIONES (Futuro)

### Propósito
Email, ERP export, webhooks, API externa.

### Usuarios Primarios
- **Admin** (configurar)

### Boundaries
- Define contratos de integración
- No implementa lógica de negocio interna

### Event Types Produced
- `INTEGRATION_CONFIGURED`
- `EXPORT_REQUESTED`

### Event Types Consumed
- **Selected** (para export)

### UI Routes
- `/config/integraciones`

### Offline Behavior
- Queue de exports offline

---

## 15. 📈 MÓDULO ANALYTICS & HEALTH SCORE (PRO)

### Propósito
Análisis avanzado, reglas de health score, alertas, machine learning.

### Usuarios Primarios
- **Owner** (insights)
- **Admin** (configurar reglas)

### Entidades & Tablas

**Conceptual:**
- HealthRule (regla de health)
- Alert (alerta)
- AnalyticsQuery (query guardado)

**Database:**
```sql
health_rules (id, org_id, rule_name, rule_logic, weight, created_at)
alerts (id, activo_id, alert_type, severity, message, triggered_at, resolved_at)
```

### Event Types Produced
- `ALERT_TRIGGERED`
- `HEALTH_RULE_CHANGED`

### Event Types Consumed
- **All** (para análisis)

### UI Routes
- `/activos/:id/analytics`
- `/config/health-rules`

### Offline Behavior
- Cache de reglas
- Evalúa localmente cuando sea posible

### Dashboard Projections/KPIs
- Alertas activas
- Trends vs industry

---

## 🎯 Resumen de Dependencias entre Módulos

```mermaid
graph LR
    CORE[CORE: Activos & Membership]
    AUTH[AUTH]
    CONSTRUCCION[Construcción]
    CALIDAD[Calidad]
    MANTENIMIENTO[Mantenimiento]
    FINANZAS[Finanzas]
    COMPRAS[Compras]
    INVENTARIO[Inventario]
    PERSONAL[Personal]
    DOCS[Documentos]
    COMUNICACION[Comunicación]
    DASHBOARD[Dashboard]
    CONFIG[Config/Admin]
    
    CORE --> CONSTRUCCION
    CORE --> CALIDAD
    CORE --> MANTENIMIENTO
    CORE --> FINANZAS
    CORE --> COMPRAS
    CORE --> INVENTARIO
    CORE --> PERSONAL
    
    AUTH --> CORE
    
    DOCS --> FINANZAS
    DOCS --> CALIDAD
    DOCS --> MANTENIMIENTO
    
    COMPRAS --> INVENTARIO
    
    COMUNICACION --> CORE
    
    DASHBOARD --> CORE
    DASHBOARD --> CONSTRUCCION
    DASHBOARD --> CALIDAD
    DASHBOARD --> MANTENIMIENTO
    DASHBOARD --> FINANZAS
    
    CONFIG --> CORE
```

## 📝 Notas Arquitectónicas

### Event Sourcing & SSOT
- Todos los módulos producen eventos inmutables
- UI renderiza desde proyecciones, no desde tablas de dominio
- Conflictos resueltos por `occurred_at` + `server_sequence`

### RLS Multi-Tenant
- Todas las tablas filtran por `org_id` + membership
- `client_members` para acceso a workspace
- `activo_members` para acceso a activo específico

### Offline-First Critical Paths
1. Construcción: bitácora + fotos
2. Mantenimiento: work orders + evidencia
3. Personal: asistencia
4. Finanzas: gastos + recibos
5. Calidad: checklists + evidencia

Estos 5 módulos DEBEN funcionar 100% offline.
