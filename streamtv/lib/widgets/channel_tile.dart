import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../core/channel.dart';

class ChannelTile extends StatelessWidget {
  final Channel channel;
  final bool favorite;
  final VoidCallback onTap;
  final VoidCallback onFavorite;
  const ChannelTile({super.key, required this.channel, required this.favorite,
      required this.onTap, required this.onFavorite});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: SizedBox(
        width: 56, height: 40,
        child: channel.logo.isEmpty
            ? const Icon(Icons.live_tv)
            : CachedNetworkImage(
                imageUrl: channel.logo, fit: BoxFit.contain,
                memCacheWidth: 160,
                errorWidget: (_, __, ___) => const Icon(Icons.live_tv),
                placeholder: (_, __) => const SizedBox.shrink()),
      ),
      title: Text(channel.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(channel.group, maxLines: 1),
      trailing: IconButton(
        icon: Icon(favorite ? Icons.star : Icons.star_border,
            color: favorite ? Colors.amber : null),
        onPressed: onFavorite,
      ),
    );
  }
}
