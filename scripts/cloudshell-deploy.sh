#!/usr/bin/env bash
# Murevet: Google Cloud Shell'den murevet-dev'e yükleme.
# Cloud Shell proje sahibinin oturumuyla çalışır; anahtar dosyası veya giriş kodu gerekmez.
# Kullanım: bash scripts/cloudshell-deploy.sh [kurallar|fonksiyonlar|panel|onizleme|hepsi]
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
  rm -rf "$ROOT/firebase/web-build" && cp -r "$ROOT/app/build/web" "$ROOT/firebase/web-build"
  statik
  cd "$ROOT/firebase"
  $FT deploy --only hosting:admin --project $PROJECT --non-interactive
}

# Yasal sayfalar (/yasal/*.html) ve davet sayfası (/katil.html) panelle aynı siteye eklenir.
statik() {
  mkdir -p "$ROOT/firebase/web-build/yasal"
  cp "$ROOT"/firebase/yasal/*.html "$ROOT/firebase/web-build/yasal/"
  cp "$ROOT"/firebase/statik/* "$ROOT/firebase/web-build/"
}

# Misafir uygulamasının tarayıcı önizlemesi: geçici (14 gün) bir Hosting önizleme kanalına yüklenir.
onizleme() {
  export PATH="$HOME/flutter/bin:$PATH"
  cd "$ROOT/app"
  flutter pub get
  flutter build web -t lib/main.dart --release
  rm -rf "$ROOT/firebase/web-build" && cp -r "$ROOT/app/build/web" "$ROOT/firebase/web-build"
  statik
  cd "$ROOT/firebase"
  $FT hosting:channel:deploy onizleme --only admin --expires 14d --project $PROJECT --non-interactive
}

case "$WHAT" in
  kurallar) kurallar ;;
  fonksiyonlar) fonksiyonlar ;;
  panel) panel ;;
  onizleme) onizleme ;;
  hepsi) kurallar; fonksiyonlar; panel ;;
  *) echo "Bilinmeyen: $WHAT"; exit 1 ;;
esac
echo "TAMAM: $WHAT"
