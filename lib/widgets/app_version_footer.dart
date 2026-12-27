import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

class AppVersionFooter extends StatelessWidget {
  const AppVersionFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FutureBuilder<PackageInfo>(
            future: PackageInfo.fromPlatform(),
            builder: (context, snapshot) {
              final info = snapshot.data;
              final versionText = info == null
                  ? 'BukuBiruKu'
                  : 'BukuBiruKu v${info.version} (${int.parse(info.buildNumber) % 1000})';

              return Text(
                versionText,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: muted,
                  fontWeight: FontWeight.w600,
                ),
              );
            },
          ),
          const SizedBox(height: 4),
          Text(
            'Built by shamhasan',
            style: theme.textTheme.labelSmall?.copyWith(
              color: muted.withOpacity(0.75),
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }
}
