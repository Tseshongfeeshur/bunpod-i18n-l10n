// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
  ];

  /// library
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get library;

  /// subscriptions
  ///
  /// In en, this message translates to:
  /// **'Subscriptions'**
  String get subscriptions;

  /// switchingApps
  ///
  /// In en, this message translates to:
  /// **'Switching apps?'**
  String get switchingApps;

  /// preferences
  ///
  /// In en, this message translates to:
  /// **'Preferences'**
  String get preferences;

  /// theme
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// system
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get system;

  /// light
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get light;

  /// dark
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get dark;

  /// support
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get support;

  /// suggestFeature
  ///
  /// In en, this message translates to:
  /// **'Suggest a feature'**
  String get suggestFeature;

  /// reportIssue
  ///
  /// In en, this message translates to:
  /// **'Report an issue'**
  String get reportIssue;

  /// legal
  ///
  /// In en, this message translates to:
  /// **'Legal'**
  String get legal;

  /// termsOfService
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get termsOfService;

  /// privacyPolicy
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// moveIn
  ///
  /// In en, this message translates to:
  /// **'Move in'**
  String get moveIn;

  /// fromAnotherApp
  ///
  /// In en, this message translates to:
  /// **'From another app'**
  String get fromAnotherApp;

  /// moveOut
  ///
  /// In en, this message translates to:
  /// **'Move out'**
  String get moveOut;

  /// toAnotherApp
  ///
  /// In en, this message translates to:
  /// **'To another app'**
  String get toAnotherApp;

  /// craftedBy
  ///
  /// In en, this message translates to:
  /// **'Crafted by'**
  String get craftedBy;

  /// followOnX
  ///
  /// In en, this message translates to:
  /// **'Follow on X'**
  String get followOnX;

  /// checkMyWorks
  ///
  /// In en, this message translates to:
  /// **'Check my works'**
  String get checkMyWorks;

  /// copyMyEmail
  ///
  /// In en, this message translates to:
  /// **'Copy my email'**
  String get copyMyEmail;

  /// welcomeTitle
  ///
  /// In en, this message translates to:
  /// **'Podcasts, meet expression.'**
  String get welcomeTitle;

  /// welcomeSubtitle
  ///
  /// In en, this message translates to:
  /// **'Pick a few shows and press play.'**
  String get welcomeSubtitle;

  /// startListening
  ///
  /// In en, this message translates to:
  /// **'Start listening'**
  String get startListening;

  /// moveToBunpod
  ///
  /// In en, this message translates to:
  /// **'Move to BunPod'**
  String get moveToBunpod;

  /// whatFile
  ///
  /// In en, this message translates to:
  /// **'Wait, what file?'**
  String get whatFile;

  /// chooseOpmlFile
  ///
  /// In en, this message translates to:
  /// **'Choose OPML file'**
  String get chooseOpmlFile;

  /// almostThere
  ///
  /// In en, this message translates to:
  /// **'Almost there'**
  String get almostThere;

  /// nothingImported
  ///
  /// In en, this message translates to:
  /// **'Hmm, nothing came along'**
  String get nothingImported;

  /// showsInFeed
  ///
  /// In en, this message translates to:
  /// **'They’re in your feed now.'**
  String get showsInFeed;

  /// tryAnotherFile
  ///
  /// In en, this message translates to:
  /// **'Try another file'**
  String get tryAnotherFile;

  /// done
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// helpMatchShows
  ///
  /// In en, this message translates to:
  /// **'Help us out'**
  String get helpMatchShows;

  /// allSorted
  ///
  /// In en, this message translates to:
  /// **'All sorted'**
  String get allSorted;

  /// thanksForHelping
  ///
  /// In en, this message translates to:
  /// **'Thanks for helping out.'**
  String get thanksForHelping;

  /// operationFailed
  ///
  /// In en, this message translates to:
  /// **'That didn’t work'**
  String get operationFailed;

  /// chooseFile
  ///
  /// In en, this message translates to:
  /// **'Choose file'**
  String get chooseFile;

  /// whichShow
  ///
  /// In en, this message translates to:
  /// **'Which one is'**
  String get whichShow;

  /// thisShow
  ///
  /// In en, this message translates to:
  /// **'this show'**
  String get thisShow;

  /// noneOfThese
  ///
  /// In en, this message translates to:
  /// **'None of these'**
  String get noneOfThese;

  /// missingShowReason
  ///
  /// In en, this message translates to:
  /// **'Usually private, paid, or ended'**
  String get missingShowReason;

  /// untitledShow
  ///
  /// In en, this message translates to:
  /// **'Untitled show'**
  String get untitledShow;

  /// importingShows
  ///
  /// In en, this message translates to:
  /// **'Bringing your shows over…'**
  String get importingShows;

  /// importEntryTitle
  ///
  /// In en, this message translates to:
  /// **'Switching from another app?'**
  String get importEntryTitle;

  /// importEntrySubtitle
  ///
  /// In en, this message translates to:
  /// **'Bring all your shows over at once'**
  String get importEntrySubtitle;

  /// pickShows
  ///
  /// In en, this message translates to:
  /// **'Pick some shows'**
  String get pickShows;

  /// explore
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get explore;

  /// menu
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get menu;

  /// all
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// maintenanceTitle
  ///
  /// In en, this message translates to:
  /// **'BunPod is taking a short break'**
  String get maintenanceTitle;

  /// maintenanceBody
  ///
  /// In en, this message translates to:
  /// **'Back before your next episode ends.'**
  String get maintenanceBody;

  /// checking
  ///
  /// In en, this message translates to:
  /// **'Checking'**
  String get checking;

  /// tryAgain
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// maintenance
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get maintenance;

  /// forceUpdateTitle
  ///
  /// In en, this message translates to:
  /// **'A newer BunPod is waiting'**
  String get forceUpdateTitle;

  /// forceUpdateBody
  ///
  /// In en, this message translates to:
  /// **'Everything you saved is already on the other side.'**
  String get forceUpdateBody;

  /// updateNow
  ///
  /// In en, this message translates to:
  /// **'Update now'**
  String get updateNow;

  /// updateAvailable
  ///
  /// In en, this message translates to:
  /// **'BunPod just got better'**
  String get updateAvailable;

  /// update
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get update;

  /// searchHint
  ///
  /// In en, this message translates to:
  /// **'Search shows and hosts'**
  String get searchHint;

  /// clear
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// noSearchResults
  ///
  /// In en, this message translates to:
  /// **'No shows match that.'**
  String get noSearchResults;

  /// noSubscriptions
  ///
  /// In en, this message translates to:
  /// **'No subscriptions yet'**
  String get noSubscriptions;

  /// unsubscribe
  ///
  /// In en, this message translates to:
  /// **'Unsubscribe'**
  String get unsubscribe;

  /// subscribe
  ///
  /// In en, this message translates to:
  /// **'Subscribe'**
  String get subscribe;

  /// subscribed
  ///
  /// In en, this message translates to:
  /// **'Subscribed'**
  String get subscribed;

  /// nothingToExport
  ///
  /// In en, this message translates to:
  /// **'Nothing to take yet'**
  String get nothingToExport;

  /// findShows
  ///
  /// In en, this message translates to:
  /// **'Find shows'**
  String get findShows;

  /// exportTitle
  ///
  /// In en, this message translates to:
  /// **'Your shows are yours'**
  String get exportTitle;

  /// exportBody
  ///
  /// In en, this message translates to:
  /// **'They’ll fit right into any podcast app. No hard feelings.'**
  String get exportBody;

  /// saveOpmlFile
  ///
  /// In en, this message translates to:
  /// **'Save OPML file'**
  String get saveOpmlFile;

  /// exportFailedBody
  ///
  /// In en, this message translates to:
  /// **'The file couldn’t be saved. Trying again is totally fine.'**
  String get exportFailedBody;

  /// exportReadyTitle
  ///
  /// In en, this message translates to:
  /// **'Packed and ready'**
  String get exportReadyTitle;

  /// whatsNew
  ///
  /// In en, this message translates to:
  /// **'What\'s new'**
  String get whatsNew;

  /// gotIt
  ///
  /// In en, this message translates to:
  /// **'Nice, got it'**
  String get gotIt;

  /// popularNearYou
  ///
  /// In en, this message translates to:
  /// **'Popular near you'**
  String get popularNearYou;

  /// onboardingTitle
  ///
  /// In en, this message translates to:
  /// **'Pick your shows.'**
  String get onboardingTitle;

  /// pickToContinue
  ///
  /// In en, this message translates to:
  /// **'Pick a show to continue'**
  String get pickToContinue;

  /// comingSoon
  ///
  /// In en, this message translates to:
  /// **'Coming soon — stay tuned!'**
  String get comingSoon;

  /// supportSubject
  ///
  /// In en, this message translates to:
  /// **'Something feels off in BunPod'**
  String get supportSubject;

  /// errorSemantics
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Restarting the app should fix it.'**
  String get errorSemantics;

  /// errorTitle
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorTitle;

  /// errorBody
  ///
  /// In en, this message translates to:
  /// **'Restarting the app should fix it.'**
  String get errorBody;

  /// readMore
  ///
  /// In en, this message translates to:
  /// **'Read more'**
  String get readMore;

  /// played
  ///
  /// In en, this message translates to:
  /// **'Played'**
  String get played;

  /// launchFailedTitle
  ///
  /// In en, this message translates to:
  /// **'BunPod couldn\'t start.'**
  String get launchFailedTitle;

  /// categoryComedy
  ///
  /// In en, this message translates to:
  /// **'Comedy'**
  String get categoryComedy;

  /// categoryNews
  ///
  /// In en, this message translates to:
  /// **'News'**
  String get categoryNews;

  /// categoryTrueCrime
  ///
  /// In en, this message translates to:
  /// **'True Crime'**
  String get categoryTrueCrime;

  /// categorySports
  ///
  /// In en, this message translates to:
  /// **'Sports'**
  String get categorySports;

  /// categoryBusiness
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get categoryBusiness;

  /// categorySocietyCulture
  ///
  /// In en, this message translates to:
  /// **'Society & Culture'**
  String get categorySocietyCulture;

  /// categoryTechnology
  ///
  /// In en, this message translates to:
  /// **'Technology'**
  String get categoryTechnology;

  /// categoryScience
  ///
  /// In en, this message translates to:
  /// **'Science'**
  String get categoryScience;

  /// categoryHealthFitness
  ///
  /// In en, this message translates to:
  /// **'Health & Fitness'**
  String get categoryHealthFitness;

  /// categoryHistory
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get categoryHistory;

  /// categoryEducation
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get categoryEducation;

  /// categoryTvFilm
  ///
  /// In en, this message translates to:
  /// **'TV & Film'**
  String get categoryTvFilm;

  /// categoryMusic
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get categoryMusic;

  /// categoryArts
  ///
  /// In en, this message translates to:
  /// **'Arts'**
  String get categoryArts;

  /// categoryFiction
  ///
  /// In en, this message translates to:
  /// **'Fiction'**
  String get categoryFiction;

  /// categoryLeisure
  ///
  /// In en, this message translates to:
  /// **'Leisure'**
  String get categoryLeisure;

  /// categoryReligion
  ///
  /// In en, this message translates to:
  /// **'Religion & Spirituality'**
  String get categoryReligion;

  /// categoryKidsFamily
  ///
  /// In en, this message translates to:
  /// **'Kids & Family'**
  String get categoryKidsFamily;

  /// categoryGovernment
  ///
  /// In en, this message translates to:
  /// **'Government'**
  String get categoryGovernment;

  /// developerInvitation
  ///
  /// In en, this message translates to:
  /// **'Want your app built with this much care? Let\'s work together.'**
  String get developerInvitation;

  /// welcomeLegal
  ///
  /// In en, this message translates to:
  /// **'By continuing you agree to the <link>Terms</link> and <link>Privacy Policy</link>.'**
  String get welcomeLegal;

  /// importBody
  ///
  /// In en, this message translates to:
  /// **'Export your subscriptions from your old, less favorite podcast app, import the file here, and relax. We’ll take it from there.'**
  String get importBody;

  /// importFileHelp
  ///
  /// In en, this message translates to:
  /// **'Poke around your old app’s settings for “Export”. It gives you a small file (often ending in .opml) with all your shows in it. That’s the one.'**
  String get importFileHelp;

  /// noImportedShowsBody
  ///
  /// In en, this message translates to:
  /// **'We couldn’t find any of these shows. They might be private, paid, or gone for good.'**
  String get noImportedShowsBody;

  /// launchFailedBody
  ///
  /// In en, this message translates to:
  /// **'Close it from the app switcher and open it again. We\'ve been alerted and are fixing it.'**
  String get launchFailedBody;

  /// emptyExportBody
  ///
  /// In en, this message translates to:
  /// **'Your bag is empty. Follow a few shows and they’ll be ready to go wherever you do.'**
  String get emptyExportBody;

  /// onboardingBody
  ///
  /// In en, this message translates to:
  /// **'These are trending with listeners around you. Tap the ones you like and we’ll shape your feed around them.'**
  String get onboardingBody;

  /// emailCopied
  ///
  /// In en, this message translates to:
  /// **'{email} copied'**
  String emailCopied(String email);

  /// noMailApp
  ///
  /// In en, this message translates to:
  /// **'No mail app. Write to {email}'**
  String noMailApp(String email);

  /// versionLabel
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String versionLabel(String version);

  /// showByAuthor
  ///
  /// In en, this message translates to:
  /// **'{title} by {author}'**
  String showByAuthor(String title, String author);

  /// followShowByAuthor
  ///
  /// In en, this message translates to:
  /// **'Follow {title} by {author}'**
  String followShowByAuthor(String title, String author);

  /// quotedShow
  ///
  /// In en, this message translates to:
  /// **'“{title}”?'**
  String quotedShow(String title);

  /// followFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn’t follow {title}. Try again.'**
  String followFailed(String title);

  /// matchingProgress
  ///
  /// In en, this message translates to:
  /// **'{current} of {total}'**
  String matchingProgress(int current, int total);

  /// resubscribed
  ///
  /// In en, this message translates to:
  /// **'Resubscribed to {title}'**
  String resubscribed(String title);

  /// unsubscribed
  ///
  /// In en, this message translates to:
  /// **'Unsubscribed from {title}'**
  String unsubscribed(String title);

  /// showsAdded
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 show added} other{{count} shows added}}'**
  String showsAdded(int count);

  /// showsExported
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Your 1 show is saved. The door’s always open.} other{Your {count} shows are saved. The door’s always open.}}'**
  String showsExported(int count);

  /// followShows
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Pick a show to continue} =1{Follow 1 show} other{Follow {count} shows}}'**
  String followShows(int count);

  /// unsureShows
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Not sure about 1 show, help us out below.} other{Not sure about {count} shows, help us out below.}}'**
  String unsureShows(int count);

  /// showsMovedIn
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 show moved in} other{{count} shows moved in}}'**
  String showsMovedIn(int count);

  /// moreShowsMovedIn
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Thanks for helping out.} =1{1 more show moved in.} other{{count} more shows moved in.}}'**
  String moreShowsMovedIn(int count);

  /// importFailedBody
  ///
  /// In en, this message translates to:
  /// **'Make sure it’s the file your old app gave you when you hit “Export”, and that you’re online. Trying again is totally fine.'**
  String get importFailedBody;

  /// language
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// today
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// yesterday
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// playback
  ///
  /// In en, this message translates to:
  /// **'Playback'**
  String get playback;

  /// play
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// pause
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// rewind
  ///
  /// In en, this message translates to:
  /// **'Rewind 10 seconds'**
  String get rewind;

  /// fastForward
  ///
  /// In en, this message translates to:
  /// **'Forward 10 seconds'**
  String get fastForward;

  /// hoursMinutes
  ///
  /// In en, this message translates to:
  /// **'{hours}h {minutes}m'**
  String hoursMinutes(int hours, int minutes);

  /// hours
  ///
  /// In en, this message translates to:
  /// **'{count}h'**
  String hours(int count);

  /// minutes
  ///
  /// In en, this message translates to:
  /// **'{count}m'**
  String minutes(int count);

  /// seconds
  ///
  /// In en, this message translates to:
  /// **'{count}s'**
  String seconds(int count);

  /// remainingTime
  ///
  /// In en, this message translates to:
  /// **'{time} left'**
  String remainingTime(String time);

  /// syncLine0
  ///
  /// In en, this message translates to:
  /// **'Googling…'**
  String get syncLine0;

  /// syncLine1
  ///
  /// In en, this message translates to:
  /// **'Fluttering…'**
  String get syncLine1;

  /// syncLine2
  ///
  /// In en, this message translates to:
  /// **'Bunning…'**
  String get syncLine2;

  /// syncLine3
  ///
  /// In en, this message translates to:
  /// **'Morphing…'**
  String get syncLine3;

  /// syncLine4
  ///
  /// In en, this message translates to:
  /// **'Springing…'**
  String get syncLine4;

  /// syncLine5
  ///
  /// In en, this message translates to:
  /// **'Squishing…'**
  String get syncLine5;

  /// syncLine6
  ///
  /// In en, this message translates to:
  /// **'Wiggling…'**
  String get syncLine6;

  /// syncLine7
  ///
  /// In en, this message translates to:
  /// **'Blooming…'**
  String get syncLine7;

  /// syncLine8
  ///
  /// In en, this message translates to:
  /// **'Tuning in…'**
  String get syncLine8;

  /// syncLine9
  ///
  /// In en, this message translates to:
  /// **'Mic check…'**
  String get syncLine9;

  /// syncLine10
  ///
  /// In en, this message translates to:
  /// **'Rewinding…'**
  String get syncLine10;

  /// syncLine11
  ///
  /// In en, this message translates to:
  /// **'Buffering…'**
  String get syncLine11;

  /// syncLine12
  ///
  /// In en, this message translates to:
  /// **'Recording…'**
  String get syncLine12;

  /// syncLine13
  ///
  /// In en, this message translates to:
  /// **'Listening…'**
  String get syncLine13;

  /// cancel
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// terms
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get terms;

  /// Settings toggle for the optional Podcast Index relay.
  ///
  /// In en, this message translates to:
  /// **'Podcast Index relay'**
  String get podcastProxy;

  /// Explains when to enable the Podcast Index relay.
  ///
  /// In en, this message translates to:
  /// **'Use a relay when Podcast Index is difficult to reach.'**
  String get podcastProxyDescription;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.scriptCode) {
          case 'Hans':
            return AppLocalizationsZhHans();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
