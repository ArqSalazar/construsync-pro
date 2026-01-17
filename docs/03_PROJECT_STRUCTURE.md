# ConstrusyncPro - Directory Structure

```
construsync_pro/
├── android/                          # Android platform-specific
├── ios/                              # iOS platform-specific
├── macos/                            # macOS platform-specific
├── windows/                          # Windows platform-specific
├── web/                              # Web platform-specific
│   └── sqlite3.wasm                  # SQLite WASM binary
├── lib/
│   ├── core/
│   │   ├── database/
│   │   │   ├── connection/
│   │   │   │   ├── connection.dart   # Conditional export
│   │   │   │   ├── native.dart       # FFI SQLite (iOS/Android/macOS/Windows)
│   │   │   │   └── web.dart          # WASM SQLite (Web)
│   │   │   ├── drift_database.dart   # Main database definition
│   │   │   └── drift_database.g.dart # Generated
│   │   ├── errors/
│   │   │   ├── exceptions.dart
│   │   │   └── failures.dart
│   │   ├── platform/
│   │   │   ├── interfaces/
│   │   │   │   ├── file_system_service.dart
│   │   │   │   ├── camera_service.dart
│   │   │   │   ├── file_picker_service.dart
│   │   │   │   └── background_sync_service.dart
│   │   │   └── implementations/
│   │   │       ├── native/           # Native implementations
│   │   │       └── web/              # Web implementations
│   │   ├── result/
│   │   │   └── result.dart           # Result<T> type
│   │   ├── usecases/
│   │   │   └── usecase.dart          # Base UseCase interface
│   │   └── utils/
│   │       ├── device_info.dart
│   │       └── constants.dart
│   ├── data/
│   │   ├── local/
│   │   │   ├── daos/
│   │   │   │   ├── activo_dao.dart
│   │   │   │   ├── work_order_dao.dart
│   │   │   │   └── event_outbox_dao.dart
│   │   │   ├── entities/
│   │   │   │   ├── activo_entity.dart
│   │   │   │   ├── work_order_entity.dart
│   │   │   │   └── event_outbox_entity.dart
│   │   │   └── outbox/
│   │   │       └── event_outbox_manager.dart
│   │   ├── remote/
│   │   │   ├── supabase_client.dart
│   │   │   ├── dtos/
│   │   │   │   ├── activo_dto.dart
│   │   │   │   ├── work_order_dto.dart
│   │   │   │   └── event_dto.dart
│   │   │   └── rpc_callers/
│   │   │       ├── event_rpc.dart
│   │   │       ├── activo_rpc.dart
│   │   │       └── work_order_rpc.dart
│   │   └── repositories/
│   │       ├── activo_repository_impl.dart
│   │       ├── work_order_repository_impl.dart
│   │       ├── sync_repository_impl.dart
│   │       └── file_repository_impl.dart
│   ├── domain/
│   │   ├── entities/
│   │   │   ├── activo.dart
│   │   │   ├── work_order.dart
│   │   │   ├── checklist.dart
│   │   │   ├── expense.dart
│   │   │   ├── invoice.dart
│   │   │   ├── purchase_order.dart
│   │   │   ├── timesheet.dart
│   │   │   ├── file_entity.dart
│   │   │   └── user.dart
│   │   ├── enums/
│   │   │   └── core_enums.dart       # All enums (EventType, SyncStatus, etc.)
│   │   ├── events/
│   │   │   ├── app_event.dart        # Freezed union
│   │   │   ├── app_event.freezed.dart # Generated
│   │   │   ├── app_event.g.dart       # Generated
│   │   │   └── payloads.dart         # Event payloads
│   │   ├── repositories/
│   │   │   ├── activo_repository.dart
│   │   │   ├── work_order_repository.dart
│   │   │   ├── sync_repository.dart
│   │   │   ├── checklist_repository.dart
│   │   │   ├── finance_repository.dart
│   │   │   ├── purchase_repository.dart
│   │   │   ├── inventory_repository.dart
│   │   │   ├── personnel_repository.dart
│   │   │   └── file_repository.dart
│   │   ├── usecases/
│   │   │   ├── activos/
│   │   │   │   ├── create_activo.dart
│   │   │   │   ├── get_activos.dart
│   │   │   │   └── link_activos.dart
│   │   │   ├── work_orders/
│   │   │   │   ├── create_work_order.dart
│   │   │   │   ├── close_work_order.dart
│   │   │   │   └── get_work_orders.dart
│   │   │   ├── sync/
│   │   │   │   ├── push_events.dart
│   │   │   │   └── pull_events.dart
│   │   │   └── ...
│   │   └── value_objects/
│   │       ├── currency.dart
│   │       ├── money.dart
│   │       ├── gps_location.dart
│   │       └── file_hash.dart
│   ├── features/
│   │   ├── auth/
│   │   │   ├── presentation/
│   │   │   │   ├── bloc/
│   │   │   │   │   ├── auth_bloc.dart
│   │   │   │   │   ├── auth_event.dart
│   │   │   │   │   └── auth_state.dart
│   │   │   │   └── pages/
│   │   │   │       └── login_page.dart
│   │   │   ├── domain/              # Feature-specific domain if needed
│   │   │   └── data/
│   │   ├── activos/
│   │   │   ├── presentation/
│   │   │   │   ├── bloc/
│   │   │   │   │   ├── activo_list_bloc.dart
│   │   │   │   │   ├── activo_detail_bloc.dart
│   │   │   │   │   └── ...
│   │   │   │   ├── pages/
│   │   │   │   │   ├── activo_list_page.dart
│   │   │   │   │   ├── activo_detail_page.dart
│   │   │   │   │   └── create_activo_page.dart
│   │   │   │   └── widgets/
│   │   │   │       ├── activo_card.dart
│   │   │   │       └── activo_header.dart
│   │   │   ├── domain/
│   │   │   └── data/
│   │   ├── construccion/
│   │   │   ├── presentation/
│   │   │   │   ├── bloc/
│   │   │   │   │   ├── daily_log_bloc.dart
│   │   │   │   │   ├── progress_bloc.dart
│   │   │   │   │   └── incident_bloc.dart
│   │   │   │   ├── pages/
│   │   │   │   │   ├── construccion_page.dart
│   │   │   │   │   ├── daily_log_page.dart
│   │   │   │   │   └── incidents_page.dart
│   │   │   │   └── widgets/
│   │   │   ├── domain/
│   │   │   └── data/
│   │   ├── calidad/
│   │   │   ├── presentation/
│   │   │   │   ├── bloc/
│   │   │   │   │   ├── checklist_bloc.dart
│   │   │   │   │   └── inspection_bloc.dart
│   │   │   │   ├── pages/
│   │   │   │   │   ├── checklists_page.dart
│   │   │   │   │   └── checklist_detail_page.dart
│   │   │   │   └── widgets/
│   │   │   ├── domain/
│   │   │   └── data/
│   │   ├── mantenimiento/
│   │   │   ├── presentation/
│   │   │   │   ├── bloc/
│   │   │   │   │   └── work_order_bloc.dart
│   │   │   │   ├── pages/
│   │   │   │   │   ├── work_orders_page.dart
│   │   │   │   │   └── work_order_detail_page.dart
│   │   │   │   └── widgets/
│   │   │   ├── domain/
│   │   │   └── data/
│   │   ├── finanzas/
│   │   │   ├── presentation/
│   │   │   │   ├── bloc/
│   │   │   │   │   ├── expense_bloc.dart
│   │   │   │   │   ├── invoice_bloc.dart
│   │   │   │   │   └── budget_bloc.dart
│   │   │   │   ├── pages/
│   │   │   │   │   ├── finanzas_page.dart
│   │   │   │   │   ├── expenses_page.dart
│   │   │   │   │   └── budget_page.dart
│   │   │   │   └── widgets/
│   │   │   ├── domain/
│   │   │   └── data/
│   │   ├── compras/
│   │   │   ├── presentation/
│   │   │   ├── domain/
│   │   │   └── data/
│   │   ├── inventario/
│   │   │   ├── presentation/
│   │   │   ├── domain/
│   │   │   └── data/
│   │   ├── personal/
│   │   │   ├── presentation/
│   │   │   ├── domain/
│   │   │   └── data/
│   │   ├── documentos/
│   │   │   ├── presentation/
│   │   │   ├── domain/
│   │   │   └── data/
│   │   ├── comunicacion/
│   │   │   ├── presentation/
│   │   │   ├── domain/
│   │   │   └── data/
│   │   └── dashboard/
│   │       ├── presentation/
│   │       │   ├── bloc/
│   │       │   │   └── dashboard_bloc.dart
│   │       │   ├── pages/
│   │       │   │   └── dashboard_page.dart
│   │       │   └── widgets/
│   │       │       ├── kpi_card.dart
│   │       │       ├── health_score_widget.dart
│   │       │       └── activity_timeline.dart
│   │       ├── domain/
│   │       └── data/
│   ├── ui/
│   │   ├── shared/
│   │   │   ├── adaptive_scaffold.dart
│   │   │   ├── adaptive_layout.dart
│   │   │   ├── widgets/
│   │   │   │   ├── loading_indicator.dart
│   │   │   │   ├── error_view.dart
│   │   │   │   ├── empty_state.dart
│   │   │   │   ├── file_preview.dart
│   │   │   │   └── evidence_capture.dart
│   │   │   └── extensions/
│   │   │       ├── context_extensions.dart
│   │   │       └── date_extensions.dart
│   │   └── theme/
│   │       ├── app_theme.dart
│   │       ├── app_colors.dart
│   │       ├── app_typography.dart
│   │       └── app_dimensions.dart
│   ├── app/
│   │   ├── router/
│   │   │   ├── app_router.dart
│   │   │   ├── route_guards.dart
│   │   │   └── routes.dart
│   │   ├── guards/
│   │   │   ├── auth_guard.dart
│   │   │   ├── workspace_guard.dart
│   │   │   └── permission_guard.dart
│   │   └── di/
│   │       ├── injection.dart       # Dependency injection setup
│   │       └── injection.config.dart # Generated
│   └── main.dart
├── docs/
│   ├── 01_MASTER_MODULE_MAP.md
│   ├── 02_CORE_DB_CONTRACT_V1.sql
│   ├── 03_ARCHITECTURE_OVERVIEW.md
│   ├── 04_EVENT_SYSTEM_SPEC.md
│   ├── 05_SYNC_ENGINE_SPEC.md
│   ├── 06_MULTIPLATFORM_GUIDE.md
│   └── modules/
│       ├── CORE_MODULE.md
│       ├── AUTH_MODULE.md
│       ├── CONSTRUCCION_MODULE.md
│       ├── CALIDAD_MODULE.md
│       ├── MANTENIMIENTO_MODULE.md
│       ├── FINANZAS_MODULE.md
│       ├── COMPRAS_MODULE.md
│       ├── INVENTARIO_MODULE.md
│       ├── PERSONAL_MODULE.md
│       ├── DOCUMENTOS_MODULE.md
│       ├── COMUNICACION_MODULE.md
│       ├── DASHBOARD_MODULE.md
│       └── CONFIG_MODULE.md
├── test/
│   ├── unit/
│   │   ├── domain/
│   │   ├── data/
│   │   └── events/
│   ├── integration/
│   │   ├── sync/
│   │   └── database/
│   └── widget/
├── pubspec.yaml
├── analysis_options.yaml
└── README.md
```

