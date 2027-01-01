# Décisions

Une ligne par décision. On n'efface pas une décision remplacée : on change son statut et on renvoie vers la nouvelle.

## Produit

| N° | Date | Décision | Raison | Contrepartie | Statut |
|---|---|---|---|---|---|
| P1 | 31/12/2026 | Acompte égal à la commission, solde réglé à l'hôte | Pas de reversement à gérer | Litiges à l'arrivée, contournement possible | Validée |
| P2 | 31/12/2026 | Paystack | Déjà intégré ; couvre Wave, Orange, MTN | Pas de Moov | Validée |
| P3 | 31/12/2026 | Commission seule, taux unique, sans abonnement | Offre plus simple pour les hôtes | Abonnements en cours à éteindre proprement | Validée |
| P4 | 31/12/2026 | Le site web reste en service, sur la même base | Continuité ; back-office existant | Toute évolution doit servir les deux | Validée |
| P5 | 31/12/2026 | Sur approbation : paiement après l'accord de l'hôte, 24 h pour répondre | Aucun remboursement en cas de refus | Dates retenues sans paiement | Validée |
| P6 | 31/12/2026 | Après l'accord, 12 h pour payer ; les 15 minutes ne s'appliquent qu'à la réservation instantanée | Le client n'est pas forcément sur son téléphone quand l'hôte accepte | Dates retenues plus longtemps | Retenue au lancement de la phase 2 |
| P7 | 31/12/2026 | Caution réglée directement entre client et hôte | Cohérent avec P1 | Pas d'arbitrage financier par la plateforme | Retenue au lancement de la phase 2 |
| P8 | 01/01/2027 | Modifier le contenu d'une annonce approuvée la renvoie en validation, et la masque pendant ce temps | Éviter qu'une annonce change après contrôle | Plus de travail de modération | Retenue en phase 3, à confirmer |
| P9 | 01/01/2027 | 3 photos au minimum, 20 au maximum | Annonce utile sans envoi trop lourd | Seuil arbitraire | Retenue en phase 3, à confirmer |
| P10 | 01/01/2027 | Visite facultative, 12 pièces au maximum, contrôlée avec l'annonce | Poids borné, une seule validation | Ajouter une pièce masque l'annonce jusqu'à validation | Retenue en phase 4, à confirmer |
| P11 | 01/01/2027 | 3 demandes non payées au plus par client | Éviter qu'un compte bloque des dates | Un client très actif doit attendre | Validée |
| P12 | 01/01/2027 | Annulation après paiement : règles existantes conservées. Le client passe par l'équipe ; l'administrateur annule ; pénalité de 50 % du total à moins de 24 h de l'arrivée | Continuité avec le site | Travail manuel ; les politiques flexible, modérée et stricte sont affichées mais ne changent rien au calcul | Validée |
| P13 | 01/01/2027 | Sur le site aussi, le client paie après l'accord de l'hôte | Mêmes règles partout, pas de remboursement en cas de refus | Anciennes demandes déjà payées à traiter à la main | Validée |
| P14 | 01/01/2027 | On peut écrire à l'hôte avant de réserver ; numéros et e-mails masqués jusqu'à un paiement | Limiter le contournement de la commission | Contournable en écrivant les chiffres en lettres | Validée |
| P15 | 01/01/2027 | Remboursement fait à la main chez Paystack, puis saisi au back-office | Aucun argent ne part du logiciel | Double saisie ; un oubli fausse le journal | Validée |
| P16 | 01/01/2027 | Les favoris entrent en phase 6 | Au cahier des charges, absents du plan | | Validée |

## Technique

