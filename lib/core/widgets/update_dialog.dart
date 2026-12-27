import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/services/version_check_service.dart';

Future<void> showUpdateDialog(BuildContext context, AppUpdateInfo info) async {
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text('Update Tersedia · v${info.version}'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Versi terbaru BukuBiruKu sudah tersedia.'),
          if (info.changelog.isNotEmpty) ...[
            const SizedBox(height: 12),
            ...info.changelog.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text('• $item'),
              ),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Nanti'),
        ),
        FilledButton(
          onPressed: () async {
            Navigator.pop(ctx);
            final uri = Uri.parse(info.landingUrl);
            await launchUrl(uri, mode: LaunchMode.externalApplication);
          },
          child: const Text('Buka Landing Page'),
        ),
      ],
    ),
  );
}
