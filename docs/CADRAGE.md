# Cadrage (phase 1) : HARTourism mobile et API

31 décembre 2026. Statut : **validé le 31 décembre 2026**. Phases 0 et 2 codées et testées en local, non déployées ; Laravel 13 reste à faire.

Base API : l'application Laravel existante `../hartourism`. Application mobile : ce dépôt (squelette Flutter vierge).

## 1. L'existant

| Sujet | Constat | Conséquence |
|---|---|---|
| API | Aucune route `/api`, Sanctum absent. Web en Inertia/React. | La couche API est à créer. |
| Version | Laravel 12.19.3. Correctifs de bugs terminés le 13/08/2026, sécurité jusqu'au **24/02/2027** ([politique](https://laravel.com/docs/13.x/releases)). | Passer à Laravel 13 (PHP 8.3 minimum ; 8.4 en local). |
| Base | PostgreSQL en local, clés UUID, montants entiers. | La contrainte d'exclusion est faisable. |
| Devise | Plusieurs colonnes ont `EUR` par défaut ; le paiement utilise `XOF`. | À uniformiser. |
| Paiement | Paystack (et Stripe pour les abonnements). | Voir question 2. |
| Métier | Annonces, modération, réservation, messagerie, avis, portefeuille hôte, abonnements, back-office. | À réutiliser, pas à réécrire. |
| Tests | Très peu (aucun sur la réservation ou le paiement). | Tests à écrire avant de refactorer. |

### Défauts à corriger avant d'ouvrir l'API

1. **Webhooks rejetés.** `POST /paystack/webhook` et `POST /stripe/webhook` passent par le groupe `web` sans exemption CSRF. Test local : **419** sur les deux. La production n'a pas été testée.
2. **Paiement sans réservation possible.** Le webhook étant rejeté, la confirmation dépend du retour du client (route qui exige une session). Le brouillon de réservation vit 30 minutes en cache : au-delà, le paiement ne peut plus être rattaché.
3. **Pièces d'identité sur le disque public.** `kyc/government-ids` et `kyc/proof-of-address` sont lisibles sans authentification par qui a l'URL. Les fichiers déjà envoyés doivent être déplacés.
4. **Double réservation possible.** Le chevauchement est vérifié sans verrou ni contrainte en base, et les dates ne sont pas retenues pendant le paiement.
5. **Argent dû à l'hôte.** Le client paie un acompte de 15 %, égal à la commission. Le portefeuille crédite pourtant l'hôte de 85 % du total. Aucun code n'encaisse le solde : si le client le règle directement à l'hôte, la plateforme le lui doit une seconde fois.

## 2. Questions bloquantes

| # | Question | Ma recommandation |
|---|---|---|
| 1 | Le client paie-t-il un acompte ou la totalité ? Qui encaisse le solde ? | MVP : acompte égal à la commission, solde réglé à l'hôte, aucun reversement. C'est le plus simple, mais le risque de contournement et de litige à l'arrivée est plus élevé. |
| 2 | Garder Paystack ou passer à CinetPay / PayDunya ? | Garder Paystack derrière `PaymentGateway`. Il couvre Wave, Orange et MTN en Côte d'Ivoire ([aide Paystack](https://support.paystack.com/en/articles/2128386)), **pas Moov d'après cette page**. Si Moov est indispensable au lancement : CinetPay. |
| 3 | Abonnement hôte, commission, ou les deux ? Quel taux ? Le code contient 15 % et 12 %. | Commission seule au lancement, un seul taux réglable au back-office. |
| 4 | Le site web actuel reste-t-il en service ? | Oui : même application, même base, services partagés entre web et API. |
| 5 | Y a-t-il des données réelles en production (comptes, réservations, pièces) ? | Si oui : migrations additives uniquement, avec sauvegarde. |
| 6 | Quel fournisseur SMS pour l'OTP, et avec quel budget ? | À comparer en phase 2, derrière une interface ; e-mail en repli. |
| 7 | En mode « sur approbation », quand le client paie-t-il ? | Après l'accord : demande (dates retenues, 24 h de réponse), puis paiement (15 min), puis confirmation. Silence ou refus : rien à rembourser. |

### Décisions (31 décembre 2026)

1. Acompte égal à la commission ; solde réglé directement à l'hôte.
2. Paystack conservé (Wave, Orange, MTN) ; pas de Moov au lancement.
3. Commission seule, taux unique ; abonnements à retirer.
4. Le site web reste en service sur la même base.
5. Données réelles en production : migrations additives, sauvegarde avant chaque déploiement.
6. Pas de fournisseur SMS : comparatif à faire en phase 2.
7. Sur approbation : paiement après l'accord de l'hôte (à coder en phase 5 ; le site fait encore payer avant).

