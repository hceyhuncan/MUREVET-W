#!/usr/bin/env bash
# Murevet: Google Cloud Shell'den murevet-dev'e yükleme.
# Cloud Shell proje sahibinin oturumuyla çalışır; anahtar dosyası veya giriş kodu gerekmez.
# Kullanım: bash scripts/cloudshell-deploy.sh [kurallar|fonksiyonlar|panel|hepsi]
set -euo pipefail
PROJECT=murevet-dev
WHAT=${1:-hepsi}
ROOT=$(cd "$(dirname "$0")/.." && pwd)
FT="npx -y firebase-tools@14"

kurallar() {
  cd "$ROOT/firebase"
  $FT deploy --only firestore:rules,firestore:indexes,storage --project $PROJECT --non-interactive
}

fonksiyonlar() {
  cd "$ROOT/firebase/functions"
  npm ci --no-audit --no-fund
  npm run build
  cd "$ROOT/firebase"
  $FT deploy --only functions --project $PROJECT --non-interactive --force
}

panel() {
  if [ ! -x "$HOME/flutter/bin/flutter" ]; then
    git clone --depth 1 -b 3.50.1 https://github.com/flutter/flutter.git "$HOME/flutter"
  fi
  export PATH="$HOME/flutter/bin:$PATH"
  cd "$ROOT/app"
  flutter --disable-analytics >/dev/null 2>&1 || true
  flutter pub get
  flutter build web -t lib/main_admin.dart --release
  cd "$ROOT/firebase"
  $FT deploy --only hosting:admin --project $PROJECT --non-interactive
}

case "$WHAT" in
  kurallar) kurallar ;;
  fonksiyonlar) fonksiyonlar ;;
  panel) panel ;;
  hepsi) kurallar; fonksiyonlar; panel ;;
  *) echo "Bilinmeyen: $WHAT"; exit 1 ;;
esac
echo "TAMAM: $WHAT"
