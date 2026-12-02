import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../config/links.dart';
import '../../../l10n/gen/app_localizations.dart';

/// Yasal metin bağlantıları (Firebase Hosting'deki taslak sayfalar, Kapı 3'te hukukçu onayı).
class LegalLinks extends StatelessWidget {
  const LegalLinks({super.key, this.onOpen});

  /// Testlerde bağlantı açmak yerine anahtar döndürmek için.
  final void Function(String key)? onOpen;

  Future<void> _open(String key) async {
    if (onOpen != null) return onOpen!(key);
    await launchUrl(legalUri(key), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Wrap(
      alignment: WrapAlignment.center,
      children: [
        TextButton(onPressed: () => _open('privacy'), child: Text(l.privacyPolicy)),
        TextButton(onPressed: () => _open('terms'), child: Text(l.terms)),
        TextButton(onPressed: () => _open('kvkk'), child: Text(l.kvkkNotice)),
      ],
    );
  }
}
