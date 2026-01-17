# ConstrusyncPro - NEXT STEPS CHECKLIST

After reviewing the implementation plan and generated artifacts, execute these steps in order to build the ConstrusyncPro multiplatform application.

## ✅ Phase 1: Project Setup (Day 1)

### Step 1.1: Verify Flutter Environment
```bash
# Verify Flutter installation
flutter doctor -v

# Expected: All checks should pass for at least one platform

# Enable all platforms
flutter config --enable-web
flutter config --enable-windows-desktop
flutter config --enable-macos-desktop

# Verify platforms are enabled
flutter devices
```

### Step 1.2: Initialize Project Structure
```bash
# Navigate to project directory
cd /Users/arq.salazar/BSALAZAR_SYNC/AntiGravity/Consrtusync

# Create platform folders if needed
flutter create --platforms=ios,android,web,macos,windows .

# Verify directory structure matches docs/03_PROJECT_STRUCTURE.md
```

### Step 1.3: Install Dependencies
```bash
# Follow exact commands in docs/04_DEPENDENCIES_SETUP.md

# Core dependencies
flutter pub add drift drift_flutter sqlite3_flutter_libs sqlite3_web
flutter pub add --dev drift_dev build_runner
flutter pub add supabase_flutter
flutter pub add flutter_bloc equatable
flutter pub add freezed_annotation json_annotation
flutter pub add --dev freezed json_serializable
flutter pub add uuid crypto connectivity_plus path_provider path
flutter pub add go_router get_it injectable
flutter pub add --dev injectable_generator
flutter pub add cached_network_image image_picker file_picker intl

# Get dependencies
flutter pub get
```

### Step 1.4: Verify Generated Files Exist
The following files have been created and should exist:
- `lib/core/database/connection/connection.dart`
- `lib/core/database/connection/native.dart`
- `lib/core/database/connection/web.dart`
- `lib/core/database/drift_database.dart`
- `lib/domain/enums/core_enums.dart`
- `lib/domain/events/payloads.dart`
- `lib/domain/events/app_event.dart`

---

## ✅ Phase 2: Code Generation (Day 1)

### Step 2.1: Run Build Runner
```bash
# Generate Drift, Freezed, and JSON serialization code
flutter pub run build_runner build --delete-conflicting-outputs

# This will generate:
# - lib/core/database/drift_database.g.dart
# - lib/domain/events/payloads.freezed.dart
# - lib/domain/events/payloads.g.dart
# - lib/domain/events/app_event.freezed.dart
# - lib/domain/events/app_event.g.dart
```

### Step 2.2: Verify Build Success
```bash
# Run analyzer
flutter analyze

# Fix any issues reported
```

### Step 2.3: Test Platform Builds
```bash
# Test Android build
flutter build apk --debug

# Test iOS build (on macOS)
flutter build ios --debug --no-codesign

# Test Web build
flutter build web --debug

# Test macOS build (on macOS)
flutter build macos --debug

# Each should complete without errors
```

---

## ✅ Phase 3: Supabase Backend Setup (Day 2)

