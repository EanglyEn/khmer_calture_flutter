import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_km.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of S
/// returned by `S.of(context)`.
///
/// Applications need to include `S.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: S.localizationsDelegates,
///   supportedLocales: S.supportedLocales,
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
/// be consistent with the languages listed in the S.supportedLocales
/// property.
abstract class S {
  S(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static S of(BuildContext context) {
    return Localizations.of<S>(context, S)!;
  }

  static const LocalizationsDelegate<S> delegate = _SDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en'), Locale('km'), Locale('zh')];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Khmer Culture'**
  String get appName;

  /// No description provided for @logoDescription.
  ///
  /// In en, this message translates to:
  /// **'Khmer Culture logo'**
  String get logoDescription;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabExplore.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get tabExplore;

  /// No description provided for @tabFestivals.
  ///
  /// In en, this message translates to:
  /// **'Festivals'**
  String get tabFestivals;

  /// No description provided for @tabWishlist.
  ///
  /// In en, this message translates to:
  /// **'Wishlist'**
  String get tabWishlist;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @appStyle.
  ///
  /// In en, this message translates to:
  /// **'Style'**
  String get appStyle;

  /// No description provided for @styleAngkorClassic.
  ///
  /// In en, this message translates to:
  /// **'Angkor Classic'**
  String get styleAngkorClassic;

  /// No description provided for @styleRoyalSilk.
  ///
  /// In en, this message translates to:
  /// **'Royal Silk'**
  String get styleRoyalSilk;

  /// No description provided for @styleTempleStone.
  ///
  /// In en, this message translates to:
  /// **'Temple Stone'**
  String get styleTempleStone;

  /// No description provided for @styleModernMinimal.
  ///
  /// In en, this message translates to:
  /// **'Modern Minimal'**
  String get styleModernMinimal;

  /// No description provided for @styleLiquidGlass.
  ///
  /// In en, this message translates to:
  /// **'Liquid Glass'**
  String get styleLiquidGlass;

  /// No description provided for @colorTheme.
  ///
  /// In en, this message translates to:
  /// **'Color theme'**
  String get colorTheme;

  /// No description provided for @themeKhmerGold.
  ///
  /// In en, this message translates to:
  /// **'Khmer Gold'**
  String get themeKhmerGold;

  /// No description provided for @themeSilkRed.
  ///
  /// In en, this message translates to:
  /// **'Silk Red'**
  String get themeSilkRed;

  /// No description provided for @themeMekongBlue.
  ///
  /// In en, this message translates to:
  /// **'Mekong Blue'**
  String get themeMekongBlue;

  /// No description provided for @themeEmeraldGreen.
  ///
  /// In en, this message translates to:
  /// **'Emerald Green'**
  String get themeEmeraldGreen;

  /// No description provided for @festivalReminders.
  ///
  /// In en, this message translates to:
  /// **'Festival reminders'**
  String get festivalReminders;

  /// No description provided for @festivalRemindersDescription.
  ///
  /// In en, this message translates to:
  /// **'A notification 3 days before Khmer New Year, the Royal Ploughing Ceremony, Pchum Ben and the Water Festival'**
  String get festivalRemindersDescription;

  /// No description provided for @festivalReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'{name} starts in {days} days'**
  String festivalReminderTitle(Object name, int days);

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Light or dark'**
  String get appearance;

  /// No description provided for @themeModeSystem.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get themeModeSystem;

  /// No description provided for @themeModeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeModeLight;

  /// No description provided for @themeModeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeModeDark;

  /// No description provided for @textSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get textSize;

  /// No description provided for @textSizeNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get textSizeNormal;

  /// No description provided for @textSizeLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get textSizeLarge;

  /// No description provided for @textSizeLargest.
  ///
  /// In en, this message translates to:
  /// **'Larger'**
  String get textSizeLargest;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @signInWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Google'**
  String get signInWithGoogle;

  /// No description provided for @signInBenefit.
  ///
  /// In en, this message translates to:
  /// **'Sign in to back up your wishlist, learned items and quiz score, and get them back on a new phone. The app works the same without signing in.'**
  String get signInBenefit;

  /// No description provided for @signInNotSetUp.
  ///
  /// In en, this message translates to:
  /// **'Sign-in isn\'t set up in this version of the app.'**
  String get signInNotSetUp;

  /// No description provided for @syncOn.
  ///
  /// In en, this message translates to:
  /// **'Wishlist and progress are synced with your account'**
  String get syncOn;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountMessage.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your account and the copy of your wishlist and progress saved to it. The data on this phone stays. You\'ll be asked to choose your Google account again to confirm.'**
  String get deleteAccountMessage;

  /// No description provided for @accountDeleted.
  ///
  /// In en, this message translates to:
  /// **'Your account was deleted.'**
  String get accountDeleted;

  /// No description provided for @accountDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'The account was not deleted. Please try again.'**
  String get accountDeleteFailed;

  /// No description provided for @signInFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sign in with Google. Please try again.'**
  String get signInFailed;

  /// No description provided for @accountError.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Check your internet connection and try again.'**
  String get accountError;

  /// No description provided for @itemsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the content. Check your internet connection and try again.'**
  String get itemsLoadError;

  /// No description provided for @itemsRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get itemsRetry;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get languageSystem;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Khmer Culture'**
  String get homeTitle;

  /// No description provided for @homeTitleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'វប្បធម៌ខ្មែរ'**
  String get homeTitleSubtitle;

  /// No description provided for @homeIntro.
  ///
  /// In en, this message translates to:
  /// **'Discover {count} treasures of Cambodian heritage, from Angkor\'s temples to the music of the Pinpeat.'**
  String homeIntro(int count);

  /// No description provided for @homeSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search temples, dances, food…'**
  String get homeSearchHint;

  /// No description provided for @featured.
  ///
  /// In en, this message translates to:
  /// **'Featured'**
  String get featured;

  /// No description provided for @featuredSubtitle.
  ///
  /// In en, this message translates to:
  /// **'លេចធ្លោ'**
  String get featuredSubtitle;

  /// No description provided for @recentlyViewed.
  ///
  /// In en, this message translates to:
  /// **'Recently viewed'**
  String get recentlyViewed;

  /// No description provided for @recentlyViewedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'ទើបមើលថ្មីៗ'**
  String get recentlyViewedSubtitle;

  /// No description provided for @exploreByCategory.
  ///
  /// In en, this message translates to:
  /// **'Explore by category'**
  String get exploreByCategory;

  /// No description provided for @exploreByCategorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'ស្វែងរកតាមប្រភេទ'**
  String get exploreByCategorySubtitle;

  /// No description provided for @nextFestival.
  ///
  /// In en, this message translates to:
  /// **'Next festival'**
  String get nextFestival;

  /// No description provided for @nextFestivalSubtitle.
  ///
  /// In en, this message translates to:
  /// **'ពិធីបុណ្យខាងមុខ'**
  String get nextFestivalSubtitle;

  /// No description provided for @allFestivals.
  ///
  /// In en, this message translates to:
  /// **'All festivals'**
  String get allFestivals;

  /// No description provided for @didYouKnow.
  ///
  /// In en, this message translates to:
  /// **'Did you know?'**
  String get didYouKnow;

  /// No description provided for @factFrom.
  ///
  /// In en, this message translates to:
  /// **'From: {title} →'**
  String factFrom(Object title);

  /// No description provided for @exploreTitle.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get exploreTitle;

  /// No description provided for @exploreSubtitle.
  ///
  /// In en, this message translates to:
  /// **'ស្វែងយល់វប្បធម៌ខ្មែរ'**
  String get exploreSubtitle;

  /// No description provided for @exploreSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search temples, food, places…'**
  String get exploreSearchHint;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @anyEra.
  ///
  /// In en, this message translates to:
  /// **'Any era'**
  String get anyEra;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @nothingFound.
  ///
  /// In en, this message translates to:
  /// **'Nothing found'**
  String get nothingFound;

  /// No description provided for @nothingFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'No items match your search and filters. Try a different word, or clear the filters.'**
  String get nothingFoundMessage;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @eraPreAngkorian.
  ///
  /// In en, this message translates to:
  /// **'Pre-Angkorian Era'**
  String get eraPreAngkorian;

  /// No description provided for @eraAngkorian.
  ///
  /// In en, this message translates to:
  /// **'Angkorian Era'**
  String get eraAngkorian;

  /// No description provided for @eraPostAngkorian.
  ///
  /// In en, this message translates to:
  /// **'Post-Angkorian Era'**
  String get eraPostAngkorian;

  /// No description provided for @eraModern.
  ///
  /// In en, this message translates to:
  /// **'Modern Era'**
  String get eraModern;

  /// No description provided for @categoryShortArchitecture.
  ///
  /// In en, this message translates to:
  /// **'Temples'**
  String get categoryShortArchitecture;

  /// No description provided for @categoryShortDance.
  ///
  /// In en, this message translates to:
  /// **'Dance'**
  String get categoryShortDance;

  /// No description provided for @categoryShortFineArts.
  ///
  /// In en, this message translates to:
  /// **'Arts & Crafts'**
  String get categoryShortFineArts;

  /// No description provided for @categoryShortClothing.
  ///
  /// In en, this message translates to:
  /// **'Clothing'**
  String get categoryShortClothing;

  /// No description provided for @categoryShortFestivals.
  ///
  /// In en, this message translates to:
  /// **'Festivals'**
  String get categoryShortFestivals;

  /// No description provided for @categoryShortCuisine.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get categoryShortCuisine;

  /// No description provided for @categoryShortInstruments.
  ///
  /// In en, this message translates to:
  /// **'Music'**
  String get categoryShortInstruments;

  /// No description provided for @categoryShortMartialArts.
  ///
  /// In en, this message translates to:
  /// **'Martial Arts'**
  String get categoryShortMartialArts;

  /// No description provided for @categoryShortLiterature.
  ///
  /// In en, this message translates to:
  /// **'Literature'**
  String get categoryShortLiterature;

  /// No description provided for @categoryShortBeliefs.
  ///
  /// In en, this message translates to:
  /// **'Customs'**
  String get categoryShortBeliefs;

  /// No description provided for @festivalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Festivals'**
  String get festivalsTitle;

  /// No description provided for @festivalsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'ពិធីបុណ្យ និងប្រពៃណីខ្មែរ'**
  String get festivalsSubtitle;

  /// No description provided for @festivalsIntro.
  ///
  /// In en, this message translates to:
  /// **'Cambodia\'s year of celebrations, soonest first.'**
  String get festivalsIntro;

  /// No description provided for @seasonAll.
  ///
  /// In en, this message translates to:
  /// **'All Seasons'**
  String get seasonAll;

  /// No description provided for @seasonDry.
  ///
  /// In en, this message translates to:
  /// **'Dry Season (Nov–Apr)'**
  String get seasonDry;

  /// No description provided for @seasonMonsoon.
  ///
  /// In en, this message translates to:
  /// **'Monsoon (May–Oct)'**
  String get seasonMonsoon;

  /// No description provided for @seasonLunar.
  ///
  /// In en, this message translates to:
  /// **'Lunar Calendar'**
  String get seasonLunar;

  /// No description provided for @comingUpNext.
  ///
  /// In en, this message translates to:
  /// **'COMING UP NEXT'**
  String get comingUpNext;

  /// No description provided for @lunar.
  ///
  /// In en, this message translates to:
  /// **'Lunar'**
  String get lunar;

  /// No description provided for @noFestivalsTitle.
  ///
  /// In en, this message translates to:
  /// **'No festivals in this season'**
  String get noFestivalsTitle;

  /// No description provided for @noFestivalsMessage.
  ///
  /// In en, this message translates to:
  /// **'Try another season, or show all festivals.'**
  String get noFestivalsMessage;

  /// No description provided for @showAll.
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get showAll;

  /// No description provided for @wishlistTitle.
  ///
  /// In en, this message translates to:
  /// **'Wishlist'**
  String get wishlistTitle;

  /// No description provided for @wishlistSubtitle.
  ///
  /// In en, this message translates to:
  /// **'បញ្ជីប្រាថ្នា'**
  String get wishlistSubtitle;

  /// No description provided for @wishlistEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your wishlist is empty'**
  String get wishlistEmptyTitle;

  /// No description provided for @wishlistEmptyMessage.
  ///
  /// In en, this message translates to:
  /// **'Tap the heart on any temple, dance, dish or festival to add it to your wishlist.'**
  String get wishlistEmptyMessage;

  /// No description provided for @startExploring.
  ///
  /// In en, this message translates to:
  /// **'Start exploring'**
  String get startExploring;

  /// No description provided for @removeNamedFromWishlist.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from wishlist'**
  String removeNamedFromWishlist(Object name);

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @goBack.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get goBack;

  /// No description provided for @addToWishlist.
  ///
  /// In en, this message translates to:
  /// **'Add to wishlist'**
  String get addToWishlist;

  /// No description provided for @removeFromWishlist.
  ///
  /// In en, this message translates to:
  /// **'Remove from wishlist'**
  String get removeFromWishlist;

  /// No description provided for @itemNotFound.
  ///
  /// In en, this message translates to:
  /// **'Item not found'**
  String get itemNotFound;

  /// No description provided for @itemNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'This item isn\'t available any more.'**
  String get itemNotFoundMessage;

  /// No description provided for @photoCredit.
  ///
  /// In en, this message translates to:
  /// **'Photo: {author} · {license} · Wikimedia Commons'**
  String photoCredit(Object author, Object license);

  /// No description provided for @openPhotoSource.
  ///
  /// In en, this message translates to:
  /// **'Open photo source'**
  String get openPhotoSource;

  /// No description provided for @factEra.
  ///
  /// In en, this message translates to:
  /// **'Era'**
  String get factEra;

  /// No description provided for @factWhere.
  ///
  /// In en, this message translates to:
  /// **'Where'**
  String get factWhere;

  /// No description provided for @factCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get factCategory;

  /// No description provided for @factUnesco.
  ///
  /// In en, this message translates to:
  /// **'UNESCO'**
  String get factUnesco;

  /// No description provided for @overview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overview;

  /// No description provided for @whyItMatters.
  ///
  /// In en, this message translates to:
  /// **'Why it matters'**
  String get whyItMatters;

  /// No description provided for @relatedTopics.
  ///
  /// In en, this message translates to:
  /// **'Related topics'**
  String get relatedTopics;

  /// No description provided for @moreLikeThis.
  ///
  /// In en, this message translates to:
  /// **'More like this'**
  String get moreLikeThis;

  /// No description provided for @aboutArchitecture.
  ///
  /// In en, this message translates to:
  /// **'Architecture'**
  String get aboutArchitecture;

  /// No description provided for @builtBy.
  ///
  /// In en, this message translates to:
  /// **'Built by'**
  String get builtBy;

  /// No description provided for @style.
  ///
  /// In en, this message translates to:
  /// **'Style'**
  String get style;

  /// No description provided for @construction.
  ///
  /// In en, this message translates to:
  /// **'Construction'**
  String get construction;

  /// No description provided for @keyFeatures.
  ///
  /// In en, this message translates to:
  /// **'Key features'**
  String get keyFeatures;

  /// No description provided for @aboutDance.
  ///
  /// In en, this message translates to:
  /// **'About the dance'**
  String get aboutDance;

  /// No description provided for @danceType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get danceType;

  /// No description provided for @costume.
  ///
  /// In en, this message translates to:
  /// **'Costume'**
  String get costume;

  /// No description provided for @handGestures.
  ///
  /// In en, this message translates to:
  /// **'Hand gestures'**
  String get handGestures;

  /// No description provided for @handGesturesValue.
  ///
  /// In en, this message translates to:
  /// **'{count} codified gestures (kbach)'**
  String handGesturesValue(int count);

  /// No description provided for @keyPerformances.
  ///
  /// In en, this message translates to:
  /// **'Key performances'**
  String get keyPerformances;

  /// No description provided for @aboutCraft.
  ///
  /// In en, this message translates to:
  /// **'About the craft'**
  String get aboutCraft;

  /// No description provided for @medium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get medium;

  /// No description provided for @origin.
  ///
  /// In en, this message translates to:
  /// **'Origin'**
  String get origin;

  /// No description provided for @howItsMade.
  ///
  /// In en, this message translates to:
  /// **'How it\'s made'**
  String get howItsMade;

  /// No description provided for @aboutGarment.
  ///
  /// In en, this message translates to:
  /// **'About the garment'**
  String get aboutGarment;

  /// No description provided for @garment.
  ///
  /// In en, this message translates to:
  /// **'Garment'**
  String get garment;

  /// No description provided for @material.
  ///
  /// In en, this message translates to:
  /// **'Material'**
  String get material;

  /// No description provided for @whenWorn.
  ///
  /// In en, this message translates to:
  /// **'When it\'s worn'**
  String get whenWorn;

  /// No description provided for @wornBy.
  ///
  /// In en, this message translates to:
  /// **'Worn by'**
  String get wornBy;

  /// No description provided for @aboutFestival.
  ///
  /// In en, this message translates to:
  /// **'When & how it\'s celebrated'**
  String get aboutFestival;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get duration;

  /// No description provided for @traditions.
  ///
  /// In en, this message translates to:
  /// **'Traditions'**
  String get traditions;

  /// No description provided for @activities.
  ///
  /// In en, this message translates to:
  /// **'Activities'**
  String get activities;

  /// No description provided for @aboutDish.
  ///
  /// In en, this message translates to:
  /// **'About the dish'**
  String get aboutDish;

  /// No description provided for @flavour.
  ///
  /// In en, this message translates to:
  /// **'Flavour'**
  String get flavour;

  /// No description provided for @spiceLevel.
  ///
  /// In en, this message translates to:
  /// **'Spice level'**
  String get spiceLevel;

  /// No description provided for @keyIngredients.
  ///
  /// In en, this message translates to:
  /// **'Key ingredients'**
  String get keyIngredients;

  /// No description provided for @aboutInstrument.
  ///
  /// In en, this message translates to:
  /// **'About the instrument'**
  String get aboutInstrument;

  /// No description provided for @aboutMartialArt.
  ///
  /// In en, this message translates to:
  /// **'About the martial art'**
  String get aboutMartialArt;

  /// No description provided for @discipline.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get discipline;

  /// No description provided for @techniques.
  ///
  /// In en, this message translates to:
  /// **'Techniques'**
  String get techniques;

  /// No description provided for @aboutLiterature.
  ///
  /// In en, this message translates to:
  /// **'About the work'**
  String get aboutLiterature;

  /// No description provided for @literaryForm.
  ///
  /// In en, this message translates to:
  /// **'Form'**
  String get literaryForm;

  /// No description provided for @writtenIn.
  ///
  /// In en, this message translates to:
  /// **'Written in'**
  String get writtenIn;

  /// No description provided for @notableWorks.
  ///
  /// In en, this message translates to:
  /// **'Notable works'**
  String get notableWorks;

  /// No description provided for @aboutCustom.
  ///
  /// In en, this message translates to:
  /// **'About the custom'**
  String get aboutCustom;

  /// No description provided for @practiceType.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get practiceType;

  /// No description provided for @whenPracticed.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get whenPracticed;

  /// No description provided for @meaning.
  ///
  /// In en, this message translates to:
  /// **'Meaning'**
  String get meaning;

  /// No description provided for @howItsDone.
  ///
  /// In en, this message translates to:
  /// **'How it\'s done'**
  String get howItsDone;

  /// No description provided for @instrumentFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get instrumentFamily;

  /// No description provided for @ensemble.
  ///
  /// In en, this message translates to:
  /// **'Ensemble'**
  String get ensemble;

  /// No description provided for @howPlayed.
  ///
  /// In en, this message translates to:
  /// **'How it\'s played'**
  String get howPlayed;

  /// No description provided for @madeFrom.
  ///
  /// In en, this message translates to:
  /// **'Made from'**
  String get madeFrom;

  /// No description provided for @detailPlaceholderTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose something to explore'**
  String get detailPlaceholderTitle;

  /// No description provided for @detailPlaceholderMessage.
  ///
  /// In en, this message translates to:
  /// **'Its story will appear here.'**
  String get detailPlaceholderMessage;

  /// No description provided for @aboutTitle.
  ///
  /// In en, this message translates to:
  /// **'About & credits'**
  String get aboutTitle;

  /// No description provided for @aboutSubtitle.
  ///
  /// In en, this message translates to:
  /// **'អំពីកម្មវិធី'**
  String get aboutSubtitle;

  /// No description provided for @aboutVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String aboutVersion(Object version);

  /// No description provided for @aboutText.
  ///
  /// In en, this message translates to:
  /// **'A pocket guide to Cambodian heritage: {count} cultural treasures with real photos, in English and Khmer. Free, with no ads, accounts or tracking.'**
  String aboutText(int count);

  /// No description provided for @aboutMadeBy.
  ///
  /// In en, this message translates to:
  /// **'Made by EanglyEn · Project on GitHub'**
  String get aboutMadeBy;

  /// No description provided for @privacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacyTitle;

  /// No description provided for @privacySummary.
  ///
  /// In en, this message translates to:
  /// **'The app collects no personal information unless you choose to sign in. Without signing in, your wishlist, progress and settings stay on your phone. If you sign in with Google, your name, email address, wishlist, learned items and best quiz score are stored in your account (Google Firebase) so they can sync; you can delete the account at any time in Settings. Photos are built into the app; the internet is used for map tiles from OpenStreetMap. Song search sends your search words to YouTube, and songs play in YouTube\'s own player (YouTube Terms of Service and Google Privacy Policy apply).'**
  String get privacySummary;

  /// No description provided for @privacyReadFull.
  ///
  /// In en, this message translates to:
  /// **'Read the full privacy policy'**
  String get privacyReadFull;

  /// No description provided for @photoCreditsTitle.
  ///
  /// In en, this message translates to:
  /// **'Photo credits'**
  String get photoCreditsTitle;

  /// No description provided for @photoCreditsNote.
  ///
  /// In en, this message translates to:
  /// **'Photos from Wikimedia Commons, built into the app and used under their licences. Tap one to see its source.'**
  String get photoCreditsNote;

  /// No description provided for @librariesTitle.
  ///
  /// In en, this message translates to:
  /// **'Open-source libraries'**
  String get librariesTitle;

  /// No description provided for @librariesLicense.
  ///
  /// In en, this message translates to:
  /// **'All under the Apache License 2.0.'**
  String get librariesLicense;

  /// No description provided for @mapDataCredit.
  ///
  /// In en, this message translates to:
  /// **'Map data © OpenStreetMap contributors'**
  String get mapDataCredit;

  /// No description provided for @shareFooter.
  ///
  /// In en, this message translates to:
  /// **'Khmer Culture Explorer · វប្បធម៌ខ្មែរ'**
  String get shareFooter;

  /// No description provided for @shareItem.
  ///
  /// In en, this message translates to:
  /// **'Share {title}'**
  String shareItem(Object title);

  /// No description provided for @openInMaps.
  ///
  /// In en, this message translates to:
  /// **'Open in Maps'**
  String get openInMaps;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @learned.
  ///
  /// In en, this message translates to:
  /// **'Learned'**
  String get learned;

  /// No description provided for @markAsLearned.
  ///
  /// In en, this message translates to:
  /// **'Mark as learned'**
  String get markAsLearned;

  /// No description provided for @tileLearned.
  ///
  /// In en, this message translates to:
  /// **'{category} · {count} learned'**
  String tileLearned(Object category, int count);

  /// No description provided for @moreToDiscover.
  ///
  /// In en, this message translates to:
  /// **'More to discover'**
  String get moreToDiscover;

  /// No description provided for @moreToDiscoverSubtitle.
  ///
  /// In en, this message translates to:
  /// **'ស្វែងយល់បន្ថែម'**
  String get moreToDiscoverSubtitle;

  /// No description provided for @quizTitle.
  ///
  /// In en, this message translates to:
  /// **'Quiz'**
  String get quizTitle;

  /// No description provided for @quizSubtitle.
  ///
  /// In en, this message translates to:
  /// **'សំណួរ'**
  String get quizSubtitle;

  /// No description provided for @quizTeaser.
  ///
  /// In en, this message translates to:
  /// **'10 questions: guess the photo, the category and the Khmer name'**
  String get quizTeaser;

  /// No description provided for @quizProgress.
  ///
  /// In en, this message translates to:
  /// **'Question {current} of {total}'**
  String quizProgress(int current, int total);

  /// No description provided for @quizQPhoto.
  ///
  /// In en, this message translates to:
  /// **'What is this?'**
  String get quizQPhoto;

  /// No description provided for @quizQCategory.
  ///
  /// In en, this message translates to:
  /// **'Which category is {title} in?'**
  String quizQCategory(Object title);

  /// No description provided for @quizQOtherName.
  ///
  /// In en, this message translates to:
  /// **'What is {title} called in Khmer?'**
  String quizQOtherName(Object title);

  /// No description provided for @quizRight.
  ///
  /// In en, this message translates to:
  /// **'Correct!'**
  String get quizRight;

  /// No description provided for @quizWrong.
  ///
  /// In en, this message translates to:
  /// **'Not quite'**
  String get quizWrong;

  /// No description provided for @quizNext.
  ///
  /// In en, this message translates to:
  /// **'Next question'**
  String get quizNext;

  /// No description provided for @quizSeeResults.
  ///
  /// In en, this message translates to:
  /// **'See my score'**
  String get quizSeeResults;

  /// No description provided for @quizScore.
  ///
  /// In en, this message translates to:
  /// **'You got {correct} of {total} right'**
  String quizScore(int correct, int total);

  /// No description provided for @quizBest.
  ///
  /// In en, this message translates to:
  /// **'Your best: {score}'**
  String quizBest(int score);

  /// No description provided for @quizPlayAgain.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get quizPlayAgain;

  /// No description provided for @mapTitle.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get mapTitle;

  /// No description provided for @mapSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count} places · ផែនទី'**
  String mapSubtitle(int count);

  /// No description provided for @mapTeaser.
  ///
  /// In en, this message translates to:
  /// **'Temples, villages and places on a map of Cambodia'**
  String get mapTeaser;

  /// No description provided for @phrasebookTitle.
  ///
  /// In en, this message translates to:
  /// **'Khmer phrases'**
  String get phrasebookTitle;

  /// No description provided for @phrasebookSubtitle.
  ///
  /// In en, this message translates to:
  /// **'ឃ្លាភាសាខ្មែរ'**
  String get phrasebookSubtitle;

  /// No description provided for @phrasebookTeaser.
  ///
  /// In en, this message translates to:
  /// **'Say hello, thank you and more, with pronunciation'**
  String get phrasebookTeaser;

  /// No description provided for @phrasebookNoVoice.
  ///
  /// In en, this message translates to:
  /// **'To hear the phrases, add a Khmer voice in your phone\'s text-to-speech settings.'**
  String get phrasebookNoVoice;

  /// No description provided for @phrasebookListen.
  ///
  /// In en, this message translates to:
  /// **'Listen: {phrase}'**
  String phrasebookListen(Object phrase);

  /// No description provided for @phrasesGreetings.
  ///
  /// In en, this message translates to:
  /// **'Greetings'**
  String get phrasesGreetings;

  /// No description provided for @phrasesPolite.
  ///
  /// In en, this message translates to:
  /// **'Polite words'**
  String get phrasesPolite;

  /// No description provided for @phrasesFoodShopping.
  ///
  /// In en, this message translates to:
  /// **'Food and shopping'**
  String get phrasesFoodShopping;

  /// No description provided for @phrasesGettingAround.
  ///
  /// In en, this message translates to:
  /// **'Getting around'**
  String get phrasesGettingAround;

  /// No description provided for @audioListen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get audioListen;

  /// No description provided for @audioHint.
  ///
  /// In en, this message translates to:
  /// **'Tap play to hear a recording'**
  String get audioHint;

  /// No description provided for @audioLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get audioLoading;

  /// No description provided for @audioPlaying.
  ///
  /// In en, this message translates to:
  /// **'Playing'**
  String get audioPlaying;

  /// No description provided for @audioError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t play the recording. Check your internet connection.'**
  String get audioError;

  /// No description provided for @audioPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get audioPlay;

  /// No description provided for @audioPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get audioPause;

  /// No description provided for @audioCredit.
  ///
  /// In en, this message translates to:
  /// **'Recording: {author} · {license}'**
  String audioCredit(Object author, Object license);

  /// No description provided for @songsTitle.
  ///
  /// In en, this message translates to:
  /// **'Khmer songs'**
  String get songsTitle;

  /// No description provided for @songsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'ចម្រៀងខ្មែរ'**
  String get songsSubtitle;

  /// No description provided for @songsTeaser.
  ///
  /// In en, this message translates to:
  /// **'Search and listen to Khmer songs'**
  String get songsTeaser;

  /// No description provided for @songsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search a song title or singer'**
  String get songsSearchHint;

  /// No description provided for @songsIntro.
  ///
  /// In en, this message translates to:
  /// **'Search by song title or singer, or tap a suggestion above. Songs play from YouTube.'**
  String get songsIntro;

  /// No description provided for @songsNoResults.
  ///
  /// In en, this message translates to:
  /// **'No songs found. Try other words.'**
  String get songsNoResults;

  /// No description provided for @songsNotSetUp.
  ///
  /// In en, this message translates to:
  /// **'Song search isn\'t set up in this version of the app.'**
  String get songsNotSetUp;

  /// No description provided for @songsQuotaExceeded.
  ///
  /// In en, this message translates to:
  /// **'Today\'s song searches are used up. Please try again tomorrow; searches you already made still work.'**
  String get songsQuotaExceeded;

  /// No description provided for @songsSearchFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t search. Check your internet connection and try again.'**
  String get songsSearchFailed;

  /// No description provided for @songsFromYoutube.
  ///
  /// In en, this message translates to:
  /// **'Results from YouTube'**
  String get songsFromYoutube;

  /// No description provided for @songsOpenInYoutube.
  ///
  /// In en, this message translates to:
  /// **'YouTube'**
  String get songsOpenInYoutube;

  /// No description provided for @songsClosePlayer.
  ///
  /// In en, this message translates to:
  /// **'Close player'**
  String get songsClosePlayer;

  /// No description provided for @listenOnYoutube.
  ///
  /// In en, this message translates to:
  /// **'Listen on YouTube'**
  String get listenOnYoutube;

  /// No description provided for @itemCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} item} other{{count} items}}'**
  String itemCount(int count);

  /// No description provided for @resultCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} result} other{{count} results}}'**
  String resultCount(int count);

  /// No description provided for @dayCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} day} other{{count} days}}'**
  String dayCount(int count);

  /// No description provided for @shortMonths1.
  ///
  /// In en, this message translates to:
  /// **'JAN'**
  String get shortMonths1;

  /// No description provided for @shortMonths2.
  ///
  /// In en, this message translates to:
  /// **'FEB'**
  String get shortMonths2;

  /// No description provided for @shortMonths3.
  ///
  /// In en, this message translates to:
  /// **'MAR'**
  String get shortMonths3;

  /// No description provided for @shortMonths4.
  ///
  /// In en, this message translates to:
  /// **'APR'**
  String get shortMonths4;

  /// No description provided for @shortMonths5.
  ///
  /// In en, this message translates to:
  /// **'MAY'**
  String get shortMonths5;

  /// No description provided for @shortMonths6.
  ///
  /// In en, this message translates to:
  /// **'JUN'**
  String get shortMonths6;

  /// No description provided for @shortMonths7.
  ///
  /// In en, this message translates to:
  /// **'JUL'**
  String get shortMonths7;

  /// No description provided for @shortMonths8.
  ///
  /// In en, this message translates to:
  /// **'AUG'**
  String get shortMonths8;

  /// No description provided for @shortMonths9.
  ///
  /// In en, this message translates to:
  /// **'SEP'**
  String get shortMonths9;

  /// No description provided for @shortMonths10.
  ///
  /// In en, this message translates to:
  /// **'OCT'**
  String get shortMonths10;

  /// No description provided for @shortMonths11.
  ///
  /// In en, this message translates to:
  /// **'NOV'**
  String get shortMonths11;

  /// No description provided for @shortMonths12.
  ///
  /// In en, this message translates to:
  /// **'DEC'**
  String get shortMonths12;
}

class _SDelegate extends LocalizationsDelegate<S> {
  const _SDelegate();

  @override
  Future<S> load(Locale locale) {
    return SynchronousFuture<S>(lookupS(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'km', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_SDelegate old) => false;
}

S lookupS(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return SEn();
    case 'km':
      return SKm();
    case 'zh':
      return SZh();
  }

  throw FlutterError(
    'S.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
