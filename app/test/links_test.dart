import 'package:flutter_test/flutter_test.dart';
import 'package:murevet/config/links.dart';

void main() {
  test('yasal sayfa adresleri Hosting altındaki /yasal klasörünü gösterir', () {
    expect(legalUri('privacy').toString(), 'https://murevet-dev.web.app/yasal/gizlilik.html');
    expect(legalUri('terms').path, '/yasal/kosullar.html');
    expect(legalUri('kvkk').path, '/yasal/kvkk.html');
    expect(legalUri('delete').path, '/yasal/hesap-silme.html');
  });

  test('davet bağlantısı kodu sorgu parametresi olarak taşır', () {
    final u = inviteUri('ABCD234');
    expect(u.path, '/katil.html');
    expect(u.queryParameters['kod'], 'ABCD234');
  });
}