## Key Directory Principles

### 1. **Clean Architecture Layers**
- `domain/` - Pure Dart, no Flutter dependencies
- `data/` - Implementation of repositories, local & remote sources
- `presentation/` - UI, BLoC, pages, widgets

### 2. **Platform Abstraction**
- `core/platform/interfaces/` - Abstract interfaces
- `core/platform/implementations/native/` - iOS/Android/macOS/Windows impl
- `core/platform/implementations/web/` - Web impl
- Use conditional exports to avoid importing `dart:io` in web builds

### 3. **Feature Modules**
Each feature (construccion, calidad, finanzas, etc.) follows the same structure:
```
feature_name/
├── presentation/   # BLoC + UI
├── domain/         # Local entities/usecases (if needed)
└── data/           # Local repositories (if needed)
```

Shared domain logic lives in `lib/domain/`.

### 4. **Event System**
- All events defined in `lib/domain/events/`
- Freezed unions for type safety
- Event outbox in `lib/data/local/outbox/`

### 5. **Dependencies**
- Use `get_it` or `injectable` for dependency injection
- Register all repositories, use cases, and BLoCs in `lib/app/di/`

### 6. **Testing**
- Unit tests for domain logic
- Integration tests for sync engine
- Widget tests for UI components
- Platform-specific tests for database connections
