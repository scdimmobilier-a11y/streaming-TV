import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'channel.dart';
import 'm3u_parser.dart';

/// Sources officielles iptv-org (https://github.com/iptv-org/iptv).
class Sources {
  static const all = 'https://iptv-org.github.io/iptv/index.m3u';
  static String country(String code) =>
      'https://iptv-org.github.io/iptv/countries/${code.toLowerCase()}.m3u';
  static String language(String code) =>
      'https://iptv-org.github.io/iptv/languages/$code.m3u';
}

class ChannelRepository {
  static const _cacheKey = 'cache_v1_';
  static const _cacheTsKey = 'cache_ts_v1_';
  static const _favKey = 'favorites_v1';
  static const _ttl = Duration(hours: 12);

  Future<List<Channel>> load(String url, {bool force = false}) async {
    final prefs = await SharedPreferences.getInstance();
    final ts = prefs.getInt('$_cacheTsKey$url') ?? 0;
    final cached = prefs.getString('$_cacheKey$url');
    final fresh = DateTime.now().millisecondsSinceEpoch - ts < _ttl.inMilliseconds;

    if (!force && cached != null && fresh) {
      return compute(M3uParser.parse, cached);
    }
    try {
      final res = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 30));
      if (res.statusCode != 200) throw Exception('HTTP ${res.statusCode}');
      final body = res.body;
      await prefs.setString('$_cacheKey$url', body);
      await prefs.setInt('$_cacheTsKey$url', DateTime.now().millisecondsSinceEpoch);
      return compute(M3uParser.parse, body);
    } catch (e) {
      if (cached != null) return compute(M3uParser.parse, cached); // mode hors-ligne
      rethrow;
    }
  }

  Future<Set<String>> favorites() async =>
      ((await SharedPreferences.getInstance()).getStringList(_favKey) ?? []).toSet();

  Future<void> saveFavorites(Set<String> ids) async =>
      (await SharedPreferences.getInstance()).setStringList(_favKey, ids.toList());
}
