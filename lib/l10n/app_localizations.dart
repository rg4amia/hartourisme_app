import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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
  static const List<Locale> supportedLocales = <Locale>[Locale('fr')];

  /// No description provided for @appName.
  ///
  /// In fr, this message translates to:
  /// **'HAR Tourisme'**
  String get appName;

  /// No description provided for @tabExplore.
  ///
  /// In fr, this message translates to:
  /// **'Explorer'**
  String get tabExplore;

  /// No description provided for @tabProfile.
  ///
  /// In fr, this message translates to:
  /// **'Profil'**
  String get tabProfile;

  /// No description provided for @exploreTitle.
  ///
  /// In fr, this message translates to:
  /// **'Les logements arrivent bientôt'**
  String get exploreTitle;

  /// No description provided for @exploreBody.
  ///
  /// In fr, this message translates to:
  /// **'Vous pourrez chercher un studio, un appartement ou une villa et le visiter en 360°.'**
  String get exploreBody;

  /// No description provided for @profileGuestTitle.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous pour réserver'**
  String get profileGuestTitle;

  /// No description provided for @profileGuestBody.
  ///
  /// In fr, this message translates to:
  /// **'Vous pouvez parcourir les logements sans compte. Un compte est nécessaire pour réserver et écrire aux hôtes.'**
  String get profileGuestBody;

  /// No description provided for @login.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get login;

  /// No description provided for @register.
  ///
  /// In fr, this message translates to:
  /// **'Créer un compte'**
  String get register;

  /// No description provided for @logout.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter'**
  String get logout;

  /// No description provided for @email.
  ///
  /// In fr, this message translates to:
  /// **'Adresse e-mail'**
  String get email;

  /// No description provided for @password.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get password;

  /// No description provided for @passwordHelp.
  ///
  /// In fr, this message translates to:
  /// **'8 caractères au minimum'**
  String get passwordHelp;

  /// No description provided for @showPassword.
  ///
  /// In fr, this message translates to:
  /// **'Afficher le mot de passe'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In fr, this message translates to:
  /// **'Masquer le mot de passe'**
  String get hidePassword;

  /// No description provided for @firstName.
  ///
  /// In fr, this message translates to:
  /// **'Prénom'**
  String get firstName;

  /// No description provided for @lastName.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get lastName;

  /// No description provided for @forgotPassword.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié ?'**
  String get forgotPassword;

  /// No description provided for @forgotTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié'**
  String get forgotTitle;

  /// No description provided for @forgotBody.
  ///
  /// In fr, this message translates to:
  /// **'Indiquez votre adresse e-mail. Nous vous enverrons un lien pour choisir un nouveau mot de passe.'**
  String get forgotBody;

  /// No description provided for @forgotSend.
  ///
  /// In fr, this message translates to:
  /// **'Recevoir le lien'**
  String get forgotSend;

  /// No description provided for @forgotSent.
  ///
  /// In fr, this message translates to:
  /// **'Si un compte existe avec cette adresse, un e-mail vient d\'être envoyé.'**
  String get forgotSent;

  /// No description provided for @verifyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Confirmez votre e-mail'**
  String get verifyTitle;

  /// No description provided for @verifyBody.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez le code à 6 chiffres envoyé à {email}.'**
  String verifyBody(String email);

  /// No description provided for @verifyCode.
  ///
  /// In fr, this message translates to:
  /// **'Code à 6 chiffres'**
  String get verifyCode;

  /// No description provided for @verifySubmit.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer'**
  String get verifySubmit;

  /// No description provided for @verifyResend.
  ///
  /// In fr, this message translates to:
  /// **'Renvoyer le code'**
  String get verifyResend;

  /// No description provided for @verifyResendIn.
  ///
  /// In fr, this message translates to:
  /// **'Renvoyer le code dans {seconds} s'**
  String verifyResendIn(int seconds);

  /// No description provided for @verifyResent.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau code envoyé.'**
  String get verifyResent;

  /// No description provided for @verifyLater.
  ///
  /// In fr, this message translates to:
  /// **'Plus tard'**
  String get verifyLater;

  /// No description provided for @emailUnverified.
  ///
  /// In fr, this message translates to:
  /// **'Adresse e-mail à confirmer'**
  String get emailUnverified;

  /// No description provided for @emailVerified.
  ///
  /// In fr, this message translates to:
  /// **'Adresse e-mail confirmée'**
  String get emailVerified;

  /// No description provided for @roleGuest.
  ///
  /// In fr, this message translates to:
  /// **'Voyageur'**
  String get roleGuest;

  /// No description provided for @roleHost.
  ///
  /// In fr, this message translates to:
  /// **'Voyageur et hôte'**
  String get roleHost;

  /// No description provided for @fieldRequired.
  ///
  /// In fr, this message translates to:
  /// **'Ce champ est obligatoire.'**
  String get fieldRequired;

  /// No description provided for @emailInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Vérifiez cette adresse e-mail.'**
  String get emailInvalid;

  /// No description provided for @passwordTooShort.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez au moins 8 caractères.'**
  String get passwordTooShort;

  /// No description provided for @codeInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Le code comporte 6 chiffres.'**
  String get codeInvalid;

  /// No description provided for @errorNetwork.
  ///
  /// In fr, this message translates to:
  /// **'Pas de connexion. Vérifiez votre réseau, puis réessayez.'**
  String get errorNetwork;

  /// No description provided for @errorSession.
  ///
  /// In fr, this message translates to:
  /// **'Votre session a expiré. Reconnectez-vous.'**
  String get errorSession;

  /// No description provided for @errorTooMany.
  ///
  /// In fr, this message translates to:
  /// **'Trop de tentatives. Patientez une minute avant de réessayer.'**
  String get errorTooMany;

  /// No description provided for @errorSuspended.
  ///
  /// In fr, this message translates to:
  /// **'Votre compte est suspendu. Contactez l\'assistance.'**
  String get errorSuspended;

  /// No description provided for @errorServer.
  ///
  /// In fr, this message translates to:
  /// **'Le service ne répond pas correctement. Réessayez dans un instant.'**
  String get errorServer;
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
      <String>['fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
