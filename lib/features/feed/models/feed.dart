import 'package:bunpod/bunpod.dart';

/// One loaded feed, already grouped by date.
class Feed {
  Feed(
    this.episodes, {
    List<Episode> arrived = const [],
  }) : groups = FeedDateGroup.group(episodes),
       arrivals = {
         for (final (int i, Episode episode) in arrived.indexed)
           if (episode.id case final String id) id: i,
       };

  final List<Episode> episodes;
  final List<FeedDateGroup> groups;

  /// Episodes new since the cached copy, by the order they arrive in.
  final Map<String, int> arrivals;

  /// The same feed with its arrivals already shown.
  Feed get settled => arrivals.isEmpty ? this : Feed(episodes);
}

class FeedDateGroup {
  const FeedDateGroup({
    required this.id,
    required this.episodes,
  });

  final String id;
  final List<Episode> episodes;

  String localizedLabel(AppLocalizations l10n) =>
      LocalizedFormat.bucketLabel(id, l10n);

  static List<FeedDateGroup> group(List<Episode> episodes) {
    final Map<String, List<Episode>> groups = {};

    for (final Episode episode in episodes) {
      (groups[episode.bucket] ??= []).add(episode);
    }

    return [
      for (final MapEntry(key: id, value: group) in groups.entries)
        FeedDateGroup(id: id, episodes: group),
    ];
  }
}
