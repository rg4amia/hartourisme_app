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

  @override
  String get errorStorage => 'Le téléphone manque d\'espace de stockage.';

  @override
  String get tour => 'Visite 360°';

  @override
  String get tourBadge => '360°';

  @override
  String get visitTour => 'Visiter en 360°';

  @override
  String get optional => 'Facultatif';

  @override
  String get closeTour => 'Fermer la visite';

  @override
  String get motionOn => 'Tourner avec le téléphone';

  @override
  String get motionOff => 'Tourner au doigt';

  @override
  String get openPlan => 'Plan et liste des pièces';

  @override
  String get seePhotos => 'Voir les photos';

  @override
  String get tourSlow => 'La visite est lente. Vous pouvez revenir aux photos.';

  @override
  String get tourUnavailable =>
      'Ce téléphone ne peut pas afficher la visite. Consultez les photos.';

  @override
  String get tourIntro =>
      'Ajoutez une photo 360° par pièce, prise avec une caméra 360° ou une application qui en produit.';

  @override
  String get captureGuide => 'Guide de prise de vue';

  @override
  String get linksHelp =>
      'Touchez une pièce pour y placer les passages vers les autres.';

  @override
  String get arrangePlan => 'Organiser le mini-plan';

  @override
  String get arrangePlanHelp =>
      'Choisissez une pièce, puis touchez sa place sur le plan.';

  @override
  String get addRoom => 'Ajouter une pièce';

  @override
  String get roomName => 'Nom de la pièce';

  @override
  String get roomNameHelp => 'Exemple : Salon';

  @override
  String get choosePanorama => 'Choisir la photo 360°';

  @override
  String get captureDate => 'Date de prise de vue';

  @override
  String get panoramaMissing => 'Choisissez une photo 360°.';

  @override
  String get sendRoom => 'Envoyer la pièce';

  @override
  String get deleteRoomBody =>
      'Sa photo et les passages qui y mènent seront supprimés.';

  @override
  String get placeLinkHelp =>
      'Tournez la photo et touchez une porte pour placer un passage. Touchez un passage pour le supprimer.';

  @override
  String get linkTarget => 'Où mène ce passage ?';

  @override
  String get guideCamera =>
      'Utilisez une caméra 360° ou une application qui enregistre une photo 360° complète. Une photo panoramique ordinaire ne convient pas.';

  @override
  String get guideTidy =>
      'Rangez la pièce et retirez les papiers, photos de famille et objets de valeur.';

  @override
  String get guideCenter =>
      'Placez la caméra au centre de la pièce, à hauteur des yeux, sur un pied.';

  @override
  String get guideLight => 'Ouvrez les rideaux et allumez toutes les lumières.';

  @override
  String get guideHide => 'Déclenchez à distance et sortez de la pièce.';

  @override
  String get guideExport =>
      'Exportez la photo entière, deux fois plus large que haute, sans la recadrer.';

  @override
  String get guideReal =>
      'Montrez uniquement le logement loué, dans son état actuel. Notre équipe vérifie chaque visite.';

  @override
  String capturedOn(String date) {
    return 'Prise le $date';
  }

  @override
  String deleteRoomTitle(String name) {
    return 'Supprimer « $name » ?';
  }

  @override
  String deleteLinkTitle(String name) {
    return 'Supprimer le passage vers « $name » ?';
  }

  @override
  String linkCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count passages',
      one: '1 passage',
      zero: 'Aucun passage',
    );
    return '$_temp0';
  }

  @override
  String get tabTrips => 'Séjours';

  @override
  String get reserve => 'Réserver';

  @override
  String get booking => 'Réservation';

  @override
  String get chooseDates => 'Choisir les dates';

  @override
  String get datesNotFree =>
      'Ces dates ne sont pas toutes libres. Choisissez une autre période.';

  @override
  String get fewerGuests => 'Un voyageur de moins';

  @override
  String get moreGuests => 'Un voyageur de plus';

  @override
  String get priceAfterDates =>
      'Choisissez vos dates pour voir le prix complet.';

  @override
  String get cleaningFee => 'Frais de ménage';

  @override
  String get optionsTotal => 'Services';

  @override
  String get totalPrice => 'Total du séjour';

  @override
  String get depositNow => 'Acompte, à payer dans l’application';

  @override
  String get balanceToHost => 'Solde, à régler à l’hôte';

  @override
  String get securityDeposit => 'Caution, à régler à l’hôte';

  @override
  String get securityDepositHelp =>
      'La caution n’est pas comprise dans le total. L’hôte vous la rend après le séjour.';

  @override
  String get messageToHost => 'Message pour l’hôte';

  @override
  String get instantHelp =>
      'Les dates sont gardées 15 minutes, le temps de payer l’acompte.';

  @override
  String get approvalHelp =>
      'L’hôte a 24 heures pour répondre. Vous ne payez qu’après son accord.';

  @override
  String get continueToPayment => 'Continuer vers le paiement';

  @override
  String get sendRequest => 'Envoyer la demande';

  @override
  String get optionIncluded => 'Compris';

  @override
  String get bookingPendingApproval => 'En attente de l’hôte';

  @override
  String get bookingPendingPayment => 'Acompte à payer';

  @override
  String get bookingPaidAwaitingHost => 'Payée, en attente de l’hôte';

  @override
  String get bookingConfirmed => 'Confirmée';

  @override
  String get bookingCompleted => 'Terminée';

  @override
  String get bookingCancelled => 'Annulée';

  @override
  String get bookingExpired => 'Expirée';

  @override
  String get checkingPayment =>
      'Vérification du paiement… Si vous payez par mobile money, validez la demande sur votre téléphone.';

  @override
  String get checkPayment => 'J’ai payé, vérifier';

  @override
  String get linkFailed =>
      'Impossible d’ouvrir la page. Vérifiez qu’un navigateur est installé, puis réessayez.';

  @override
  String get acceptRequest => 'Accepter';

  @override
  String get rejectRequest => 'Refuser';

  @override
  String get rejectTitle => 'Refuser cette demande ?';

  @override
  String get rejectReason => 'Motif (facultatif)';

  @override
  String get openReceipt => 'Ouvrir le reçu';

  @override
  String get withdrawRequest => 'Retirer ma demande';

  @override
  String get withdrawTitle => 'Retirer cette demande ?';

  @override
  String get withdrawBody =>
      'Les dates seront libérées. Si vous avez déjà payé, la réservation sera confirmée à la place.';

  @override
  String get keepBooking => 'Revenir';

  @override
  String get refundPending =>
      'Votre paiement est arrivé trop tard : les dates ne sont plus libres. Notre équipe doit vous rembourser.';

  @override
  String get expiredHelp =>
      'Le délai est dépassé et les dates ont été libérées. Vous pouvez refaire une demande.';

  @override
  String get tripsGuestTitle => 'Vos séjours';

  @override
  String get tripsGuestBody =>
      'Connectez-vous pour réserver et retrouver vos séjours.';

  @override
  String get noTripsTitle => 'Aucun séjour';

  @override
  String get noTripsBody =>
      'Vos demandes et vos réservations apparaîtront ici.';

  @override
  String get receivedBookings => 'Réservations reçues';

  @override
  String get noReceivedTitle => 'Aucune réservation';

  @override
  String get noReceivedBody => 'Les demandes de vos clients apparaîtront ici.';

  @override
  String get refresh => 'Actualiser';

  @override
  String get errorOwnListing =>
      'Vous ne pouvez pas réserver votre propre logement.';

  @override
  String get errorTooManyPending =>
      'Vous avez déjà 3 demandes en cours. Payez-en ou retirez-en une d’abord.';

  @override
  String get errorPriceChanged =>
      'Le prix vient de changer. Vérifiez le nouveau total avant de continuer.';

  @override
  String get errorBookingChanged =>
      'Cette réservation a changé d’état. Voici son état actuel.';

  @override
  String get errorPayment =>
      'Le service de paiement ne répond pas. Réessayez dans un instant.';

  @override
  String stayDates(String from, String to) {
    return 'Du $from au $to';
  }

  @override
  String nightCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nuits',
      one: '1 nuit',
    );
    return '$_temp0';
  }

  @override
  String optionPerNight(String price) {
    return '$price par nuit';
  }

  @override
  String optionPerGuest(String price) {
    return '$price par voyageur';
  }

  @override
  String optionPerGuestPerNight(String price) {
    return '$price par voyageur et par nuit';
  }

  @override
  String optionPerStay(String price) {
    return '$price pour le séjour';
  }

  @override
  String guestName(String name) {
    return 'Client : $name';
  }

  @override
  String payDeposit(String amount) {
    return 'Payer l’acompte de $amount';
  }

  @override
  String hostReplyBefore(String limit) {
    return 'L’hôte doit répondre avant le $limit. Vous ne payez rien pour l’instant.';
  }

  @override
  String replyBefore(String limit) {
    return 'Répondez avant le $limit, sinon la demande expire.';
  }

  @override
  String payBefore(String limit) {
    return 'Payez l’acompte avant le $limit pour confirmer.';
  }

  @override
  String guestPaysBefore(String limit) {
    return 'Le client doit payer l’acompte avant le $limit.';
  }

  @override
  String confirmedHelp(String amount) {
    return 'Votre séjour est confirmé. Réglez le solde de $amount directement à l’hôte.';
  }

  @override
  String confirmedHostHelp(String amount) {
    return 'Le séjour est confirmé. Le client vous règle le solde de $amount.';
  }

  @override
  String get confirmEmail => 'Confirmer mon adresse';

  @override
  String get loadMore => 'Voir la suite';

  @override
  String get tabMessages => 'Messages';

  @override
  String get conversation => 'Conversation';

  @override
  String get messagesGuestTitle => 'Vos messages';

  @override
  String get messagesGuestBody => 'Connectez-vous pour écrire aux hôtes.';

  @override
  String get noMessagesTitle => 'Aucun message';

  @override
  String get noMessagesBody =>
      'Écrivez à un hôte depuis la fiche de son logement.';

  @override
  String get startConversation => 'Écrivez le premier message.';

  @override
  String get yourMessage => 'Votre message';

  @override
  String get send => 'Envoyer';

  @override
  String get read => 'Lu';

  @override
  String get contactsMasked =>
      'Avant le paiement, les numéros de téléphone et les e-mails sont masqués.';

  @override
  String get writeToHost => 'Écrire à l’hôte';

  @override
  String get writeToGuest => 'Écrire au client';

  @override
  String get reviews => 'Avis';

  @override
  String get leaveReview => 'Donner mon avis';

  @override
  String get yourReview => 'Votre avis';

  @override
  String get publish => 'Publier';

  @override
  String get favorites => 'Mes favoris';

  @override
  String get addFavorite => 'Ajouter aux favoris';

  @override
  String get removeFavorite => 'Retirer des favoris';

  @override
  String get favoriteFailed => 'Le favori n’a pas été enregistré.';

  @override
  String get noFavoritesTitle => 'Aucun favori';

  @override
  String get noFavoritesBody =>
      'Touchez le cœur d’une annonce pour la retrouver ici.';

  @override
  String get reportProblem => 'Signaler un problème';

  @override
  String get reportSent => 'Signalement envoyé. Notre équipe vous recontacte.';

  @override
  String get reportReason => 'Motif';

  @override
  String get reportDetails => 'Décrivez le problème';

  @override
  String get reasonListing => 'Logement non conforme';

  @override
  String get reasonAccess => 'Accès au logement';

  @override
  String get reasonPayment => 'Paiement, caution ou solde';

  @override
  String get reasonBehaviour => 'Comportement';

  @override
  String get reasonOther => 'Autre';

  @override
  String get errorReviewNotAllowed =>
      'Un avis se laisse une seule fois, après le séjour.';

  @override
  String get errorReportPending =>
      'Un signalement est déjà en cours pour cette réservation.';

  @override
  String starCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count étoiles',
      one: '1 étoile',
    );
    return '$_temp0';
  }

  @override
  String minimumCharacters(int count) {
    return '$count caractères au moins';
  }
}