### Step 3.1: Create Supabase Project
1. Go to [https://supabase.com](https://supabase.com)
2. Create new project
3. Note down:
   - Project URL
   - Anon/Public Key
   - Service Role Key (for admin operations)

### Step 3.2: Run Database Migrations
```bash
# Copy SQL from docs/02_CORE_DB_CONTRACT_V1.sql

# In Supabase Dashboard:
# 1. Go to SQL Editor
# 2. Create new query
# 3. Paste entire SQL file
# 4. Execute

# Verify tables created:
# - organizations
# - clients
# - activos
# - activo_links
# - client_members
# - activo_members
# - feed_events
# - files
# - work_orders
# - checklists
# - expenses
# - invoices
# - etc.
```

### Step 3.3: Test RLS Policies
1. Create a test user via Supabase Auth
2. Insert test organization
3. Insert test client
4. Add user to client_members
5. Query activos - should see only those in user's scope

### Step 3.4: Test Core RPCs
```sql
-- Test publish_event RPC
SELECT publish_event(
  uuid_generate_v4(),  -- event_id
  uuid_generate_v4(),  -- aggregate_id
  'ACTIVO_CREATED',    -- event_type
  1,                   -- schema_version
  NOW(),               -- occurred_at
  auth.uid(),          -- actor_id
  null,                -- device_id
  '{"name": "Test Activo", "activo_type": "OBRA"}'::jsonb,  -- payload
  '<your-org-id>',     -- org_id
  null                 -- activo_id
);

-- Should return event record JSON
```

---

## ✅ Phase 4: Configure Flutter App (Day 2-3)

### Step 4.1: Add Supabase Config
Create `lib/core/config/supabase_config.dart`:
```dart
class SupabaseConfig {
  static const String url = '<YOUR_SUPABASE_URL>';
  static const String anonKey = '<YOUR_ANON_KEY>';
}
```

### Step 4.2: Initialize Supabase in main.dart
```dart
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'core/config/supabase_config.dart';
import 'core/database/drift_database.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Supabase
  await Supabase.initialize(
    url: SupabaseConfig.url,
    anonKey: SupabaseConfig.anonKey,
  );
  
  // Initialize local database
  final db = AppDatabase();
  
  runApp(const MyApp());
}
```

### Step 4.3: Test Database Connection
Add test code to verify:
- Native database connection works on mobile/desktop
- Web database connection works in browser
- Tables are created on first run
- Indexes are created

---

## ✅ Phase 5: Implement Core Repositories (Day 3-4)

### Step 5.1: Create Result Type
`lib/core/result/result.dart`:
```dart
sealed class Result<T> {
  const Result();
  
  bool get isSuccess => this is Success<T>;
  bool get isFailure => this is Failure<T>;
  
  T? get data => switch (this) {
    Success(data: final d) => d,
    Failure() => null,
  };
  
  String? get error => switch (this) {
    Success() => null,
    Failure(error: final e) => e,
  };
}

final class Success<T> extends Result<T> {
  final T data;
  const Success(this.data);
}

final class Failure<T> extends Result<T> {
  final String error;
  const Failure(this.error);
}
```

### Step 5.2: Implement SyncRepository
Follow skeleton in `docs/implementation_plan.md` to create:
- `lib/domain/repositories/sync_repository.dart` (interface)
- `lib/data/repositories/sync_repository_impl.dart` (implementation)

### Step 5.3: Implement EventOutboxManager
Create `lib/data/local/outbox/event_outbox_manager.dart`:
- `addEvent(AppEvent event)` - inserts into outbox
- `getPendingEvents()` - queries PENDING events
- `markSynced(eventId)` - updates to SYNCED
- `markFailed(eventId, error)` - updates to FAILED

### Step 5.4: Create Supabase RPC Caller
Create `lib/data/remote/rpc_callers/event_rpc.dart`:
- `publishEvent(AppEvent)` - calls Supabase `publish_event` RPC
- `fetchEventsSince(lastSeq)` - fetches server events

---

## ✅ Phase 6: Implement Auth Module (Day 4-5)

### Step 6.1: Create AuthBloc
- `lib/features/auth/presentation/bloc/auth_bloc.dart`
- Events: `AuthCheckRequested`, `AuthLoginRequested`, `AuthLogoutRequested`
- States: `AuthInitial`, `Authenticated`, `Unauthenticated`, `AuthLoading`, `AuthError`

### Step 6.2: Create Login Page
- `lib/features/auth/presentation/pages/login_page.dart`
- Email/password fields
- Login button
- Error handling

### Step 6.3: Test Auth Flow
1. Build app
2. Show login screen if not authenticated
3. Login with test user
4. Navigate to home after successful login

---

## ✅ Phase 7: Implement Core Module (Day 5-7)

### Step 7.1: Create Activo Entities
- `lib/domain/entities/activo.dart`
- `lib/domain/entities/workspace.dart`

### Step 7.2: Create Activo Repository
- Interface in `lib/domain/repositories/activo_repository.dart`
- Implementation in `lib/data/repositories/activo_repository_impl.dart`

### Step 7.3: Create Activo BLoC
- `lib/features/activos/presentation/bloc/activo_bloc.dart`
- Load activos, create activo, update activo

### Step 7.4: Create Activo UI
- Activo list page
- Activo detail page
- Create activo form

---

## ✅ Phase 8: Implement Sync Engine (Day 7-10)

### Step 8.1: Create Background Sync Service
- Interface: `lib/core/platform/interfaces/background_sync_service.dart`
- Native implementation using WorkManager or similar
- Web implementation using Service Workers or periodic timers

### Step 8.2: Implement Push Sync
- Poll outbox for PENDING events
- Upload any required files first (receipts, evidence)
- Call RPC to publish event
- Mark as SYNCED or FAILED

### Step 8.3: Implement Pull Sync
- Fetch events since last_server_sequence
- Apply to local projections (update Activos, WorkOrders tables)
- Update sync_state

### Step 8.4: Handle Conflicts
- Dedupe events by event_id
- Order by occurred_at + server_sequence
- Unknown events stored but not applied

### Step 8.5: Test Offline Scenarios
1. Create activo offline
2. Verify in local outbox
3. Go online
4. Verify sync completes
5. Verify event appears in Supabase feed_events table

---

## ✅ Phase 9: Implement Work Orders Module (Day 10-12)

Following same pattern as Activos:
1. Define WorkOrder entity
2. Create repository (interface + impl)
3. Create BLoC
4. Create UI (list, detail, create)
5. Implement close_work_order_with_evidence flow
6. Test offline creation + sync

---

## ✅ Phase 10: Implement Finanzas Module (Day 12-15)

Follow spec in `docs/modules/FINANZAS_MODULE.md`:
1. Create Expense/Invoice/Payment entities
2. Create repositories
3. Create BLoCs
4. Create UI screens
5. **CRITICAL**: Implement evidence validation
   - Cannot mark as PAID without evidenceFileId
   - Show error if missing
6. Test expense creation offline with receipt photo
7. Test payment marking with evidence

---

## ✅ Phase 11: Implement Remaining Modules (Day 15-30)

In priority order:
1. **Calidad** (Checklists) - Day 15-17
2. **Compras** (Purchase Orders) - Day 18-20
3. **Inventario** - Day 21-23
4. **Personal** (Timesheets) - Day 24-26
5. **Documentos** - Day 27-28
6. **Dashboard** - Day 29-30

---

## ✅ Phase 12: UI/UX Polish (Day 30-35)

### Step 12.1: Implement Adaptive Scaffold
- NavigationRail for desktop/web
- BottomNavigationBar for mobile
- Responsive layouts

### Step 12.2: Create Design System
- `lib/ui/theme/app_colors.dart`
- `lib/ui/theme/app_typography.dart`
- Dark mode support

### Step 12.3: Add Loading States
- Shimmer placeholders
- Pull-to-refresh
- Empty states

---

## ✅ Phase 13: Testing (Day 35-40)

### Unit Tests
```bash
# Test domain logic
flutter test test/unit/domain/
```

### Integration Tests
```bash
# Test sync engine
flutter test test/integration/sync/
```

### Widget Tests
```bash
# Test UI components
flutter test test/widget/
```

### Platform Tests
```bash
# Test on actual devices
flutter run -d <device-id>
```

---

## ✅ Phase 14: Deployment (Day 40-45)

### iOS
1. Configure signing in Xcode
2. Build release: `flutter build ipa`
3. Upload to TestFlight

### Android
1. Configure signing keys
2. Build release: `flutter build appbundle`
3. Upload to Google Play Console

### Web
1. Build: `flutter build web --release`
2. Deploy to hosting (Vercel, Netlify, Firebase Hosting)

### Desktop
1. macOS: `flutter build macos --release`
2. Windows: `flutter build windows --release`
3. Package as installers

---

## 🚨 Critical Checkpoints

### Checkpoint 1 (End of Day 1)
- [ ] All dependencies installed
- [ ] Code generation successful
- [ ] Builds pass on all target platforms
- [ ] No analyzer errors

### Checkpoint 2 (End of Day 2)
- [ ] Supabase project created
- [ ] Database schema deployed
- [ ] RLS policies tested
- [ ] RPCs tested
- [ ] App connects to Supabase

### Checkpoint 3 (End of Day 7)
- [ ] Auth working
- [ ] Activos CRUD implemented
- [ ] Basic sync engine working
- [ ] Can create activo offline and sync

### Checkpoint 4 (End of Day 15)
- [ ] Work Orders module complete
- [ ] Finanzas module complete
- [ ] Evidence upload working
- [ ] Offline-first proven on field device

### Checkpoint 5 (End of Day 30)
- [ ] All 15 modules implemented
- [ ] Dashboard showing KPIs
- [ ] Full offline-first flow tested

### Checkpoint 6 (End of Day 40)
- [ ] All tests passing
- [ ] No critical bugs
- [ ] Performance acceptable (large DB tested)

### Checkpoint 7 (End of Day 45)
- [ ] Deployed to all platforms
- [ ] Beta users onboarded
- [ ] Feedback collected

---

## 📚 Documentation References

While implementing, refer to these docs:
- `docs/01_MASTER_MODULE_MAP.md` - Module boundaries
- `docs/02_CORE_DB_CONTRACT_V1.sql` - Database schema
- `docs/03_PROJECT_STRUCTURE.md` - Directory layout
- `docs/04_DEPENDENCIES_SETUP.md` - Dependency commands
- `docs/modules/FINANZAS_MODULE.md` - Example module spec

---

## 🛠️ Troubleshooting

### "dart:io not found" error on Web
- Verify conditional exports in `lib/core/database/connection/connection.dart`
- Ensure no `dart:io` imports in shared code

### Build runner conflicts
```bash
flutter pub run build_runner clean
flutter pub run build_runner build --delete-conflicting-outputs
```

### Supabase RLS denies access
- Verify user is in client_members or activo_members
- Check RLS policies with `EXPLAIN`
- Use service_role key for debugging (never in production)

### Large database slow on mobile
- Verify WAL mode enabled
- Check indexes exist
- Use `VACUUM` periodically
- Consider archiving old data

---

## ✅ Definition of Done

The project is complete when:
1. ✅ All 15 modules implemented
2. ✅ Offline-first works on all 5 platforms
3. ✅ Evidence validation enforced
4. ✅ RLS policies tested and secure
5. ✅ All critical tests passing
6. ✅ Deployed to production
7. ✅ 10GB+ local database tested and performant
8. ✅ Can work 100% offline for 7 days then sync
9. ✅ UI responsive on mobile, tablet, desktop
10. ✅ No data loss in worst-case scenarios

---

## 📞 Support

If you encounter blockers:
1. Check troubleshooting section
2. Review implementation_plan.md
3. Consult module specs in docs/modules/
4. Verify against test cases

**Remember**: The architecture is designed for offline-first. Always test without network before testing with network.
