/// Uygulamanın dışarıya açtığı adresler.
/// Yasal sayfalar ve davet sayfası yönetim paneliyle aynı Firebase Hosting sitesinde yayınlanır
/// (`firebase/yasal/`, `scripts/cloudshell-deploy.sh panel`).
/// VARSAYIM: Üretim projesi açılınca (murevet-prod) ve alan adı alınınca bu adres değişecek.
const webBase = String.fromEnvironment('WEB_BASE', defaultValue: 'https://murevet-dev.web.app');

Uri legalUri(String key) {
  const files = {'privacy': 'gizlilik', 'terms': 'kosullar', 'kvkk': 'kvkk', 'delete': 'hesap-silme'};
  return Uri.parse('$webBase/yasal/${files[key] ?? 'index'}.html');
}

/// Davet bağlantısı: QR kodlarında ve mesajlarda paylaşılır. Telefonda Murevet yüklüyse
/// uygulama `murevet://app/join?code=...` ile açılır, değilse Google Play'e yönlendirir.
Uri inviteUri(String code) => Uri.parse('$webBase/katil.html?kod=${Uri.encodeQueryComponent(code)}');
