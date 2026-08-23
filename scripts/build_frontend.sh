#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT/apps/portfolio"

flutter pub get
flutter build web -t lib/main_public.dart \
  --base-href=/site/ \
  --dart-define=API_BASE_URL=http://localhost:8000 \
  --output=build/public

flutter build web -t lib/main_admin.dart \
  --base-href=/admin-ui/ \
  --dart-define=ADMIN_APP=true \
  --dart-define=API_BASE_URL=http://localhost:8000 \
  --output=build/admin

echo ""
echo "Done. Start backend only, then open:"
echo "  Portfolio: http://localhost:8000/site/"
echo "  Admin:     http://localhost:8000/admin-ui/"
