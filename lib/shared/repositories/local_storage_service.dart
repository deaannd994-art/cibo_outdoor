import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Layanan penyimpanan lokal berbasis SharedPreferences agar seluruh perubahan
/// (keranjang, pesanan, verifikasi admin, CRUD barang, dan sesi login) persisten.
class LocalStorageService {
  LocalStorageService(this._prefs);

  final SharedPreferences _prefs;

  static const String keyAppState = 'cibo_outdoor_state_v1';

  Map<String, dynamic>? loadStateJson() {
    final raw = _prefs.getString(keyAppState);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {
      return null;
    }
    return null;
  }

  Future<void> saveStateJson(Map<String, dynamic> json) async {
    await _prefs.setString(keyAppState, jsonEncode(json));
  }

  Future<void> clearAll() async {
    await _prefs.remove(keyAppState);
  }
}
