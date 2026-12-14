import 'package:flutter/services.dart';

/// Indique si une clé Google Maps a été fournie au moment de la compilation
/// (`MAPS_API_KEY` dans `android/local.properties`).
abstract final class MapsConfig {
  static const _channel = MethodChannel('buswatch/config');

  static Future<bool> hasKey() async {
    try {
      return await _channel.invokeMethod<bool>('hasMapsKey') ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false; // tests et plateformes non Android
    }
  }
}
