import 'dart:convert';
import 'dart:io';

import 'package:package_info_plus/package_info_plus.dart';

class AppUpdateInfo {
  final String version;
  final int buildNumber;
  final String landingUrl;
  final List<String> changelog;
  final bool hasUpdate;

  const AppUpdateInfo({
    required this.version,
    required this.buildNumber,
    required this.landingUrl,
    required this.changelog,
    required this.hasUpdate,
  });
}

class VersionCheckService {
  static const String versionUrl =
      'https://shamhasan.github.io/bukubiruku/version.json';
  static const String landingPageUrl =
      'https://shamhasan.github.io/bukubiruku/';

  Future<AppUpdateInfo?> checkForUpdate() async {
    HttpClient? client;
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final localBuild = (int.tryParse(packageInfo.buildNumber) ?? 0) % 1000;

      client = HttpClient()..connectionTimeout = const Duration(seconds: 6);
      final request = await client.getUrl(Uri.parse(versionUrl));
      final response = await request.close().timeout(
        const Duration(seconds: 6),
      );

      if (response.statusCode != 200) return null;

      final body = await response.transform(utf8.decoder).join();
      final data = jsonDecode(body) as Map<String, dynamic>;

      final remoteVersion = (data['version'] ?? '').toString();
      final remoteBuild = (data['buildNumber'] as num?)?.toInt() ?? 0;
      final landingUrl = (data['landingUrl'] ?? landingPageUrl).toString();
      final changelog = (data['changelog'] as List<dynamic>? ?? [])
          .map((e) => e.toString())
          .toList();

      final hasUpdate =
          remoteBuild > localBuild ||
          _isNewerVersion(remoteVersion, packageInfo.version);

      return AppUpdateInfo(
        version: remoteVersion,
        buildNumber: remoteBuild,
        landingUrl: landingUrl,
        changelog: changelog,
        hasUpdate: hasUpdate,
      );
    } catch (_) {
      return null;
    } finally {
      client?.close(force: true);
    }
  }

  bool _isNewerVersion(String remote, String local) {
    final r = remote.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    final l = local.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    for (var i = 0; i < 3; i++) {
      final rv = i < r.length ? r[i] : 0;
      final lv = i < l.length ? l[i] : 0;
      if (rv > lv) return true;
      if (rv < lv) return false;
    }
    return false;
  }
}
