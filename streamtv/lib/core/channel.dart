class Channel {
  final String id;
  final String name;
  final String url;
  final String logo;
  final String group;
  final String? userAgent;
  final String? referrer;

  const Channel({
    required this.id,
    required this.name,
    required this.url,
    this.logo = '',
    this.group = 'Undefined',
    this.userAgent,
    this.referrer,
  });

  Map<String, String> get headers => {
        if (userAgent != null && userAgent!.isNotEmpty) 'User-Agent': userAgent!,
        if (referrer != null && referrer!.isNotEmpty) 'Referer': referrer!,
      };
}
