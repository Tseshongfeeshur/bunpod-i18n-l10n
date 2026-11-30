import 'package:bunpod/common/l10n/language_selector.dart';
import 'package:bunpod/common/l10n/localization.dart';
import 'package:bunpod/common/widgets/friendly_error_view.dart';
import 'package:bunpod/common/widgets/styled_back_button.dart';
import 'package:bunpod/features/menu/widgets/menu_tile.dart';
import 'package:bunpod/features/launch/widgets/launch_failure_app.dart';
import 'package:bunpod/features/versionarte/widgets/versionarte_wrapper.dart';
// Verify third-party SDK widgets alongside material_ui widgets.
// ignore: deprecated_member_use
import 'package:flutter/material.dart' as sdk;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:versionarte/versionarte.dart';

class _Messages extends VersionarteResult {
  _Messages(this.messages) : super(VersionarteStatus.inactive);
  final Map<String, String> messages;
  @override
  String? getMessageForLanguage(String code) => messages[code];
}

Widget localizedApp(Widget home, {LocaleCubit? cubit}) {
  Widget build(AppLanguage language) => MaterialApp(
    locale: AppLocalization.localeFor(language),
    localizationsDelegates: AppLocalization.delegates,
    supportedLocales: AppLocalizations.supportedLocales,
    localeListResolutionCallback: AppLocalization.resolve,
    home: home,
  );
  return cubit == null
      ? build(AppLocalization.language)
      : BlocBuilder<LocaleCubit, AppLanguage>(
          bloc: cubit,
          builder: (_, language) => build(language),
        );
}

void main() {
  tearDown(() => AppLocalization.language = AppLanguage.system);

  testWidgets(
    'selector switches the current page and an already open route and sheet',
    (tester) async {
      final cubit = LocaleCubit(null);
      addTearDown(cubit.close);
      await tester.pumpWidget(
        localizedApp(
          Builder(
            builder: (context) => Scaffold(
              body: Column(
                children: [
                  LanguageSelector(cubit: cubit),
                  Text(context.l10n.library),
                  TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (context) => Scaffold(
                          body: Column(
                            children: [
                              Text(context.l10n.subscriptions),
                              const StyledBackButton(),
                              TextButton(
                                onPressed: () => showModalBottomSheet<void>(
                                  context: context,
                                  builder: (context) =>
                                      Text(context.l10n.explore),
                                ),
                                child: const Text('sheet'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    child: const Text('open'),
                  ),
                ],
              ),
            ),
          ),
          cubit: cubit,
        ),
      );
      await tester.tap(find.byType(DropdownButton<AppLanguage>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('简体中文').last);
      await tester.pumpAndSettle();
      expect(find.text('资料库'), findsOneWidget);
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.text('订阅'), findsOneWidget);
      await cubit.setLanguage(AppLanguage.en);
      await tester.pumpAndSettle();
      expect(find.text('Subscriptions'), findsOneWidget);
      await tester.tap(find.text('sheet'));
      await tester.pumpAndSettle();
      expect(find.text('Explore'), findsOneWidget);
      await cubit.setLanguage(AppLanguage.zhHans);
      await tester.pumpAndSettle();
      expect(find.text('发现'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('system changes update app, explicit selection stays fixed', (
    tester,
  ) async {
    tester.binding.platformDispatcher.localesTestValue = [const Locale('en')];
    addTearDown(tester.binding.platformDispatcher.clearLocalesTestValue);
    final cubit = LocaleCubit(null);
    addTearDown(cubit.close);
    await tester.pumpWidget(
      localizedApp(
        Builder(builder: (context) => Text(context.l10n.library)),
        cubit: cubit,
      ),
    );
    expect(find.text('Library'), findsOneWidget);
    tester.binding.platformDispatcher.localesTestValue = [
      const Locale('zh', 'CN'),
    ];
    await tester.pumpAndSettle();
    expect(find.text('资料库'), findsOneWidget);
    await cubit.setLanguage(AppLanguage.en);
    await tester.pumpAndSettle();
    expect(find.text('Library'), findsOneWidget);
    tester.binding.platformDispatcher.localesTestValue = [
      const Locale('zh', 'SG'),
    ];
    await tester.pumpAndSettle();
    expect(find.text('Library'), findsOneWidget);
  });

  testWidgets('custom and SDK Material localization types are both available', (
    tester,
  ) async {
    AppLocalization.language = AppLanguage.zhHans;
    await tester.pumpWidget(
      localizedApp(
        Builder(
          builder: (context) => Column(
            children: [
              Text(MaterialLocalizations.of(context).backButtonTooltip),
              Text(sdk.MaterialLocalizations.of(context).backButtonTooltip),
            ],
          ),
        ),
      ),
    );
    expect(find.text('返回'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'error view works without Localizations or service initialization',
    (tester) async {
      AppLocalization.language = AppLanguage.zhHans;
      await tester.pumpWidget(
        FriendlyErrorView(
          details: FlutterErrorDetails(exception: StateError('test')),
        ),
      );
      expect(find.text('出了点问题'), findsOneWidget);
      expect(find.text('重启应用可能会解决。'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'launch failure app uses persisted language without service locator',
    (tester) async {
      AppLocalization.language = AppLanguage.zhHans;
      await tester.pumpWidget(const LaunchFailureApp());
      await tester.pumpAndSettle();
      expect(find.text('BunPod 无法启动。'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('language selector fits a narrow settings row in Chinese', (
    tester,
  ) async {
    AppLocalization.language = AppLanguage.zhHans;
    final cubit = LocaleCubit(null);
    addTearDown(cubit.close);
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      localizedApp(
        Builder(
          builder: (context) => Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: MenuTile(
                icon: Icons.language_rounded,
                title: context.l10n.language,
                trailing: LanguageSelector(cubit: cubit),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('语言'), findsOneWidget);
    expect(find.text('简体中文'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('maintenance messages prefer Chinese and fall back safely', () {
    final zh = lookupAppLocalizations(AppLocalization.chinese);
    expect(
      localizedMaintenanceMessage(
        _Messages({'zh_Hans': '维护', 'zh': '中文', 'en': 'Maintenance'}),
        zh,
      ),
      '维护',
    );
    expect(
      localizedMaintenanceMessage(_Messages({'zh_Hans': ' ', 'zh': '中文'}), zh),
      '中文',
    );
    expect(
      localizedMaintenanceMessage(_Messages({'en': 'Maintenance'}), zh),
      'Maintenance',
    );
    expect(localizedMaintenanceMessage(_Messages({}), zh), isNull);
  });
}
