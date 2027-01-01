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

  /// No description provided for @errorEmailNotVerified.
  ///
  /// In fr, this message translates to:
  /// **'Confirmez d\'abord votre adresse e-mail.'**
  String get errorEmailNotVerified;

  /// No description provided for @errorNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Cet élément n\'est plus disponible.'**
  String get errorNotFound;

  /// No description provided for @errorConflict.
  ///
  /// In fr, this message translates to:
  /// **'Cette action n\'est plus possible. Actualisez la page.'**
  String get errorConflict;

  /// No description provided for @errorListingHasBookings.
  ///
  /// In fr, this message translates to:
  /// **'Cette annonce a des réservations : masquez-la au lieu de la supprimer.'**
  String get errorListingHasBookings;

  /// No description provided for @errorListingIncomplete.
  ///
  /// In fr, this message translates to:
  /// **'Complétez l\'annonce avant de l\'envoyer.'**
  String get errorListingIncomplete;

  /// No description provided for @errorVerificationRequired.
  ///
  /// In fr, this message translates to:
  /// **'Envoyez vos pièces d\'identité avant de publier.'**
  String get errorVerificationRequired;

  /// No description provided for @offlineTitle.
  ///
  /// In fr, this message translates to:
  /// **'Pas de connexion'**
  String get offlineTitle;

  /// No description provided for @loadFailedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Chargement impossible'**
  String get loadFailedTitle;

  /// No description provided for @retry.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get retry;

  /// No description provided for @loading.
  ///
  /// In fr, this message translates to:
  /// **'Chargement'**
  String get loading;

  /// No description provided for @clear.
  ///
  /// In fr, this message translates to:
  /// **'Effacer'**
  String get clear;

  /// No description provided for @clearAll.
  ///
  /// In fr, this message translates to:
  /// **'Tout effacer'**
  String get clearAll;

  /// No description provided for @cancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get delete;

  /// No description provided for @save.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get save;

  /// No description provided for @increase.
  ///
  /// In fr, this message translates to:
  /// **'Augmenter'**
  String get increase;

  /// No description provided for @decrease.
  ///
  /// In fr, this message translates to:
  /// **'Diminuer'**
  String get decrease;

  /// No description provided for @mapAttribution.
  ///
  /// In fr, this message translates to:
  /// **'© les contributeurs d\'OpenStreetMap'**
  String get mapAttribution;

  /// No description provided for @destinationHint.
  ///
  /// In fr, this message translates to:
  /// **'Quartier, commune ou ville'**
  String get destinationHint;

  /// No description provided for @filters.
  ///
  /// In fr, this message translates to:
  /// **'Filtres'**
  String get filters;

  /// No description provided for @showMap.
  ///
  /// In fr, this message translates to:
  /// **'Voir la carte'**
  String get showMap;

  /// No description provided for @showList.
  ///
  /// In fr, this message translates to:
  /// **'Voir la liste'**
  String get showList;

  /// No description provided for @noResultsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucun logement trouvé'**
  String get noResultsTitle;

  /// No description provided for @noResultsBody.
  ///
  /// In fr, this message translates to:
  /// **'Essayez une autre zone, d\'autres dates ou moins de filtres.'**
  String get noResultsBody;

  /// No description provided for @filterDates.
  ///
  /// In fr, this message translates to:
  /// **'Arrivée et départ'**
  String get filterDates;

  /// No description provided for @filterAnyDates.
  ///
  /// In fr, this message translates to:
  /// **'Toutes les dates'**
  String get filterAnyDates;

  /// No description provided for @filterGuests.
  ///
  /// In fr, this message translates to:
  /// **'Voyageurs'**
  String get filterGuests;

  /// No description provided for @filterMaxPrice.
  ///
  /// In fr, this message translates to:
  /// **'Prix maximum par nuit (F CFA)'**
  String get filterMaxPrice;

  /// No description provided for @filterSort.
  ///
  /// In fr, this message translates to:
  /// **'Trier par'**
  String get filterSort;

  /// No description provided for @sortRecommended.
  ///
  /// In fr, this message translates to:
  /// **'Recommandés'**
  String get sortRecommended;

  /// No description provided for @sortCheapest.
  ///
  /// In fr, this message translates to:
  /// **'Prix croissant'**
  String get sortCheapest;

  /// No description provided for @sortDearest.
  ///
  /// In fr, this message translates to:
  /// **'Prix décroissant'**
  String get sortDearest;

  /// No description provided for @filterType.
  ///
  /// In fr, this message translates to:
  /// **'Type de logement'**
  String get filterType;

  /// No description provided for @showResults.
  ///
  /// In fr, this message translates to:
  /// **'Voir les logements'**
  String get showResults;

  /// No description provided for @amenities.
  ///
  /// In fr, this message translates to:
  /// **'Équipements'**
  String get amenities;

  /// No description provided for @description.
  ///
  /// In fr, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @availability.
  ///
  /// In fr, this message translates to:
  /// **'Disponibilités'**
  String get availability;

  /// No description provided for @availabilityHelp.
  ///
  /// In fr, this message translates to:
  /// **'Les jours grisés sont déjà pris.'**
  String get availabilityHelp;

  /// No description provided for @rules.
  ///
  /// In fr, this message translates to:
  /// **'Règlement et conditions'**
  String get rules;

  /// No description provided for @location.
  ///
  /// In fr, this message translates to:
  /// **'Emplacement'**
  String get location;

  /// No description provided for @approximateLocation.
  ///
  /// In fr, this message translates to:
  /// **'Zone approximative. L\'adresse exacte est communiquée après confirmation du séjour.'**
  String get approximateLocation;

  /// No description provided for @host.
  ///
  /// In fr, this message translates to:
  /// **'Votre hôte'**
  String get host;

  /// No description provided for @hostVerified.
  ///
  /// In fr, this message translates to:
  /// **'Identité vérifiée'**
  String get hostVerified;

  /// No description provided for @myListings.
  ///
  /// In fr, this message translates to:
  /// **'Mes annonces'**
  String get myListings;

  /// No description provided for @becomeHost.
  ///
  /// In fr, this message translates to:
  /// **'Proposer un logement'**
  String get becomeHost;

  /// No description provided for @addListing.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un logement'**
  String get addListing;

  /// No description provided for @noListingsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune annonce'**
  String get noListingsTitle;

  /// No description provided for @noListingsBody.
  ///
  /// In fr, this message translates to:
  /// **'Décrivez votre logement, ajoutez des photos, puis envoyez-le en validation.'**
  String get noListingsBody;

  /// No description provided for @confirmEmailFirst.
  ///
  /// In fr, this message translates to:
  /// **'Confirmez d\'abord votre adresse e-mail'**
  String get confirmEmailFirst;

  /// No description provided for @statusDraft.
  ///
  /// In fr, this message translates to:
  /// **'Brouillon'**
  String get statusDraft;

  /// No description provided for @statusPending.
  ///
  /// In fr, this message translates to:
  /// **'En cours de validation'**
  String get statusPending;

  /// No description provided for @statusRejected.
  ///
  /// In fr, this message translates to:
  /// **'À corriger'**
  String get statusRejected;

  /// No description provided for @statusOnline.
  ///
  /// In fr, this message translates to:
  /// **'En ligne'**
  String get statusOnline;

  /// No description provided for @statusHidden.
  ///
  /// In fr, this message translates to:
  /// **'Masquée'**
  String get statusHidden;

  /// No description provided for @pendingHelp.
  ///
  /// In fr, this message translates to:
  /// **'Notre équipe vérifie cette annonce. Elle sera visible dès son approbation.'**
  String get pendingHelp;

  /// No description provided for @listingVisible.
  ///
  /// In fr, this message translates to:
  /// **'Visible dans la recherche'**
  String get listingVisible;

  /// No description provided for @sectionPresentation.
  ///
  /// In fr, this message translates to:
  /// **'Présentation'**
  String get sectionPresentation;

  /// No description provided for @sectionPlace.
  ///
  /// In fr, this message translates to:
  /// **'Adresse et position'**
  String get sectionPlace;

  /// No description provided for @sectionPricing.
  ///
  /// In fr, this message translates to:
  /// **'Prix et capacité'**
  String get sectionPricing;

  /// No description provided for @sectionComfort.
  ///
  /// In fr, this message translates to:
  /// **'Équipements et règlement'**
  String get sectionComfort;

  /// No description provided for @sectionPhotos.
  ///
  /// In fr, this message translates to:
  /// **'Photos'**
  String get sectionPhotos;

  /// No description provided for @submitListing.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer en validation'**
  String get submitListing;

  /// No description provided for @deleteListing.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer l\'annonce'**
  String get deleteListing;

  /// No description provided for @deleteListingTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer cette annonce ?'**
  String get deleteListingTitle;

  /// No description provided for @deleteListingBody.
  ///
  /// In fr, this message translates to:
  /// **'L\'annonce et ses photos seront supprimées définitivement.'**
  String get deleteListingBody;

  /// No description provided for @missingTitle.
  ///
  /// In fr, this message translates to:
  /// **'titre à ajouter'**
  String get missingTitle;

  /// No description provided for @missingDescription.
  ///
  /// In fr, this message translates to:
  /// **'description à ajouter'**
  String get missingDescription;

  /// No description provided for @missingPrice.
  ///
  /// In fr, this message translates to:
  /// **'prix à indiquer'**
  String get missingPrice;

  /// No description provided for @missingAddress.
  ///
  /// In fr, this message translates to:
  /// **'adresse à compléter'**
  String get missingAddress;

  /// No description provided for @missingPosition.
  ///
  /// In fr, this message translates to:
  /// **'position à placer sur la carte'**
  String get missingPosition;

  /// No description provided for @missingPhotos.
  ///
  /// In fr, this message translates to:
  /// **'3 photos au minimum'**
  String get missingPhotos;

  /// No description provided for @listingTitle.
  ///
  /// In fr, this message translates to:
  /// **'Titre de l\'annonce'**
  String get listingTitle;

  /// No description provided for @listingTitleHelp.
  ///
  /// In fr, this message translates to:
  /// **'Exemple : Studio meublé, Riviera 3'**
  String get listingTitleHelp;

  /// No description provided for @roomType.
  ///
  /// In fr, this message translates to:
  /// **'Espace loué'**
  String get roomType;

  /// No description provided for @descriptionTooShort.
  ///
  /// In fr, this message translates to:
  /// **'Écrivez au moins 20 caractères.'**
  String get descriptionTooShort;

  /// No description provided for @city.
  ///
  /// In fr, this message translates to:
  /// **'Ville'**
  String get city;

  /// No description provided for @commune.
  ///
  /// In fr, this message translates to:
  /// **'Commune'**
  String get commune;

  /// No description provided for @district.
  ///
  /// In fr, this message translates to:
  /// **'Quartier'**
  String get district;

  /// No description provided for @streetAddress.
  ///
  /// In fr, this message translates to:
  /// **'Adresse ou repère'**
  String get streetAddress;

  /// No description provided for @addressPrivate.
  ///
  /// In fr, this message translates to:
  /// **'Jamais affichée dans la recherche'**
  String get addressPrivate;

  /// No description provided for @pinHelp.
  ///
  /// In fr, this message translates to:
  /// **'Touchez la carte pour placer le logement.'**
  String get pinHelp;

  /// No description provided for @pinPlaced.
  ///
  /// In fr, this message translates to:
  /// **'Logement placé. Touchez la carte pour corriger.'**
  String get pinPlaced;

  /// No description provided for @priceField.
  ///
  /// In fr, this message translates to:
  /// **'Prix par nuit (F CFA)'**
  String get priceField;

  /// No description provided for @cleaningFeeField.
  ///
  /// In fr, this message translates to:
  /// **'Frais de ménage (F CFA)'**
  String get cleaningFeeField;

  /// No description provided for @depositField.
  ///
  /// In fr, this message translates to:
  /// **'Caution (F CFA)'**
  String get depositField;

  /// No description provided for @bedrooms.
  ///
  /// In fr, this message translates to:
  /// **'Chambres'**
  String get bedrooms;

  /// No description provided for @beds.
  ///
  /// In fr, this message translates to:
  /// **'Lits'**
  String get beds;

  /// No description provided for @bathrooms.
  ///
  /// In fr, this message translates to:
  /// **'Salles de bain'**
  String get bathrooms;

  /// No description provided for @minimumNights.
  ///
  /// In fr, this message translates to:
  /// **'Nuits minimum'**
  String get minimumNights;

  /// No description provided for @cancellation.
  ///
  /// In fr, this message translates to:
  /// **'Annulation'**
  String get cancellation;

  /// No description provided for @instantBook.
  ///
  /// In fr, this message translates to:
  /// **'Réservation immédiate'**
  String get instantBook;

  /// No description provided for @instantBookHelp.
  ///
  /// In fr, this message translates to:
  /// **'Sans votre accord préalable'**
  String get instantBookHelp;

  /// No description provided for @photosHelp.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez entre 3 et 20 photos. Leur position GPS est retirée.'**
  String get photosHelp;

  /// No description provided for @choosePhotos.
  ///
  /// In fr, this message translates to:
  /// **'Choisir des photos'**
  String get choosePhotos;

  /// No description provided for @choosePhoto.
  ///
  /// In fr, this message translates to:
  /// **'Choisir une photo'**
  String get choosePhoto;

  /// No description provided for @takePhoto.
  ///
  /// In fr, this message translates to:
  /// **'Prendre une photo'**
  String get takePhoto;

  /// No description provided for @mainPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Principale'**
  String get mainPhoto;

  /// No description provided for @makeMainPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Mettre en photo principale'**
  String get makeMainPhoto;

  /// No description provided for @photoActions.
  ///
  /// In fr, this message translates to:
  /// **'Actions sur la photo'**
  String get photoActions;

  /// No description provided for @verifyIdentity.
  ///
  /// In fr, this message translates to:
  /// **'Vérifier mon identité'**
  String get verifyIdentity;

  /// No description provided for @verifyIdentityBody.
  ///
  /// In fr, this message translates to:
  /// **'Photographiez vos documents bien à plat, sans reflet. Seule notre équipe de vérification peut les consulter.'**
  String get verifyIdentityBody;

  /// No description provided for @idNumber.
  ///
  /// In fr, this message translates to:
  /// **'Numéro de la pièce d\'identité'**
  String get idNumber;

  /// No description provided for @idDocument.
  ///
  /// In fr, this message translates to:
  /// **'Pièce d\'identité'**
  String get idDocument;

  /// No description provided for @proofOfAddress.
  ///
  /// In fr, this message translates to:
  /// **'Justificatif de domicile'**
  String get proofOfAddress;

  /// No description provided for @photoReady.
  ///
  /// In fr, this message translates to:
  /// **'Photo prête'**
  String get photoReady;

  /// No description provided for @documentsMissing.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez les deux documents.'**
  String get documentsMissing;

  /// No description provided for @sendDocuments.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer mes documents'**
  String get sendDocuments;

  /// No description provided for @documentsSent.
  ///
  /// In fr, this message translates to:
  /// **'Documents envoyés. Nous les vérifions.'**
  String get documentsSent;

  /// No description provided for @identityApproved.
  ///
  /// In fr, this message translates to:
  /// **'Identité vérifiée'**
  String get identityApproved;

  /// No description provided for @identityApprovedBody.
  ///
  /// In fr, this message translates to:
  /// **'Vous pouvez publier vos logements.'**
  String get identityApprovedBody;

  /// No description provided for @identityPending.
  ///
  /// In fr, this message translates to:
  /// **'Vérification en cours'**
  String get identityPending;

  /// No description provided for @identityRejected.
  ///
  /// In fr, this message translates to:
  /// **'Documents refusés, à renvoyer'**
  String get identityRejected;

  /// No description provided for @identityNotSent.
  ///
  /// In fr, this message translates to:
  /// **'Nécessaire pour publier un logement'**
  String get identityNotSent;

  /// No description provided for @pricePerNight.
  ///
  /// In fr, this message translates to:
  /// **'{price} par nuit'**
  String pricePerNight(String price);

  /// No description provided for @ratingSummary.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{{rating}/5 · 1 avis} other{{rating}/5 · {count} avis}}'**
  String ratingSummary(String rating, int count);

  /// No description provided for @cleaningFeeLine.
  ///
  /// In fr, this message translates to:
  /// **'Frais de ménage : {amount}'**
  String cleaningFeeLine(String amount);

  /// No description provided for @depositLine.
  ///
  /// In fr, this message translates to:
  /// **'Caution : {amount}'**
  String depositLine(String amount);

  /// No description provided for @checkInLine.
  ///
  /// In fr, this message translates to:
  /// **'Arrivée à partir de {time}'**
  String checkInLine(String time);

  /// No description provided for @checkOutLine.
  ///
  /// In fr, this message translates to:
  /// **'Départ avant {time}'**
  String checkOutLine(String time);

  /// No description provided for @cancellationLine.
  ///
  /// In fr, this message translates to:
  /// **'Annulation : {policy}'**
  String cancellationLine(String policy);

  /// No description provided for @photoPosition.
  ///
  /// In fr, this message translates to:
  /// **'Photo {index} sur {count}'**
  String photoPosition(int index, int count);

  /// No description provided for @resultCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 logement} other{{count} logements}}'**
  String resultCount(int count);

  /// No description provided for @guestCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 voyageur} other{{count} voyageurs}}'**
  String guestCount(int count);

  /// No description provided for @bedCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 lit} other{{count} lits}}'**
  String bedCount(int count);

  /// No description provided for @bathroomCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 salle de bain} other{{count} salles de bain}}'**
  String bathroomCount(int count);

  /// No description provided for @minimumNightsLine.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 nuit minimum} other{{count} nuits minimum}}'**
  String minimumNightsLine(int count);

  /// No description provided for @sendingPhotos.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Envoi de la dernière photo} other{Envoi de {count} photos}}'**
  String sendingPhotos(int count);

  /// No description provided for @retryPhotos.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Renvoyer la photo} other{Renvoyer {count} photos}}'**
  String retryPhotos(int count);

  /// No description provided for @bedroomCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Sans chambre séparée} =1{1 chambre} other{{count} chambres}}'**
  String bedroomCount(int count);

  /// No description provided for @errorStorage.
  ///
  /// In fr, this message translates to:
  /// **'Le téléphone manque d\'espace de stockage.'**
  String get errorStorage;

  /// No description provided for @tour.
  ///
  /// In fr, this message translates to:
  /// **'Visite 360°'**
  String get tour;

  /// No description provided for @tourBadge.
  ///
  /// In fr, this message translates to:
  /// **'360°'**
  String get tourBadge;

  /// No description provided for @visitTour.
  ///
  /// In fr, this message translates to:
  /// **'Visiter en 360°'**
  String get visitTour;

  /// No description provided for @optional.
  ///
  /// In fr, this message translates to:
  /// **'Facultatif'**
  String get optional;

  /// No description provided for @closeTour.
  ///
  /// In fr, this message translates to:
  /// **'Fermer la visite'**
  String get closeTour;

  /// No description provided for @motionOn.
  ///
  /// In fr, this message translates to:
  /// **'Tourner avec le téléphone'**
  String get motionOn;

  /// No description provided for @motionOff.
  ///
  /// In fr, this message translates to:
  /// **'Tourner au doigt'**
  String get motionOff;

  /// No description provided for @openPlan.
  ///
  /// In fr, this message translates to:
  /// **'Plan et liste des pièces'**
  String get openPlan;

  /// No description provided for @seePhotos.
  ///
  /// In fr, this message translates to:
  /// **'Voir les photos'**
  String get seePhotos;

  /// No description provided for @tourSlow.
  ///
  /// In fr, this message translates to:
  /// **'La visite est lente. Vous pouvez revenir aux photos.'**
  String get tourSlow;

  /// No description provided for @tourUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Ce téléphone ne peut pas afficher la visite. Consultez les photos.'**
  String get tourUnavailable;

  /// No description provided for @tourIntro.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez une photo 360° par pièce, prise avec une caméra 360° ou une application qui en produit.'**
  String get tourIntro;

  /// No description provided for @captureGuide.
  ///
  /// In fr, this message translates to:
  /// **'Guide de prise de vue'**
  String get captureGuide;

  /// No description provided for @linksHelp.
  ///
  /// In fr, this message translates to:
  /// **'Touchez une pièce pour y placer les passages vers les autres.'**
  String get linksHelp;

  /// No description provided for @arrangePlan.
  ///
  /// In fr, this message translates to:
  /// **'Organiser le mini-plan'**
  String get arrangePlan;

  /// No description provided for @arrangePlanHelp.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez une pièce, puis touchez sa place sur le plan.'**
  String get arrangePlanHelp;

  /// No description provided for @addRoom.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une pièce'**
  String get addRoom;

  /// No description provided for @roomName.
  ///
  /// In fr, this message translates to:
  /// **'Nom de la pièce'**
  String get roomName;

  /// No description provided for @roomNameHelp.
  ///
  /// In fr, this message translates to:
  /// **'Exemple : Salon'**
  String get roomNameHelp;

  /// No description provided for @choosePanorama.
  ///
  /// In fr, this message translates to:
  /// **'Choisir la photo 360°'**
  String get choosePanorama;

  /// No description provided for @captureDate.
  ///
  /// In fr, this message translates to:
  /// **'Date de prise de vue'**
  String get captureDate;

  /// No description provided for @panoramaMissing.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez une photo 360°.'**
  String get panoramaMissing;

  /// No description provided for @sendRoom.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer la pièce'**
  String get sendRoom;

  /// No description provided for @deleteRoomBody.
  ///
  /// In fr, this message translates to:
  /// **'Sa photo et les passages qui y mènent seront supprimés.'**
  String get deleteRoomBody;

  /// No description provided for @placeLinkHelp.
  ///
  /// In fr, this message translates to:
  /// **'Tournez la photo et touchez une porte pour placer un passage. Touchez un passage pour le supprimer.'**
  String get placeLinkHelp;

  /// No description provided for @linkTarget.
  ///
  /// In fr, this message translates to:
  /// **'Où mène ce passage ?'**
  String get linkTarget;

  /// No description provided for @guideCamera.
  ///
  /// In fr, this message translates to:
  /// **'Utilisez une caméra 360° ou une application qui enregistre une photo 360° complète. Une photo panoramique ordinaire ne convient pas.'**
  String get guideCamera;

  /// No description provided for @guideTidy.
  ///
  /// In fr, this message translates to:
  /// **'Rangez la pièce et retirez les papiers, photos de famille et objets de valeur.'**
  String get guideTidy;

  /// No description provided for @guideCenter.
  ///
  /// In fr, this message translates to:
  /// **'Placez la caméra au centre de la pièce, à hauteur des yeux, sur un pied.'**
  String get guideCenter;

  /// No description provided for @guideLight.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrez les rideaux et allumez toutes les lumières.'**
  String get guideLight;

  /// No description provided for @guideHide.
  ///
  /// In fr, this message translates to:
  /// **'Déclenchez à distance et sortez de la pièce.'**
  String get guideHide;

  /// No description provided for @guideExport.
  ///
  /// In fr, this message translates to:
  /// **'Exportez la photo entière, deux fois plus large que haute, sans la recadrer.'**
  String get guideExport;

  /// No description provided for @guideReal.
  ///
  /// In fr, this message translates to:
  /// **'Montrez uniquement le logement loué, dans son état actuel. Notre équipe vérifie chaque visite.'**
  String get guideReal;

  /// No description provided for @capturedOn.
  ///
  /// In fr, this message translates to:
  /// **'Prise le {date}'**
  String capturedOn(String date);

  /// No description provided for @deleteRoomTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer « {name} » ?'**
  String deleteRoomTitle(String name);

  /// No description provided for @deleteLinkTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer le passage vers « {name} » ?'**
  String deleteLinkTitle(String name);

  /// No description provided for @linkCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun passage} =1{1 passage} other{{count} passages}}'**
  String linkCount(int count);

  /// No description provided for @tabTrips.
  ///
  /// In fr, this message translates to:
  /// **'Séjours'**
  String get tabTrips;

  /// No description provided for @reserve.
  ///
  /// In fr, this message translates to:
  /// **'Réserver'**
  String get reserve;

  /// No description provided for @booking.
  ///
  /// In fr, this message translates to:
  /// **'Réservation'**
  String get booking;

  /// No description provided for @chooseDates.
  ///
  /// In fr, this message translates to:
  /// **'Choisir les dates'**
  String get chooseDates;

  /// No description provided for @datesNotFree.
  ///
  /// In fr, this message translates to:
  /// **'Ces dates ne sont pas toutes libres. Choisissez une autre période.'**
  String get datesNotFree;

  /// No description provided for @fewerGuests.
  ///
  /// In fr, this message translates to:
  /// **'Un voyageur de moins'**
  String get fewerGuests;

  /// No description provided for @moreGuests.
  ///
  /// In fr, this message translates to:
  /// **'Un voyageur de plus'**
  String get moreGuests;

  /// No description provided for @priceAfterDates.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez vos dates pour voir le prix complet.'**
  String get priceAfterDates;

  /// No description provided for @cleaningFee.
  ///
  /// In fr, this message translates to:
  /// **'Frais de ménage'**
  String get cleaningFee;

  /// No description provided for @optionsTotal.
  ///
  /// In fr, this message translates to:
  /// **'Services'**
  String get optionsTotal;

  /// No description provided for @totalPrice.
  ///
  /// In fr, this message translates to:
  /// **'Total du séjour'**
  String get totalPrice;

  /// No description provided for @depositNow.
  ///
  /// In fr, this message translates to:
  /// **'Acompte, à payer dans l’application'**
  String get depositNow;

  /// No description provided for @balanceToHost.
  ///
  /// In fr, this message translates to:
  /// **'Solde, à régler à l’hôte'**
  String get balanceToHost;

  /// No description provided for @securityDeposit.
  ///
  /// In fr, this message translates to:
  /// **'Caution, à régler à l’hôte'**
  String get securityDeposit;

  /// No description provided for @securityDepositHelp.
  ///
  /// In fr, this message translates to:
  /// **'La caution n’est pas comprise dans le total. L’hôte vous la rend après le séjour.'**
  String get securityDepositHelp;

  /// No description provided for @messageToHost.
  ///
  /// In fr, this message translates to:
  /// **'Message pour l’hôte'**
  String get messageToHost;

  /// No description provided for @instantHelp.
  ///
  /// In fr, this message translates to:
  /// **'Les dates sont gardées 15 minutes, le temps de payer l’acompte.'**
  String get instantHelp;

  /// No description provided for @approvalHelp.
  ///
  /// In fr, this message translates to:
  /// **'L’hôte a 24 heures pour répondre. Vous ne payez qu’après son accord.'**
  String get approvalHelp;

  /// No description provided for @continueToPayment.
  ///
  /// In fr, this message translates to:
  /// **'Continuer vers le paiement'**
  String get continueToPayment;

  /// No description provided for @sendRequest.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer la demande'**
  String get sendRequest;

  /// No description provided for @optionIncluded.
  ///
  /// In fr, this message translates to:
  /// **'Compris'**
  String get optionIncluded;

  /// No description provided for @bookingPendingApproval.
  ///
  /// In fr, this message translates to:
  /// **'En attente de l’hôte'**
  String get bookingPendingApproval;

  /// No description provided for @bookingPendingPayment.
  ///
  /// In fr, this message translates to:
  /// **'Acompte à payer'**
  String get bookingPendingPayment;

  /// No description provided for @bookingPaidAwaitingHost.
  ///
  /// In fr, this message translates to:
  /// **'Payée, en attente de l’hôte'**
  String get bookingPaidAwaitingHost;

  /// No description provided for @bookingConfirmed.
  ///
  /// In fr, this message translates to:
  /// **'Confirmée'**
  String get bookingConfirmed;

  /// No description provided for @bookingCompleted.
  ///
  /// In fr, this message translates to:
  /// **'Terminée'**
  String get bookingCompleted;

  /// No description provided for @bookingCancelled.
  ///
  /// In fr, this message translates to:
  /// **'Annulée'**
  String get bookingCancelled;

  /// No description provided for @bookingExpired.
  ///
  /// In fr, this message translates to:
  /// **'Expirée'**
  String get bookingExpired;

  /// No description provided for @checkingPayment.
  ///
  /// In fr, this message translates to:
  /// **'Vérification du paiement… Si vous payez par mobile money, validez la demande sur votre téléphone.'**
  String get checkingPayment;

  /// No description provided for @checkPayment.
  ///
  /// In fr, this message translates to:
  /// **'J’ai payé, vérifier'**
  String get checkPayment;

  /// No description provided for @linkFailed.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d’ouvrir la page. Vérifiez qu’un navigateur est installé, puis réessayez.'**
  String get linkFailed;

  /// No description provided for @acceptRequest.
  ///
  /// In fr, this message translates to:
  /// **'Accepter'**
  String get acceptRequest;

  /// No description provided for @rejectRequest.
  ///
  /// In fr, this message translates to:
  /// **'Refuser'**
  String get rejectRequest;

  /// No description provided for @rejectTitle.
  ///
  /// In fr, this message translates to:
  /// **'Refuser cette demande ?'**
  String get rejectTitle;

  /// No description provided for @rejectReason.
  ///
  /// In fr, this message translates to:
  /// **'Motif (facultatif)'**
  String get rejectReason;

  /// No description provided for @openReceipt.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir le reçu'**
  String get openReceipt;

  /// No description provided for @withdrawRequest.
  ///
  /// In fr, this message translates to:
  /// **'Retirer ma demande'**
  String get withdrawRequest;

  /// No description provided for @withdrawTitle.
  ///
  /// In fr, this message translates to:
  /// **'Retirer cette demande ?'**
  String get withdrawTitle;

  /// No description provided for @withdrawBody.
  ///
  /// In fr, this message translates to:
  /// **'Les dates seront libérées. Si vous avez déjà payé, la réservation sera confirmée à la place.'**
  String get withdrawBody;

  /// No description provided for @keepBooking.
  ///
  /// In fr, this message translates to:
  /// **'Revenir'**
  String get keepBooking;

  /// No description provided for @refundPending.
  ///
  /// In fr, this message translates to:
  /// **'Votre paiement est arrivé trop tard : les dates ne sont plus libres. Notre équipe doit vous rembourser.'**
  String get refundPending;

  /// No description provided for @expiredHelp.
  ///
  /// In fr, this message translates to:
  /// **'Le délai est dépassé et les dates ont été libérées. Vous pouvez refaire une demande.'**
  String get expiredHelp;

  /// No description provided for @tripsGuestTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vos séjours'**
  String get tripsGuestTitle;

  /// No description provided for @tripsGuestBody.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous pour réserver et retrouver vos séjours.'**
  String get tripsGuestBody;

  /// No description provided for @noTripsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucun séjour'**
  String get noTripsTitle;

  /// No description provided for @noTripsBody.
  ///
  /// In fr, this message translates to:
  /// **'Vos demandes et vos réservations apparaîtront ici.'**
  String get noTripsBody;

  /// No description provided for @receivedBookings.
  ///
  /// In fr, this message translates to:
  /// **'Réservations reçues'**
  String get receivedBookings;

  /// No description provided for @noReceivedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune réservation'**
  String get noReceivedTitle;

  /// No description provided for @noReceivedBody.
  ///
  /// In fr, this message translates to:
  /// **'Les demandes de vos clients apparaîtront ici.'**
  String get noReceivedBody;

  /// No description provided for @refresh.
  ///
  /// In fr, this message translates to:
  /// **'Actualiser'**
  String get refresh;

  /// No description provided for @errorOwnListing.
  ///
  /// In fr, this message translates to:
  /// **'Vous ne pouvez pas réserver votre propre logement.'**
  String get errorOwnListing;

  /// No description provided for @errorTooManyPending.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez déjà 3 demandes en cours. Payez-en ou retirez-en une d’abord.'**
  String get errorTooManyPending;

  /// No description provided for @errorPriceChanged.
  ///
  /// In fr, this message translates to:
  /// **'Le prix vient de changer. Vérifiez le nouveau total avant de continuer.'**
  String get errorPriceChanged;

  /// No description provided for @errorBookingChanged.
  ///
  /// In fr, this message translates to:
  /// **'Cette réservation a changé d’état. Voici son état actuel.'**
  String get errorBookingChanged;

  /// No description provided for @errorPayment.
  ///
  /// In fr, this message translates to:
  /// **'Le service de paiement ne répond pas. Réessayez dans un instant.'**
  String get errorPayment;

  /// No description provided for @stayDates.
  ///
  /// In fr, this message translates to:
  /// **'Du {from} au {to}'**
  String stayDates(String from, String to);

  /// No description provided for @nightCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 nuit} other{{count} nuits}}'**
  String nightCount(int count);

  /// No description provided for @optionPerNight.
  ///
  /// In fr, this message translates to:
  /// **'{price} par nuit'**
  String optionPerNight(String price);

  /// No description provided for @optionPerGuest.
  ///
  /// In fr, this message translates to:
  /// **'{price} par voyageur'**
  String optionPerGuest(String price);

  /// No description provided for @optionPerGuestPerNight.
  ///
  /// In fr, this message translates to:
  /// **'{price} par voyageur et par nuit'**
  String optionPerGuestPerNight(String price);

  /// No description provided for @optionPerStay.
  ///
  /// In fr, this message translates to:
  /// **'{price} pour le séjour'**
  String optionPerStay(String price);

  /// No description provided for @guestName.
  ///
  /// In fr, this message translates to:
  /// **'Client : {name}'**
  String guestName(String name);

  /// No description provided for @payDeposit.
  ///
  /// In fr, this message translates to:
  /// **'Payer l’acompte de {amount}'**
  String payDeposit(String amount);

  /// No description provided for @hostReplyBefore.
  ///
  /// In fr, this message translates to:
  /// **'L’hôte doit répondre avant le {limit}. Vous ne payez rien pour l’instant.'**
  String hostReplyBefore(String limit);

  /// No description provided for @replyBefore.
  ///
  /// In fr, this message translates to:
  /// **'Répondez avant le {limit}, sinon la demande expire.'**
  String replyBefore(String limit);

  /// No description provided for @payBefore.
  ///
  /// In fr, this message translates to:
  /// **'Payez l’acompte avant le {limit} pour confirmer.'**
  String payBefore(String limit);

  /// No description provided for @guestPaysBefore.
  ///
  /// In fr, this message translates to:
  /// **'Le client doit payer l’acompte avant le {limit}.'**
  String guestPaysBefore(String limit);

  /// No description provided for @confirmedHelp.
  ///
  /// In fr, this message translates to:
  /// **'Votre séjour est confirmé. Réglez le solde de {amount} directement à l’hôte.'**
  String confirmedHelp(String amount);

  /// No description provided for @confirmedHostHelp.
  ///
  /// In fr, this message translates to:
  /// **'Le séjour est confirmé. Le client vous règle le solde de {amount}.'**
  String confirmedHostHelp(String amount);

  /// No description provided for @confirmEmail.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer mon adresse'**
  String get confirmEmail;

  /// No description provided for @loadMore.
  ///
  /// In fr, this message translates to:
  /// **'Voir la suite'**
  String get loadMore;

  /// No description provided for @tabMessages.
  ///
  /// In fr, this message translates to:
  /// **'Messages'**
  String get tabMessages;

  /// No description provided for @conversation.
  ///
  /// In fr, this message translates to:
  /// **'Conversation'**
  String get conversation;

  /// No description provided for @messagesGuestTitle.
  ///
  /// In fr, this message translates to:
  /// **'Vos messages'**
  String get messagesGuestTitle;

  /// No description provided for @messagesGuestBody.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous pour écrire aux hôtes.'**
  String get messagesGuestBody;

  /// No description provided for @noMessagesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucun message'**
  String get noMessagesTitle;

  /// No description provided for @noMessagesBody.
  ///
  /// In fr, this message translates to:
  /// **'Écrivez à un hôte depuis la fiche de son logement.'**
  String get noMessagesBody;

  /// No description provided for @startConversation.
  ///
  /// In fr, this message translates to:
  /// **'Écrivez le premier message.'**
  String get startConversation;

  /// No description provided for @yourMessage.
  ///
  /// In fr, this message translates to:
  /// **'Votre message'**
  String get yourMessage;

  /// No description provided for @send.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer'**
  String get send;

  /// No description provided for @read.
  ///
  /// In fr, this message translates to:
  /// **'Lu'**
  String get read;

  /// No description provided for @contactsMasked.
  ///
  /// In fr, this message translates to:
  /// **'Avant le paiement, les numéros de téléphone et les e-mails sont masqués.'**
  String get contactsMasked;

  /// No description provided for @writeToHost.
  ///
  /// In fr, this message translates to:
  /// **'Écrire à l’hôte'**
  String get writeToHost;

  /// No description provided for @writeToGuest.
  ///
  /// In fr, this message translates to:
  /// **'Écrire au client'**
  String get writeToGuest;

  /// No description provided for @reviews.
  ///
  /// In fr, this message translates to:
  /// **'Avis'**
  String get reviews;

  /// No description provided for @leaveReview.
  ///
  /// In fr, this message translates to:
  /// **'Donner mon avis'**
  String get leaveReview;

  /// No description provided for @yourReview.
  ///
  /// In fr, this message translates to:
  /// **'Votre avis'**
  String get yourReview;

  /// No description provided for @publish.
  ///
  /// In fr, this message translates to:
  /// **'Publier'**
  String get publish;

  /// No description provided for @favorites.
  ///
  /// In fr, this message translates to:
  /// **'Mes favoris'**
  String get favorites;

  /// No description provided for @addFavorite.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter aux favoris'**
  String get addFavorite;

  /// No description provided for @removeFavorite.
  ///
  /// In fr, this message translates to:
  /// **'Retirer des favoris'**
  String get removeFavorite;

  /// No description provided for @favoriteFailed.
  ///
  /// In fr, this message translates to:
  /// **'Le favori n’a pas été enregistré.'**
  String get favoriteFailed;

  /// No description provided for @noFavoritesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucun favori'**
  String get noFavoritesTitle;

  /// No description provided for @noFavoritesBody.
  ///
  /// In fr, this message translates to:
  /// **'Touchez le cœur d’une annonce pour la retrouver ici.'**
  String get noFavoritesBody;

  /// No description provided for @reportProblem.
  ///
  /// In fr, this message translates to:
  /// **'Signaler un problème'**
  String get reportProblem;

  /// No description provided for @reportSent.
  ///
  /// In fr, this message translates to:
  /// **'Signalement envoyé. Notre équipe vous recontacte.'**
  String get reportSent;

  /// No description provided for @reportReason.
  ///
  /// In fr, this message translates to:
  /// **'Motif'**
  String get reportReason;

  /// No description provided for @reportDetails.
  ///
  /// In fr, this message translates to:
  /// **'Décrivez le problème'**
  String get reportDetails;

  /// No description provided for @reasonListing.
  ///
  /// In fr, this message translates to:
  /// **'Logement non conforme'**
  String get reasonListing;

  /// No description provided for @reasonAccess.
  ///
  /// In fr, this message translates to:
  /// **'Accès au logement'**
  String get reasonAccess;

  /// No description provided for @reasonPayment.
  ///
  /// In fr, this message translates to:
  /// **'Paiement, caution ou solde'**
  String get reasonPayment;

  /// No description provided for @reasonBehaviour.
  ///
  /// In fr, this message translates to:
  /// **'Comportement'**
  String get reasonBehaviour;

  /// No description provided for @reasonOther.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get reasonOther;

  /// No description provided for @errorReviewNotAllowed.
  ///
  /// In fr, this message translates to:
  /// **'Un avis se laisse une seule fois, après le séjour.'**
  String get errorReviewNotAllowed;

  /// No description provided for @errorReportPending.
  ///
  /// In fr, this message translates to:
  /// **'Un signalement est déjà en cours pour cette réservation.'**
  String get errorReportPending;

  /// No description provided for @starCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 étoile} other{{count} étoiles}}'**
  String starCount(int count);

  /// No description provided for @minimumCharacters.
  ///
  /// In fr, this message translates to:
  /// **'{count} caractères au moins'**
  String minimumCharacters(int count);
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
