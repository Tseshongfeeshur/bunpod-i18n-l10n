import 'package:bunpod/bunpod.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late PreferencesLocalData preferences;
  late PodcastProxyCubit cubit;
  late Dio dio;
  final requests = <RequestOptions>[];

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    preferences = PreferencesLocalData(
      sharedPreferences: await SharedPreferences.getInstance(),
    );
    cubit = PodcastProxyCubit(preferences);
    requests.clear();
    dio = Dio()
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            requests.add(options);
            handler.resolve(
              Response(
                requestOptions: options,
                data: <String, dynamic>{},
                statusCode: 200,
              ),
            );
          },
        ),
      );
    locator.registerSingleton<PreferencesLocalData>(preferences);
    locator.registerSingleton<Dio>(dio);
  });

  tearDown(() async {
    await cubit.close();
    await locator.reset();
    dio.close();
  });

  test('defaults to direct, persists toggle and restores it', () async {
    expect(cubit.state, isFalse);
    expect(
      PodcastIndexEndpoints.byFeedId(123).url,
      'https://api.podcastindex.org/api/1.0/podcasts/byfeedid',
    );
    await cubit.setEnabled(true);
    expect(preferences.podcastProxyEnabled, isTrue);
    final restored = PodcastProxyCubit(
      PreferencesLocalData(
        sharedPreferences: await SharedPreferences.getInstance(),
      ),
    );
    expect(restored.state, isTrue);
    await restored.close();
    await cubit.setEnabled(false);
    expect(
      PodcastIndexEndpoints.byFeedId(123).url,
      'https://api.podcastindex.org/api/1.0/podcasts/byfeedid',
    );
  });

  test('every Podcast Index endpoint uses the relay without changing query or signature', () async {
    List<Endpoint> endpoints() => [
      PodcastIndexEndpoints.byFeedId(123),
      PodcastIndexEndpoints.byItunesId(456),
      PodcastIndexEndpoints.byFeedUrl('https://example.com/rss?key=a&other=b'),
      PodcastIndexEndpoints.searchByTitle('中文 & title', max: 10),
      PodcastIndexEndpoints.searchByTerm('podcast', max: 3),
    ];
    final direct = endpoints();
    await cubit.setEnabled(true);
    final proxied = endpoints();
    for (var i = 0; i < direct.length; i++) {
      expect(
        proxied[i].url,
        '${PodcastIndexEndpoints.proxyPrefix}${direct[i].url}',
      );
      expect(proxied[i].query, direct[i].query);
      expect(
        proxied[i].headers!.keys,
        containsAll(['X-Auth-Key', 'X-Auth-Date', 'Authorization']),
      );
      expect(
        proxied[i].headers!['X-Auth-Key'],
        direct[i].headers!['X-Auth-Key'],
      );
      if (proxied[i].headers!['X-Auth-Date'] ==
          direct[i].headers!['X-Auth-Date']) {
        expect(
          proxied[i].headers!['Authorization'],
          direct[i].headers!['Authorization'],
        );
      }
      await proxied[i].send<Map<String, dynamic>>();
      expect(requests.last.uri.host, 'temproxy.ryanyuan.top');
      expect(requests.last.uri.path, '/${direct[i].url}');
      expect(requests.last.queryParameters, direct[i].query);
      expect(
        requests.last.headers['Authorization'],
        proxied[i].headers!['Authorization'],
      );
    }
    expect(
      requests[2].uri.queryParameters['url'],
      'https://example.com/rss?key=a&other=b',
    );
    expect(requests[3].uri.queryParameters['q'], '中文 & title');
  });

  test('Apple, RSS and existing requests keep their original URLs', () async {
    final pending = PodcastIndexEndpoints.byFeedId(123);
    await cubit.setEnabled(true);
    expect(pending.url, startsWith('https://api.podcastindex.org/'));
    expect(
      ApplePodcastsEndpoints.search('test', country: 'cn', limit: 10).url,
      'https://itunes.apple.com/search',
    );
    expect(
      RssEndpoints.feed('https://example.com/feed.xml').url,
      'https://example.com/feed.xml',
    );
  });

  testWidgets('settings switch updates routing in both languages', (
    tester,
  ) async {
    AppLocalization.language = AppLanguage.zhHans;
    addTearDown(() => AppLocalization.language = AppLanguage.system);
    await tester.pumpWidget(
      MaterialApp(
        locale: AppLocalization.chinese,
        localizationsDelegates: AppLocalization.delegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: PodcastProxyTile(cubit: cubit)),
      ),
    );
    expect(find.text('Podcast Index 中转代理'), findsOneWidget);
    expect(tester.widget<Switch>(find.byType(Switch)).value, isFalse);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(cubit.state, isTrue);
    expect(
      PodcastIndexEndpoints.byFeedId(1).url,
      startsWith(PodcastIndexEndpoints.proxyPrefix),
    );
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(cubit.state, isFalse);
    expect(
      lookupAppLocalizations(AppLocalization.english).podcastProxy,
      'Podcast Index relay',
    );
    expect(tester.takeException(), isNull);
  });
}
