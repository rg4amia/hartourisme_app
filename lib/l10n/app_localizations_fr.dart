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
  String get exploreTitle => 'Les logements arrivent bientôt';

  @override
  String get exploreBody =>
      'Vous pourrez chercher un studio, un appartement ou une villa et le visiter en 360°.';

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
}
