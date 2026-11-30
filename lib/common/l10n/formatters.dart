import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'localization.dart';

abstract final class LocalizedFormat {
  static Future<void> initialize() => initializeDateFormatting();

  static String duration(Duration duration, AppLocalizations l10n) {
    final h = duration.inHours;
    final m = duration.inMinutes.remainder(60);
    if (h > 0) return m > 0 ? l10n.hoursMinutes(h, m) : l10n.hours(h);
    if (m > 0) return l10n.minutes(m);
    return l10n.seconds(duration.inSeconds);
  }

  /// UTC calendar dates avoid daylight-saving days of 23 or 25 hours.
  static String bucket(DateTime? publishedAt, {DateTime? now}) {
    final today = now ?? DateTime.now();
    final date = publishedAt?.toLocal() ?? today;
    final days = DateTime.utc(
      today.year,
      today.month,
      today.day,
    ).difference(DateTime.utc(date.year, date.month, date.day)).inDays;
    if (days <= 0) return 'today';
    if (days == 1) return 'yesterday';
    return '${date.year}-${date.month.toString().padLeft(2, '0')}';
  }

  static String bucketLabel(
    String bucket,
    AppLocalizations l10n, {
    DateTime? now,
  }) {
    if (bucket == 'today') return l10n.today;
    if (bucket == 'yesterday') return l10n.yesterday;
    final date = DateTime.parse('$bucket-01');
    return date.year == (now ?? DateTime.now()).year
        ? DateFormat.MMMM(l10n.localeName).format(date)
        : DateFormat.yMMMM(l10n.localeName).format(date);
  }

  static String date(
    DateTime? publishedAt,
    AppLocalizations l10n, {
    DateTime? now,
  }) {
    final today = now ?? DateTime.now();
    final date = publishedAt?.toLocal() ?? today;
    return date.year == today.year
        ? DateFormat.MMMd(l10n.localeName).format(date)
        : DateFormat.yMMMd(l10n.localeName).format(date);
  }
}

extension DurationLocalization on Duration {
  String localizedLabel(BuildContext context) =>
      LocalizedFormat.duration(this, context.l10n);
}
