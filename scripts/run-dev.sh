#!/bin/bash

# ConstrusyncPro - Development Runner
# Loads development environment and runs app

set -e

FLAVOR="dev"
PLATFORM="${1:-chrome}"

echo "🚀 Running ConstrusyncPro in DEVELOPMENT mode"
echo "📱 Platform: $PLATFORM"
echo ""

# Load environment variables from .env.dev if exists
if [ -f ".env.dev" ]; then
    echo "📋 Loading .env.dev..."
    export $(cat .env.dev | grep -v '^#' | xargs)
else
    echo "⚠️  .env.dev not found - using placeholders"
    echo "   Create .env.dev from .env.dev.example"
fi

# Verify credentials are set
if [ -z "$SUPABASE_URL" ]; then
    echo "❌ ERROR: SUPABASE_URL not set"
    echo "   Please create .env.dev from .env.dev.example"
    exit 1
fi

echo "✅ Supabase URL: $SUPABASE_URL"
echo "✅ Anon Key: ${SUPABASE_ANON_KEY:0:20}..."
echo ""

# Run Flutter with environment variables
flutter run -d "$PLATFORM" \
    --dart-define=FLAVOR="$FLAVOR" \
    --dart-define=SUPABASE_URL="$SUPABASE_URL" \
    --dart-define=SUPABASE_ANON_KEY="$SUPABASE_ANON_KEY"
