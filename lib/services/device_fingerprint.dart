import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DeviceFingerprint {
  static const _fingerprintKey = 'device_fingerprint';

  static Future<String> generateFingerprint() async {
    final prefs = await SharedPreferences.getInstance();
    String? savedFingerprint = prefs.getString(_fingerprintKey);

    if (savedFingerprint != null) {
      return savedFingerprint;
    }

    try {
      final DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
      final PackageInfo packageInfo = await PackageInfo.fromPlatform();

      Map<String, dynamic> deviceData;

      if (Platform.isAndroid) {
        final AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;

        deviceData = {
          'androidId': androidInfo.id,
          'model': androidInfo.model,
          'brand': androidInfo.brand,
          'device': androidInfo.device,
          'hardware': androidInfo.hardware,
        };
      } else if (Platform.isIOS) {
        final IosDeviceInfo iosInfo = await deviceInfo.iosInfo;
        deviceData = {
          'identifierForVendor': iosInfo.identifierForVendor,
          'model': iosInfo.model,
          'name': iosInfo.name,
          'systemName': iosInfo.systemName,
          'systemVersion': iosInfo.systemVersion,
        };
      } else {
        deviceData = {};
      }

      // Ajouter des informations sur l'application
      deviceData['appName'] = packageInfo.appName;
      deviceData['packageName'] = packageInfo.packageName;

      // Hash
      final jsonString = jsonEncode(deviceData);
      final fingerprint = _hashString(jsonString);

      await prefs.setString(_fingerprintKey, fingerprint);
      return fingerprint;

    } catch (e) {
      final fallback = _generateFallbackId();
      await prefs.setString(_fingerprintKey, fallback);
      return fallback;
    }
  }

  static String _hashString(String input) {
    final bytes = utf8.encode(input);
    const prime = 16777619;
    var hash = 2166136261;

    for (var byte in bytes) {
      hash ^= byte;
      hash *= prime;
    }

    return hash.toRadixString(16).substring(0, 12);
  }

  static String _generateFallbackId() {
    final timestamp = DateTime.now().millisecondsSinceEpoch.toRadixString(16);
    final random = (Random().nextDouble() * 1000000).toInt().toRadixString(16);
    return (timestamp + random).substring(0, 12);
  }
}