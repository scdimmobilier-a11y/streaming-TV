import 'package:flutter/material.dart';
import '../core/channel.dart';
import '../core/repository.dart';
import '../widgets/channel_tile.dart';
import 'player_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _repo = ChannelRepository();
  final _search = TextEditingController();
  List<Channel> _all = [];
  Set<String> _fav = {};
  String _group = 'Toutes';
  String _source = Sources.all;
  String _sourceLabel = 'Monde';
  bool _loading = true;
  String? _error;
  int _tab = 0;

  static const _countries = {
    'Monde': null, 'Côte d\'Ivoire': 'ci', 'France': 'fr', 'Sénégal': 'sn',
    'Cameroun': 'cm', 'Belgique': 'be', 'Canada': 'ca', 'Maroc': 'ma',
    'USA': 'us', 'Royaume-Uni': 'uk', 'Nigeria': 'ng',
  };

  @override
  void initState() {
    super.initState();
    _load();
    _search.addListener(() => setState(() {}));
  }

  Future<void> _load({bool force = false}) async {
    setState(() { _loading = true; _error = null; });
    try {
      final list = await _repo.load(_source, force: force);
      final fav = await _repo.favorites();
      if (!mounted) return;
      setState(() { _all = list; _fav = fav; _group = 'Toutes'; });
    } catch (e) {
      if (mounted) setState(() => _error = 'Impossible de charger le catalogue.\n$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<String> get _groups {
    final g = _all.map((c) => c.group).toSet().toList()..sort();
    return ['Toutes', ...g];
  }

  List<Channel> get _visible {
    final q = _search.text.trim().toLowerCase();
    return _all.where((c) {
      if (_tab == 1 && !_fav.contains(c.id)) return false;
      if (_group != 'Toutes' && c.group != _group) return false;
      return q.isEmpty || c.name.toLowerCase().contains(q);
    }).toList();
  }

  void _toggleFav(Channel c) {
    setState(() => _fav.contains(c.id) ? _fav.remove(c.id) : _fav.add(c.id));
    _repo.saveFavorites(_fav);
  }

  void _open(List<Channel> list, int index) => Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => PlayerScreen(playlist: list, index: index)));

  @override
  Widget build(BuildContext context) {
    final items = _visible;
    return Scaffold(
      appBar: AppBar(
        title: const Text('StreamTV', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.public),
            tooltip: 'Pays',
            onSelected: (label) {
              final code = _countries[label];
              _sourceLabel = label;
              _source = code == null ? Sources.all : Sources.country(code);
              _load();
            },
            itemBuilder: (_) => _countries.keys
                .map((k) => CheckedPopupMenuItem(value: k, checked: k == _sourceLabel, child: Text(k)))
                .toList(),
          ),
          IconButton(icon: const Icon(Icons.refresh), onPressed: () => _load(force: true)),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(112),
          child: Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
              child: TextField(
                controller: _search,
                decoration: InputDecoration(
                  hintText: 'Rechercher une chaîne…',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _search.text.isEmpty ? null
                      : IconButton(icon: const Icon(Icons.clear), onPressed: _search.clear),
                  filled: true, isDense: true,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(28), borderSide: BorderSide.none),
                ),
              ),
            ),
            SizedBox(
              height: 48,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                children: _groups.map((g) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(label: Text(g), selected: g == _group,
                      onSelected: (_) => setState(() => _group = g)),
                )).toList(),
              ),
            ),
          ]),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(_error!, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    FilledButton(onPressed: () => _load(force: true), child: const Text('Réessayer')),
                  ])))
              : items.isEmpty
                  ? Center(child: Text(_tab == 1 ? 'Aucun favori' : 'Aucune chaîne trouvée'))
                  : RefreshIndicator(
                      onRefresh: () => _load(force: true),
                      child: ListView.builder(
                        itemCount: items.length,
                        itemExtent: 72,
                        itemBuilder: (_, i) => ChannelTile(
                          channel: items[i], favorite: _fav.contains(items[i].id),
                          onTap: () => _open(items, i), onFavorite: () => _toggleFav(items[i])),
                      ),
                    ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.live_tv), label: 'Chaînes (${_all.length})'),
          NavigationDestination(icon: const Icon(Icons.star), label: 'Favoris (${_fav.length})'),
        ],
      ),
    );
  }
}
