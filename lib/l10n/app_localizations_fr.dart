// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'HAR Tourisme';

  @override
  String get tabExplore => 'Explorer';

  @override
  String get tabProfile => 'Profil';

  @override
  String get profileGuestTitle => 'Connectez-vous pour réserver';

  @override
  String get profileGuestBody =>
      'Vous pouvez parcourir les logements sans compte. Un compte est nécessaire pour réserver et écrire aux hôtes.';

  @override
  String get login => 'Se connecter';

  @override
  String get register => 'Créer un compte';

  @override
  String get logout => 'Se déconnecter';

  @override
  String get email => 'Adresse e-mail';

  @override
  String get password => 'Mot de passe';

  @override
  String get passwordHelp => '8 caractères au minimum';

  @override
  String get showPassword => 'Afficher le mot de passe';

  @override
  String get hidePassword => 'Masquer le mot de passe';

  @override
  String get firstName => 'Prénom';

  @override
  String get lastName => 'Nom';

  @override
  String get forgotPassword => 'Mot de passe oublié ?';

  @override
  String get forgotTitle => 'Mot de passe oublié';

  @override
  String get forgotBody =>
      'Indiquez votre adresse e-mail. Nous vous enverrons un lien pour choisir un nouveau mot de passe.';

  @override
  String get forgotSend => 'Recevoir le lien';

  @override
  String get forgotSent =>
      'Si un compte existe avec cette adresse, un e-mail vient d\'être envoyé.';

  @override
  String get verifyTitle => 'Confirmez votre e-mail';

  @override
  String verifyBody(String email) {
    return 'Saisissez le code à 6 chiffres envoyé à $email.';
  }

  @override
  String get verifyCode => 'Code à 6 chiffres';

  @override
  String get verifySubmit => 'Confirmer';

  @override
  String get verifyResend => 'Renvoyer le code';

  @override
  String verifyResendIn(int seconds) {
    return 'Renvoyer le code dans $seconds s';
  }

  @override
  String get verifyResent => 'Nouveau code envoyé.';

  @override
  String get verifyLater => 'Plus tard';

  @override
  String get emailUnverified => 'Adresse e-mail à confirmer';

  @override
  String get emailVerified => 'Adresse e-mail confirmée';

  @override
  String get roleGuest => 'Voyageur';

  @override
  String get roleHost => 'Voyageur et hôte';

  @override
  String get fieldRequired => 'Ce champ est obligatoire.';

  @override
  String get emailInvalid => 'Vérifiez cette adresse e-mail.';

  @override
  String get passwordTooShort => 'Choisissez au moins 8 caractères.';

  @override
  String get codeInvalid => 'Le code comporte 6 chiffres.';

  @override
  String get errorNetwork =>
      'Pas de connexion. Vérifiez votre réseau, puis réessayez.';

  @override
  String get errorSession => 'Votre session a expiré. Reconnectez-vous.';

  @override
  String get errorTooMany =>
      'Trop de tentatives. Patientez une minute avant de réessayer.';

  @override
  String get errorSuspended =>
      'Votre compte est suspendu. Contactez l\'assistance.';

  @override
  String get errorServer =>
      'Le service ne répond pas correctement. Réessayez dans un instant.';

  @override
  String get errorEmailNotVerified =>
      'Confirmez d\'abord votre adresse e-mail.';

  @override
  String get errorNotFound => 'Cet élément n\'est plus disponible.';

  @override
  String get errorConflict =>
      'Cette action n\'est plus possible. Actualisez la page.';

  @override
  String get errorListingHasBookings =>
      'Cette annonce a des réservations : masquez-la au lieu de la supprimer.';

  @override
  String get errorListingIncomplete =>
      'Complétez l\'annonce avant de l\'envoyer.';

  @override
  String get errorVerificationRequired =>
      'Envoyez vos pièces d\'identité avant de publier.';

  @override
  String get offlineTitle => 'Pas de connexion';

  @override
  String get loadFailedTitle => 'Chargement impossible';

  @override
  String get retry => 'Réessayer';

  @override
  String get loading => 'Chargement';

  @override
  String get clear => 'Effacer';

  @override
  String get clearAll => 'Tout effacer';

  @override
  String get cancel => 'Annuler';

  @override
  String get delete => 'Supprimer';

  @override
  String get save => 'Enregistrer';

  @override
  String get increase => 'Augmenter';

  @override
  String get decrease => 'Diminuer';

  @override
  String get mapAttribution => '© les contributeurs d\'OpenStreetMap';

  @override
  String get destinationHint => 'Quartier, commune ou ville';

  @override
  String get filters => 'Filtres';

  @override
  String get showMap => 'Voir la carte';

  @override
  String get showList => 'Voir la liste';

  @override
  String get noResultsTitle => 'Aucun logement trouvé';

  @override
  String get noResultsBody =>
      'Essayez une autre zone, d\'autres dates ou moins de filtres.';

  @override
  String get filterDates => 'Arrivée et départ';

  @override
  String get filterAnyDates => 'Toutes les dates';

  @override
  String get filterGuests => 'Voyageurs';

  @override
  String get filterMaxPrice => 'Prix maximum par nuit (F CFA)';

  @override
  String get filterSort => 'Trier par';

  @override
  String get sortRecommended => 'Recommandés';

  @override
  String get sortCheapest => 'Prix croissant';

  @override
  String get sortDearest => 'Prix décroissant';

  @override
  String get filterType => 'Type de logement';

  @override
  String get showResults => 'Voir les logements';

  @override
  String get amenities => 'Équipements';

  @override
  String get description => 'Description';

  @override
  String get availability => 'Disponibilités';

  @override
  String get availabilityHelp => 'Les jours grisés sont déjà pris.';

  @override
  String get rules => 'Règlement et conditions';

  @override
  String get location => 'Emplacement';

  @override
  String get approximateLocation =>
      'Zone approximative. L\'adresse exacte est communiquée après confirmation du séjour.';

  @override
  String get host => 'Votre hôte';

  @override
  String get hostVerified => 'Identité vérifiée';

  @override
  String get myListings => 'Mes annonces';

  @override
  String get becomeHost => 'Proposer un logement';

  @override
  String get addListing => 'Ajouter un logement';

  @override
  String get noListingsTitle => 'Aucune annonce';

  @override
  String get noListingsBody =>
      'Décrivez votre logement, ajoutez des photos, puis envoyez-le en validation.';

  @override
  String get confirmEmailFirst => 'Confirmez d\'abord votre adresse e-mail';

  @override
  String get statusDraft => 'Brouillon';

  @override
  String get statusPending => 'En cours de validation';

  @override
  String get statusRejected => 'À corriger';

  @override
  String get statusOnline => 'En ligne';

  @override
  String get statusHidden => 'Masquée';

  @override
  String get pendingHelp =>
      'Notre équipe vérifie cette annonce. Elle sera visible dès son approbation.';

  @override
  String get listingVisible => 'Visible dans la recherche';

  @override
  String get sectionPresentation => 'Présentation';

  @override
  String get sectionPlace => 'Adresse et position';

  @override
  String get sectionPricing => 'Prix et capacité';

  @override
  String get sectionComfort => 'Équipements et règlement';

  @override
  String get sectionPhotos => 'Photos';

  @override
  String get submitListing => 'Envoyer en validation';

  @override
  String get deleteListing => 'Supprimer l\'annonce';

  @override
  String get deleteListingTitle => 'Supprimer cette annonce ?';

  @override
  String get deleteListingBody =>
      'L\'annonce et ses photos seront supprimées définitivement.';

  @override
  String get missingTitle => 'titre à ajouter';

  @override
  String get missingDescription => 'description à ajouter';

  @override
  String get missingPrice => 'prix à indiquer';

  @override
  String get missingAddress => 'adresse à compléter';

  @override
  String get missingPosition => 'position à placer sur la carte';

  @override
  String get missingPhotos => '3 photos au minimum';

  @override
  String get listingTitle => 'Titre de l\'annonce';

  @override
  String get listingTitleHelp => 'Exemple : Studio meublé, Riviera 3';

  @override
  String get roomType => 'Espace loué';

  @override
  String get descriptionTooShort => 'Écrivez au moins 20 caractères.';

  @override
  String get city => 'Ville';

  @override
  String get commune => 'Commune';

  @override
  String get district => 'Quartier';

  @override
  String get streetAddress => 'Adresse ou repère';

  @override
  String get addressPrivate => 'Jamais affichée dans la recherche';

  @override
  String get pinHelp => 'Touchez la carte pour placer le logement.';

  @override
  String get pinPlaced => 'Logement placé. Touchez la carte pour corriger.';

  @override
  String get priceField => 'Prix par nuit (F CFA)';

  @override
  String get cleaningFeeField => 'Frais de ménage (F CFA)';

  @override
  String get depositField => 'Caution (F CFA)';

  @override
  String get bedrooms => 'Chambres';

  @override
  String get beds => 'Lits';

  @override
  String get bathrooms => 'Salles de bain';

  @override
  String get minimumNights => 'Nuits minimum';

  @override
  String get cancellation => 'Annulation';

  @override
  String get instantBook => 'Réservation immédiate';

  @override
  String get instantBookHelp => 'Sans votre accord préalable';

  @override
  String get photosHelp =>
      'Ajoutez entre 3 et 20 photos. Leur position GPS est retirée.';

  @override
  String get choosePhotos => 'Choisir des photos';

  @override
  String get choosePhoto => 'Choisir une photo';

  @override
  String get takePhoto => 'Prendre une photo';

  @override
  String get mainPhoto => 'Principale';

  @override
  String get makeMainPhoto => 'Mettre en photo principale';

  @override
  String get photoActions => 'Actions sur la photo';

  @override
  String get verifyIdentity => 'Vérifier mon identité';

  @override
  String get verifyIdentityBody =>
      'Photographiez vos documents bien à plat, sans reflet. Seule notre équipe de vérification peut les consulter.';

  @override
  String get idNumber => 'Numéro de la pièce d\'identité';

  @override
  String get idDocument => 'Pièce d\'identité';

  @override
  String get proofOfAddress => 'Justificatif de domicile';

  @override
  String get photoReady => 'Photo prête';

  @override
  String get documentsMissing => 'Ajoutez les deux documents.';

  @override
  String get sendDocuments => 'Envoyer mes documents';

  @override
  String get documentsSent => 'Documents envoyés. Nous les vérifions.';

  @override
  String get identityApproved => 'Identité vérifiée';

  @override
  String get identityApprovedBody => 'Vous pouvez publier vos logements.';

  @override
  String get identityPending => 'Vérification en cours';

  @override
  String get identityRejected => 'Documents refusés, à renvoyer';

  @override
  String get identityNotSent => 'Nécessaire pour publier un logement';

  @override
  String pricePerNight(String price) {
    return '$price par nuit';
  }

  @override
  String ratingSummary(String rating, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$rating/5 · $count avis',
      one: '$rating/5 · 1 avis',
    );
    return '$_temp0';
  }

  @override
  String cleaningFeeLine(String amount) {
    return 'Frais de ménage : $amount';
  }

  @override
  String depositLine(String amount) {
    return 'Caution : $amount';
  }

  @override
  String checkInLine(String time) {
    return 'Arrivée à partir de $time';
  }

  @override
  String checkOutLine(String time) {
    return 'Départ avant $time';
  }

  @override
  String cancellationLine(String policy) {
    return 'Annulation : $policy';
  }

  @override
  String photoPosition(int index, int count) {
    return 'Photo $index sur $count';
  }

  @override
  String resultCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count logements',
      one: '1 logement',
    );
    return '$_temp0';
  }

  @override
  String guestCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count voyageurs',
      one: '1 voyageur',
    );
    return '$_temp0';
  }

  @override
  String bedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lits',
      one: '1 lit',
    );
    return '$_temp0';
  }

  @override
  String bathroomCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count salles de bain',
      one: '1 salle de bain',
    );
    return '$_temp0';
  }

  @override
  String minimumNightsLine(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nuits minimum',
      one: '1 nuit minimum',
    );
    return '$_temp0';
  }

  @override
  String sendingPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Envoi de $count photos',
      one: 'Envoi de la dernière photo',
    );
    return '$_temp0';
  }

  @override
  String retryPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Renvoyer $count photos',
      one: 'Renvoyer la photo',
    );
    return '$_temp0';
  }

  @override
  String bedroomCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count chambres',
      one: '1 chambre',
      zero: 'Sans chambre séparée',
    );
    return '$_temp0';
  }
}
