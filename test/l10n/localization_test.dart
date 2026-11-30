import 'dart:convert';
import 'dart:io';

import 'package:bunpod/common/l10n/formatters.dart';
import 'package:bunpod/common/l10n/localization.dart';
import 'package:bunpod/features/feed/models/episode.dart';
import 'package:bunpod/features/feed/models/feed.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final en = lookupAppLocalizations(AppLocalization.english);
  final zh = lookupAppLocalizations(AppLocalization.chinese);

  setUpAll(LocalizedFormat.initialize);
  tearDown(() => AppLocalization.language = AppLanguage.system);

  test(
    'matches script before region and respects ordered system preferences',
    () {
      Locale resolve(List<Locale> locales) =>
          AppLocalization.resolve(locales, AppLocalizations.supportedLocales);
      expect(resolve([const Locale('zh', 'CN')]), AppLocalization.chinese);
      expect(resolve([const Locale('zh', 'SG')]), AppLocalization.chinese);
      expect(resolve([const Locale('zh')]), AppLocalization.chinese);
      expect(
        resolve([
          const Locale.fromSubtags(
            languageCode: 'zh',
            scriptCode: 'Hans',
            countryCode: 'TW',
          ),
        ]),
        AppLocalization.chinese,
      );
      for (final region in ['TW', 'HK', 'MO']) {
        expect(resolve([Locale('zh', region)]), AppLocalization.english);
      }
      expect(
        resolve([
          const Locale.fromSubtags(
            languageCode: 'zh',
            scriptCode: 'Hant',
            countryCode: 'CN',
          ),
        ]),
        AppLocalization.english,
      );
      expect(
        resolve([const Locale('fr'), const Locale('zh', 'CN')]),
        AppLocalization.chinese,
      );
      expect(
        resolve([const Locale('en'), const Locale('zh', 'CN')]),
        AppLocalization.english,
      );
      expect(resolve([const Locale('fr')]), AppLocalization.english);
    },
  );

  test(
    'saves selection, restores it on launch and handles invalid preferences',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await AppLocalization.initialize();
      final cubit = LocaleCubit(prefs);
      expect(cubit.state, AppLanguage.system);
      await cubit.setLanguage(AppLanguage.zhHans);
      expect(AppLocalization.current.library, '资料库');
      expect(prefs!.getString(AppLocalization.preferenceKey), 'zhHans');
      await AppLocalization.initialize();
      final restored = LocaleCubit(prefs);
      expect(restored.state, AppLanguage.zhHans);
      await restored.setLanguage(AppLanguage.system);
      expect(AppLocalization.localeFor(restored.state), isNull);
      await prefs.setString(AppLocalization.preferenceKey, 'unsupported');
      await AppLocalization.initialize();
      expect(AppLocalization.language, AppLanguage.system);
      await cubit.close();
      await restored.close();
    },
  );

  test('selection still works if persistent storage is unavailable', () async {
    AppLocalization.language = AppLanguage.system;
    final cubit = LocaleCubit(null);
    await cubit.setLanguage(AppLanguage.en);
    expect(cubit.state, AppLanguage.en);
    expect(AppLocalization.localeFor(cubit.state), AppLocalization.english);
    await cubit.close();
  });

  test('formats plural counts and compact durations in each language', () {
    expect(en.followShows(0), 'Pick a show to continue');
    expect(en.followShows(1), 'Follow 1 show');
    expect(en.followShows(3), 'Follow 3 shows');
    expect(zh.followShows(3), '订阅 3 档节目');
    expect(zh.showsMovedIn(2), '已导入 2 档节目');
    expect(en.showsMovedIn(1), '1 show moved in');
    expect(zh.showsExported(0), contains('0 档节目'));
    for (final (duration, english, chinese) in [
      (Duration.zero, '0s', '0秒'),
      (const Duration(seconds: 12), '12s', '12秒'),
      (const Duration(minutes: 34), '34m', '34分钟'),
      (const Duration(hours: 2), '2h', '2小时'),
      (const Duration(hours: 2, minutes: 25), '2h 25m', '2小时25分钟'),
    ]) {
      expect(LocalizedFormat.duration(duration, en), english);
      expect(LocalizedFormat.duration(duration, zh), chinese);
    }
  });

  test(
    'groups by calendar day and formats month/year separately from identity',
    () {
      final now = DateTime(2026, 1, 2, 15);
      expect(LocalizedFormat.bucket(null, now: now), 'today');
      expect(
        LocalizedFormat.bucket(DateTime(2026, 1, 1, 23), now: now),
        'yesterday',
      );
      expect(
        LocalizedFormat.bucket(DateTime(2025, 12, 31), now: now),
        '2025-12',
      );
      // Calendar-day boundaries remain correct on a daylight-saving transition.
      expect(
        LocalizedFormat.bucket(
          DateTime(2026, 3, 8, 23),
          now: DateTime(2026, 3, 9, 1),
        ),
        'yesterday',
      );
      expect(LocalizedFormat.bucketLabel('today', zh), '今天');
      expect(
        LocalizedFormat.bucketLabel('2025-12', en, now: now),
        'December 2025',
      );
      expect(LocalizedFormat.bucketLabel('2025-12', zh, now: now), '2025年12月');
      expect(LocalizedFormat.date(DateTime(2026, 1, 2), zh, now: now), '1月2日');
      expect(
        LocalizedFormat.date(DateTime(2025, 12, 31), en, now: now),
        'Dec 31, 2025',
      );
      final feed = Feed([Episode(id: 'one', publishedAt: DateTime.now())]);
      expect(feed.groups.single.id, 'today');
      expect(feed.groups.single.localizedLabel(en), 'Today');
      expect(feed.groups.single.localizedLabel(zh), '今天');
      expect(feed.groups.single.id, 'today');
    },
  );

  test('Chinese resource covers every English message and placeholder', () {
    Map<String, dynamic> read(String locale) =>
        jsonDecode(File('lib/l10n/app_$locale.arb').readAsStringSync())
            as Map<String, dynamic>;
    final english = read('en');
    final chinese = read('zh');
    final keys = english.keys.where((key) => !key.startsWith('@')).toSet();
    expect(chinese.keys.where((key) => !key.startsWith('@')).toSet(), keys);
    for (final key in keys) {
      expect(chinese[key], isNotEmpty, reason: key);
      final metadata = english['@$key'] as Map<String, dynamic>?;
      final placeholders =
          metadata?['placeholders'] as Map<String, dynamic>? ?? {};
      for (final placeholder in placeholders.keys) {
        expect(
          chinese[key] as String,
          contains('{$placeholder'),
          reason: '$key: $placeholder',
        );
      }
    }
    expect(zh.localeName, 'zh_Hans');
    expect(zh.library, '资料库');
  });
}
