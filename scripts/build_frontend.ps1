# Build Flutter web apps for serving from FastAPI (optional single-port setup)
$ErrorActionPreference = "Stop"
$Root = Split-Path -Parent $PSScriptRoot
Set-Location "$Root\apps\portfolio"

flutter pub get
flutter build web -t lib/main_public.dart `
  --base-href=/site/ `
  --dart-define=API_BASE_URL=http://localhost:8000 `
  --output=build/public

flutter build web -t lib/main_admin.dart `
  --base-href=/admin-ui/ `
  --dart-define=ADMIN_APP=true `
  --dart-define=API_BASE_URL=http://localhost:8000 `
  --output=build/admin

Write-Host ""
Write-Host "Done. Start backend only, then open:"
Write-Host "  Portfolio: http://localhost:8000/site/"
Write-Host "  Admin:     http://localhost:8000/admin-ui/"
