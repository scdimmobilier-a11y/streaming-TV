import 'channel.dart';

/// Parseur M3U/EXTINF tolérant, compatible avec les playlists iptv-org.
class M3uParser {
  static final _attr = RegExp(r'([\w-]+)="([^"]*)"');

  static List<Channel> parse(String content) {
    final out = <Channel>[];
    final seen = <String>{};
    Map<String, String> attrs = {};
    String? name;
    String? ua, ref;

    for (final raw in content.split('\n')) {
      final line = raw.trim();
      if (line.isEmpty) continue;
      if (line.startsWith('#EXTINF')) {
        attrs = {for (final m in _attr.allMatches(line)) m.group(1)!: m.group(2)!};
        final comma = line.lastIndexOf(',');
        name = comma >= 0 ? line.substring(comma + 1).trim() : null;
        ua = attrs['http-user-agent'];
        ref = attrs['http-referrer'];
      } else if (line.startsWith('#EXTVLCOPT:http-user-agent=')) {
        ua = line.split('=').skip(1).join('=');
      } else if (line.startsWith('#EXTVLCOPT:http-referrer=')) {
        ref = line.split('=').skip(1).join('=');
      } else if (!line.startsWith('#') && name != null) {
        if (seen.add(line)) {
          final group = (attrs['group-title'] ?? '').split(';').first.trim();
          out.add(Channel(
            id: attrs['tvg-id']?.isNotEmpty == true ? attrs['tvg-id']! : line,
            name: name,
            url: line,
            logo: attrs['tvg-logo'] ?? '',
            group: group.isEmpty ? 'Undefined' : group,
            userAgent: ua,
            referrer: ref,
          ));
        }
        name = null; ua = null; ref = null; attrs = {};
      }
    }
    return out;
  }
}
