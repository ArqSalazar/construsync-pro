# Supabase Setup Guide

This guide will help you configure Supabase for all three environments (dev, staging, prod).

---

## 📋 Prerequisites

1. Account on [supabase.com](https://supabase.com)
2. Flutter project initialized (✅ done)
3. Text editor for environment files

---

## 🚀 Step-by-Step Setup

### Step 1: Create Supabase Projects

You need **3 separate projects** for proper environment isolation:

```
1. Development  → construsync-dev
2. Staging      → construsync-staging  
3. Production   → construsync-prod
```

**Why 3 projects?**
- Independent data isolation
- Safe testing without affecting production
- Separate billing/usage tracking
- Different RLS policies during development

### Step 2: Create Each Project

For **EACH** environment:

1. Go to [supabase.com/dashboard](https://app.supabase.com)
2. Click "New Project"
3. Fill in:
   - **Organization:** Select or create your org
   - **Name:** `ConstrusyncPro Dev` (or Staging/Prod)
   - **Database Password:** Generate strong password (save in password manager)
   - **Region:** Choose closest to your users (e.g., `us-west-1`, `eu-west-1`)
   - **Pricing Plan:** Free tier for dev/staging, Pro for production

4. Click "Create new project"
5. Wait 2-3 minutes for provisioning

### Step 3: Get Project Credentials

For **EACH** project, navigate to:

**Settings** > **API** > **Project API keys**

You'll see:

```
Project URL: https://xxxxxxxxxxxxx.supabase.co
anon public: eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
service_role: eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

⚠️ **IMPORTANT:** 
- `anon public` → Safe for client apps (has RLS restrictions)
- `service_role` → NEVER expose to clients (bypasses RLS)

### Step 4: Configure Environment Files

Create `.env` files in project root:

#### `.env.dev` (Development)
```bash
SUPABASE_URL=https://your-dev-project.supabase.co
SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3M...
```

#### `.env.staging` (Staging)
```bash
SUPABASE_URL=https://your-staging-project.supabase.co
SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3M...
```

#### `.env.prod` (Production)
```bash
SUPABASE_URL=https://your-prod-project.supabase.co
SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3M...
```

⚠️ **Add to `.gitignore`:**
```gitignore
# Environment files with secrets
.env*
!.env.example
```

### Step 5: Update AppConfig

Edit `lib/core/config/app_config.dart`:

```dart
factory AppConfig.development() {
  return AppConfig(
    environment: 'dev',
    appName: 'ConstrusyncPro DEV',
    supabaseUrl: const String.fromEnvironment(
      'SUPABASE_URL',
      defaultValue: 'https://your-dev-project.supabase.co',
    ),
    supabaseAnonKey: const String.fromEnvironment(
      'SUPABASE_ANON_KEY',
      defaultValue: 'your-dev-anon-key-here',
    ),
    debugMode: true,
  );
}

// Similar for staging() and production()
```

### Step 6: Run with Environment

```bash
# Load environment variables and run
flutter run -d chrome \
  --dart-define=FLAVOR=dev \
  --dart-define=SUPABASE_URL=https://your-dev.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=eyJ...

# Or use scripts (recommended)
./scripts/run-dev.sh
./scripts/run-staging.sh
./scripts/run-prod.sh
```

---

## 🔐 Security Best Practices

### ✅ DO:
- Store credentials in `.env` files (NEVER commit)
- Use `anon` key for client apps
- Enable RLS on all tables
- Rotate keys periodically
- Use separate projects per environment

### ❌ DON'T:
- Commit `.env` files to git
- Use `service_role` key in client apps
- Share production credentials
- Use same project for dev & prod
- Hardcode keys in source code

---

## 📱 Running the App

### Development
```bash
# Using script
./scripts/run-dev.sh chrome

# Or manually
flutter run -d chrome --dart-define=FLAVOR=dev \
  --dart-define=SUPABASE_URL=$SUPABASE_DEV_URL \
  --dart-define=SUPABASE_ANON_KEY=$SUPABASE_DEV_KEY
```

### Staging
```bash
./scripts/run-staging.sh chrome
```

### Production
```bash
./scripts/run-prod.sh chrome
```

---

## 🧪 Verify Configuration

### Test Supabase Connection

```dart
// In main.dart, after Supabase.initialize()
final response = await Supabase.instance.client
  .from('_test')
  .select()
  .limit(1);

print('Supabase connected: ${response != null}');
```

### Check Environment

```dart
void main() {
  final config = AppConfig.fromEnvironment();
  
  print('Environment: ${config.environment}');
  print('Supabase URL: ${config.supabaseUrl}');
  print('Key (first 20 chars): ${config.supabaseAnonKey.substring(0, 20)}...');
  
  assert(config.supabaseUrl.contains('supabase.co'), 'Invalid Supabase URL');
  assert(config.supabaseAnonKey.startsWith('eyJ'), 'Invalid JWT key');
}
```

---

## 📊 Environment Comparison

| Feature | Dev | Staging | Prod |
|---------|-----|---------|------|
| **Data** | Test/Mock | Realistic | Real Users |
| **RLS** | Relaxed | Strict | Strict |
| **Logs** | Verbose | Normal | Errors Only |
| **Billing** | Free Tier | Free/Pro | Pro |
| **Backups** | None | Daily | Hourly |
| **SSL** | Yes | Yes | Yes |

---

## 🔧 Troubleshooting

### "Invalid API key"
- Verify key starts with `eyJ`
- Check project URL matches key
- Ensure using `anon` not `service_role`

### "Table does not exist"
- Run migrations (Phase 2)
- Check project selected
- Verify RLS policies allow access

### "Connection refused"
- Check internet connection
- Verify URL format: `https://xxx.supabase.co`
- Check project is not paused (free tier)

---

## ✅ Checklist

Before proceeding to Phase 2:

- [ ] 3 Supabase projects created (dev/staging/prod)
- [ ] Credentials saved in `.env` files
- [ ] `.env*` added to `.gitignore`
- [ ] AppConfig updated with real URLs
- [ ] Test connection successful
- [ ] Scripts created for easy running

---

## 📚 Next Steps

Once Supabase is configured:

1. **Phase 2.1:** Deploy database schema (`docs/02_CORE_DB_CONTRACT_V1.sql`)
2. **Phase 2.2:** Implement `server_seq` ⚠️ CRITICAL
3. **Phase 2.3:** Configure RLS policies
4. **Phase 2.4:** Set up Storage buckets
5. **Phase 2.5:** Deploy RPC functions

---

## 🆘 Need Help?

- [Supabase Docs](https://supabase.com/docs)
- [Flutter Supabase Guide](https://supabase.com/docs/guides/getting-started/quickstarts/flutter)
- [Environment Variables in Flutter](https://dart.dev/guides/environment-declarations)