**Réglementaire.** L'[instruction BCEAO 001-01-2024](https://www.bceao.int/sites/default/files/inline-files/Instruction-No001-01-2024_relative_aux_services_de_paiement_dans_l-UMOA.pdf) encadre les services de paiement. Je n'ai pas vérifié si l'encaissement pour des propriétaires exige un agrément ou si passer par un prestataire agréé suffit : à faire confirmer par un juriste avant d'encaisser la totalité. Prévoir aussi les formalités ARTCI (loi 2013-450).

## 3. Architecture

Voir [ARCHITECTURE.md](../ARCHITECTURE.md). Les décisions sont suivies dans [DECISIONS.md](../DECISIONS.md).

## 4. Modèle de données

**Réutilisées :** `users`, `addresses`, `property_categories`, `amenities`, `property_amenities`, `properties`, `bookings`, `payments`, `reviews`, `messages`, `favorites`, `host_wallets`, `host_payouts`.

| Table | Action | Contenu principal |
|---|---|---|
| `owner_verifications` | nouvelle (reprend les colonnes KYC de `users`) | type de pièce, fichier chiffré, statut, vérificateur |
| `properties` | étendre | commune, quartier, prix semaine et mois, statut brouillon |
| `rooms` | nouvelle | bien, type, nom, position sur le mini-plan |
| `media` | évolution de `property_photos` | bien, pièce, type (photo, 360, GLB), taille, date de capture |
| `virtual_tours`, `tour_hotspots` | nouvelles | niveau, statut de validation ; pièce source, pièce cible, angles |
| `availability_blocks` | remplace `availability_calendar` | bien, période `[début, fin)`, motif |
| `pricing_rules` | nouvelle | période, prix, priorité |
| `bookings` | étendre | nouveaux états, `expires_at`, politique d'annulation figée |
| `payment_events` | nouvelle | identifiant prestataire unique, charge utile, date de traitement |
| `refunds` | nouvelle | paiement, montant, motif, statut |
| `ledger_entries` | nouvelle, ajout seul | compte, sens, montant XOF, référence |
| `conversations` | nouvelle | échanges avant réservation |
| `device_tokens`, `otp_codes`, `audit_logs` | nouvelles (`audit_logs` étend `activity_logs`) | FCM, OTP haché, accès sensibles |

**États :** `pending_approval`, `pending_payment`, `confirmed`, `in_progress`, `completed`, `cancelled`, `expired`, `refunded` (codes en anglais, libellés en français).

**Anti double réservation :** contrainte d'exclusion (`btree_gist`) sur le bien et `daterange(arrivée, départ, '[)')` pour les états `pending_approval`, `pending_payment`, `confirmed`, `in_progress`. L'expiration est faite par une tâche planifiée, et revérifiée à la création. Les blocages du propriétaire sont contrôlés dans la même transaction, avec verrou sur le bien.

**Paiement tardif** sur une réservation expirée : reconfirmer si les dates sont libres, sinon rembourser.

**Adresse exacte et coordonnées :** absentes des réponses publiques ; position approximative sur la carte jusqu'à la confirmation.

## 5. Plan des phases

| Phase | Contenu | Critères d'acceptation | Vérification |
|---|---|---|---|
| **0. Assainissement** (ajoutée) | Les 5 défauts, Laravel 13 | Webhook signé accepté ; pièce inaccessible sans droit ; une seule de deux réservations concurrentes réussit | Tests Pest, rejeu de webhook |
| 1. Cadrage | Ce document | Questions tranchées | Votre validation |
| 2. Socle | API, auth, rôles, projet Flutter, design system, CI | Inscription et connexion sur Android et iOS ; accès croisé refusé | Tests d'API et de widgets, `flutter analyze` |
| 3. Annonces | Assistant, médias, validation, recherche | Une annonce d'un hôte vérifié et approuvée apparaît dans la recherche ; GPS retiré des photos | Tests d'API, test d'intégration |
| 4. Visite 360° | Prise de vue, envoi, lecteur, mini-plan | Visite fluide sur un Android d'entrée de gamme ; repli photos en réseau lent ; budget de poids respecté | Mesures sur appareil réel |
| 5. Réservation et paiement | Devis, blocage, paiement sandbox, reçu, registre | Aucune confirmation sans contrôle serveur ; expiration à 15 min | Tests de concurrence, de rejeu, parcours complet |
| 6. Messagerie, avis, notifications, back-office | | Avis seulement après séjour ; litige et remboursement traçables | Tests d'API et d'intégration |
| 7. Durcissement et stores | MASVS, performance, suppression de compte | Liste MASVS revue ; builds acceptés en test | Audit, TestFlight, Play |
| 8. 3D avancée | Prototype glTF, comparaison splatting / Matterport | Décision chiffrée (coût, poids, images par seconde) | Prototype mesuré |

## 6. Maquettes

Douze écrans : [maquettes/index.html](maquettes/index.html).
