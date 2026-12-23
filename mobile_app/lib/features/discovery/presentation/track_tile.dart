import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/theme/sawt_colors.dart';
import '../domain/models.dart';

class TrackTile extends StatelessWidget {
  const TrackTile({super.key, required this.track});

  final Track track;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: const CircleAvatar(
        backgroundColor: SawtColors.charcoal,
        child: Icon(Icons.graphic_eq, color: SawtColors.gold),
      ),
      title: Text(track.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(track.artistName, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: IconButton(
        icon: const Icon(Icons.person_outline),
        onPressed: () => context.push(AppRoutes.singerPath(track.singerId)),
      ),
      onTap: () => context.push(AppRoutes.trackPath(track.id)),
    );
  }
}