| N° | Date | Décision | Raison | Statut |
|---|---|---|---|---|
| T1 | 31/12/2026 | Ajouter l'API au projet Laravel existant | Métier et back-office déjà présents | Validée |
| T2 | 31/12/2026 | Migrations additives, sauvegarde avant déploiement | Données réelles en production | Validée |
| T3 | 31/12/2026 | Contrainte d'exclusion PostgreSQL contre les doubles réservations | Reste vraie même si le code se trompe | Codée, non déployée |
| T4 | 31/12/2026 | Pièces d'identité sur disque privé, accès admin journalisé | Elles étaient publiques | Codée, non déployée |
| T5 | 31/12/2026 | GetX, limité à `presentation` et aux bindings | Demandé ; la version stable date d'environ un an, on limite donc la dépendance | Validée |
| T6 | 31/12/2026 | `Result` en `sealed class`, sans paquet | Le langage suffit | Validée |
| T7 | 31/12/2026 | Laravel 13 dans une livraison séparée, avant le 24/02/2027 | Ne pas mêler correctifs urgents et montée de version | Proposée |
| T8 | 31/12/2026 | Jeton d'accès de 30 min, rafraîchissement de 60 jours à usage unique ; le rejouer après 30 s ferme la session | Limite l'effet d'un vol, sans déconnecter sur un réseau instable | Codée, non déployée |
| T9 | 31/12/2026 | Confirmation de l'e-mail par code à 6 chiffres dans l'application | Pas de lien à ouvrir hors de l'application | Codée, non déployée |
| T10 | 31/12/2026 | Laravel 12.78 et dépendances mises à jour sans attendre Laravel 13 | Une faille critique et des failles élevées corrigées | Codée, non déployée |
| T11 | 31/12/2026 | OTP par SMS : Orange SMS API, avec repli e-mail | Environ 7 F le SMS, contre près de 0,49 $ chez Twilio | **Proposée** : livraison MTN et Moov à tester |
| T12 | 01/01/2027 | Carte avec `flutter_map` et OpenStreetMap, adresse des tuiles configurable | Gratuit, sans clé dans l'application | Codée ; fournisseur à choisir avant la production |
| T13 | 01/01/2027 | Position publique arrondie au centième de degré | Le site publiait l'adresse et le point exacts | Codée, non déployée |
| T14 | 01/01/2027 | Photos redessinées par GD sur le serveur | Retire toutes les métadonnées, pas seulement le GPS | Codée, non déployée |
| T15 | 01/01/2027 | Pièces d'identité chiffrées avec `APP_KEY` | Un accès au disque ne suffit plus pour les lire | Codée, non déployée |
| T16 | 01/01/2027 | Lecteur 360° interne : un shader et une caméra en Dart, sans paquet | `panorama_viewer` 3.0.0 et `flutter_scene` demandent un Flutter plus récent que 3.44 | Codée ; mesurée le 01/01/2027 sur un itel S686LN (Android 15, 8 Go) avec une image de 4096 px : écart médian 16,7 ms, 95e centile 33,3 ms |
| T17 | 01/01/2027 | Trois tailles d'image par pièce, la plus lourde réservée aux bons réseaux et téléphones | Affichage rapide et poids maîtrisé | Codée, non déployée |
| T18 | 01/01/2027 | Pas de table `virtual_tours` : les pièces sont rattachées à l'annonce | Une visite par annonce, validée avec elle | Codée, non déployée |
| T19 | 01/01/2027 | La réservation est créée avant le paiement et porte la retenue des dates | Un seul endroit retient les dates ; plusieurs tentatives de paiement possibles | Codée, non déployée |
| T20 | 01/01/2027 | Chaque paiement de réservation est relu chez Paystack avant confirmation, même après un webhook signé | Exigence du cahier des charges | Codée, non déployée |
| T21 | 01/01/2027 | Page de paiement dans le navigateur (`url_launcher` 6.3), pas dans une WebView | L'application ne voit pas ce que le client saisit | Codée |
| T22 | 01/01/2027 | Un fil par logement et par client (`conversations`), commun au site et à l'application | Une question avant réservation n'a pas de réservation | Codée, non déployée |
| T23 | 01/01/2027 | Pas de temps réel dans l'application : actualisation toutes les 10 s sur le fil ouvert | Pas de processus Reverb à faire tourner | Codée |
| T24 | 01/01/2027 | Notifications par FCM HTTP v1 sans paquet serveur ; application configurée par variables de compilation, Android seulement | Compile et fonctionne sans projet Firebase | Codée, jamais essayée avec un vrai projet |
| T25 | 01/01/2027 | `firebase_messaging` 17.2 : `getToken`, déprécié, plutôt que l'identifiant d'installation | La nouvelle voie est désactivée par défaut et change l'envoi | Codée |
| T26 | 01/01/2027 | iOS 15 minimum (au lieu de 13) | Imposé par Firebase | Codée |

## Points ouverts

| Sujet | Échéance |
|---|---|
| OTP par SMS : compte Orange, nom d'expéditeur, essai réel sur Orange, MTN et Moov | Avant d'ouvrir la connexion par téléphone |
| Identifiant de l'application (`ci.hartourisme.com.hartourisme_app`) : définitif après publication | Avant la phase 7 |
| Avis juridique : BCEAO (encaissement d'un acompte) et ARTCI (loi 2013-450) | Avant la phase 5 |
| Logo vectoriel sans halo, pour l'icône de l'application | Phase 2 |
| Fin des abonnements en cours | Avant leur retrait |
| Visite 360° sur téléphone : parcours complet avec une vraie photo, gyroscope, réseau lent | Pour clore la phase 4 |
| Visite 360° sur un téléphone de 2 à 3 Go de mémoire | Avant la publication |
| Détection des téléphones lents : elle mesure le temps de calcul, pas l'écart entre trames, et peut manquer une puce graphique lente | Avant la publication |
| Photographe professionnel : contact, prix, villes, déroulement | Avant d'afficher l'offre dans l'application |
| Paiement réel : clés de production, après l'avis juridique | Avant l'ouverture |
| Projet Firebase (puis compte Apple Developer pour l'iPhone) et essai d'une notification réelle | Pour clore la phase 6 |
