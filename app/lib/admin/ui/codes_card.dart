import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../config/links.dart';
import '../admin_models.dart';
import 'common.dart';

/// Sahip ve davetli kodları. Sahip kodu sadece düğün sahiplerine ofiste teslim edilir.
class CodesView extends StatelessWidget {
  const CodesView({super.key, required this.codes, this.onRotateGuest});
  final InviteCodes codes;
  final VoidCallback? onRotateGuest;

  Widget _row(BuildContext context, String label, String? code, String hint, String key, {Widget? extra}) {
    return ListTile(
      title: Text(label),
      subtitle: Text(hint),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SelectableText(
            code ?? '-',
            key: Key(key),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(fontFamily: 'monospace', letterSpacing: 2),
          ),
          IconButton(
            tooltip: 'Kopyala',
            icon: const Icon(Icons.copy),
            onPressed: code == null
                ? null
                : () async {
                    await Clipboard.setData(ClipboardData(text: code));
                    if (context.mounted) toast(context, '$label kopyalandı.');
                  },
          ),
          ?extra,
        ],
      ),
    );
  }

  Widget _invite(BuildContext context, String code) {
    final link = inviteUri(code).toString();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Wrap(
        spacing: 24,
        runSpacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(8),
            child: QrImageView(key: const Key('guest-qr'), data: link, size: 160),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Davet bağlantısı ve QR', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                const Text('Davetiyeye basın veya mesajla paylaşın. Telefonda Murevet yüklüyse kod otomatik dolar, '
                    'değilse Google Play açılır. QR görselini kaydetmek için sağ tıklayın veya ekran görüntüsü alın.'),
                const SizedBox(height: 8),
                SelectableText(link, key: const Key('guest-link')),
                TextButton.icon(
                  icon: const Icon(Icons.copy),
                  label: const Text('Bağlantıyı kopyala'),
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: link));
                    if (context.mounted) toast(context, 'Davet bağlantısı kopyalandı.');
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final guest = codes.guestCode;
    return Column(
      children: [
        _row(context, 'Çift kodu', codes.ownerCode, 'Sadece gelin ve damada verin (en fazla 2 kişi). Bu kodla girenler düğünü yönetir.', 'owner-code'),
        _row(
          context,
          'Davetli kodu',
          codes.guestCode,
          'Davetiye ve masalarda paylaşın. Bu kodla giren herkes doğrudan düğüne katılır.',
          'guest-code',
          extra: onRotateGuest == null
              ? null
              : IconButton(
                  key: const Key('rotate-guest'),
                  tooltip: 'Yeni davetli kodu',
                  icon: const Icon(Icons.refresh),
                  onPressed: onRotateGuest,
                ),
        ),
        if (guest != null) _invite(context, guest),
      ],
    );
  }
}
