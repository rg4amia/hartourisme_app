# Architecture

Cible validée en phase 1. Le socle (phase 2), les annonces (phase 3), la visite 360° (phase 4) la réservation en mode test (phase 5) et la messagerie, les avis, les notifications, les litiges et les favoris (phase 6) sont en place : `core`, `auth`, `listings`, `hosting`, `tour`, `booking`, et côté API le compte, la réservation, le paiement, la recherche, l'espace hôte et les pièces à visiter. Le reste est à venir. Les choix et leurs raisons sont dans [DECISIONS.md](DECISIONS.md).

## Vue d'ensemble

```
App Flutter ───HTTPS──▶ /api/v1 (Sanctum) ──┐
Site Inertia/React ───▶ routes web ─────────┼─▶ Services métier ─▶ PostgreSQL
Paystack ──signature──▶ /paystack/webhook ──┘        │
                                                     ├─▶ Redis (files, cache)
                                                     ├─▶ Stockage public S3 + CDN (photos, 360°)
                                                     ├─▶ Stockage privé (pièces d'identité, reçus)
                                                     └─▶ FCM (notifications)
```

Le serveur (`../hartourism`) est la seule source de vérité pour les prix, les disponibilités, les droits et l'état des paiements. L'application affiche et demande.

## Application Flutter

```
lib/
  core/        réseau, erreurs, stockage, configuration, i18n, design system
  features/<nom>/
    domain/        entités, cas d'usage, interfaces de repository (Dart pur)
    data/          DTO, sources distante et locale, implémentations
    presentation/  pages, widgets, contrôleurs GetX, binding
```

Fonctionnalités : `auth`, `listings` (recherche et fiche), `hosting` (espace hôte), `tour` (visite 360°), `booking` (réservation, paiement, litige), `messaging`, `reviews`, `favorites`.

Règles :
- `domain` n'importe ni Flutter, ni GetX, ni `data`. Un test en CI le vérifie.
- Un contrôleur appelle un cas d'usage, ou l'interface du repository quand il n'y a aucune règle à ajouter. Jamais le réseau.
- Un repository renvoie un `Result` (`sealed class`) : succès, ou erreur typée (réseau, session, validation, conflit, serveur).
- Jetons en stockage sécurisé. Annonces, favoris et séjours en cache local.
- Trois environnements : dev, staging, production. Aucun secret dans l'application.

## API Laravel

- `routes/api.php`, contrôleurs `Api/V1`, Form Requests, API Resources, une Policy par ressource.
- Les contrôleurs web et API appellent les mêmes services.
- Jeton d'accès court (Sanctum) et jeton de rafraîchissement à usage unique (`ApiTokenService`).
- `Idempotency-Key` obligatoire pour créer une réservation ou un paiement.
- Limitation de débit sur l'OTP et la connexion. Contrat OpenAPI vérifié en CI.

| Domaine | Routes principales (`/api/v1`) |
|---|---|
| Compte | `POST auth/register`, `auth/login`, `auth/email/verify`, `auth/forgot-password`, `auth/otp` (à venir), `auth/refresh`, `auth/logout` ; `GET·PATCH·DELETE me` |
| Catalogue | `GET listings`, `listings/{id}`, `listings/{id}/availability`, `listing-options`, `listings/{id}/tour` |
| Séjour | `POST quotes`, `GET·POST bookings`, `bookings/{id}`, `POST bookings/{id}/cancel`, `bookings/{id}/payments`, `bookings/{id}/payments/refresh`, `GET bookings/{id}/receipt` |
| Social | `GET·POST conversations`, `conversations/{id}/messages` ; `POST bookings/{id}/review` ; `PUT·DELETE favorites/{property}` ; `POST reports` |
| Hôte | `POST host/verification` ; `host/listings` (CRUD, `submit`, `photos`, `rooms`) ; `GET host/bookings`, `POST host/bookings/{id}/accept`, `reject` ; à venir : `blocks`, `pricing-rules`, `GET host/stats` |
| Appareil | `PUT·DELETE devices/{token}` |

## Annonce

`draft` → `pending` (envoi) → `approved` ou `rejected`. Règles dans `ListingReviewService`, communes au site, à l'API et au back-office :

- envoi : titre, description, prix, adresse, position, 3 photos, et pièces d'identité déjà transmises ;
- approbation refusée tant que l'identité de l'hôte n'est pas validée ;
- changer le texte, le type, le règlement, l'adresse ou les photos d'une annonce approuvée la renvoie en validation ; changer le prix, non ;
- suppression refusée s'il existe une réservation ou une tentative de paiement.

**Recherche.** `addresses.search_text` contient le lieu sans accents ni majuscules. Une recherche par dates écarte les séjours, les retenues de paiement et les jours fermés.

**Photos.** `ListingPhotoService` redessine chaque image (2048 px au plus) et crée une vignette : les métadonnées, dont le GPS, disparaissent.

## Réservation

| De | Vers | Déclencheur |
|---|---|---|
| (création) | `pending_approval` | demande sur un bien soumis à approbation |
| (création) | `pending_payment` | bien en réservation instantanée |
| `pending_approval` | `pending_payment` | accord de l'hôte |
| `pending_approval` | `cancelled` ou `expired` | refus, ou 24 h sans réponse |
| `pending_payment` | `confirmed` | paiement vérifié par le serveur |
| `pending_payment` | `expired` | délai de paiement dépassé |
| `expired` | `confirmed` | paiement tardif, si les dates sont libres |
| `pending_approval`, `pending_payment` | `cancelled` | retrait par le client, avant paiement |
| `confirmed` | `completed` | lendemain du départ (`bookings:complete`, chaque heure) |
| `confirmed` | `cancelled` | par l'administrateur  ; le client passe par l'équipe (P12) |

**Dates.** Contrainte d'exclusion PostgreSQL sur le bien et `[arrivée, départ)`, pour les états `pending`, `pending_approval`, `pending_payment` et `confirmed`. `expires_at` borne la retenue : 15 minutes en instantané, 24 h pour la réponse de l'hôte, 12 h pour payer ensuite, jamais au-delà du jour d'arrivée. Une retenue dépassée ne compte plus, même avant le passage de `bookings:expire`.

**Prix.** `BookingQuoteService` calcule le prix pour le site et l'API. L'application envoie le total accepté ; le serveur refuse s'il a changé.

**Paiement.** Le serveur ouvre la transaction Paystack et garde la tentative dans `booking_checkouts`. Une réservation n'est confirmée qu'après lecture de la transaction chez Paystack, avec contrôle du montant, que l'alerte vienne du webhook, de l'application ou du rapprochement quotidien. Le retour dans l'application ne vaut jamais preuve.

**Paiement tardif ou en double.** La réservation est confirmée si les dates sont libres. Sinon la tentative est « à rembourser », affichée au client et listée par `bookings:audit`. Le remboursement se fait encore à la main chez Paystack.

**Site web.** Sur approbation, mêmes règles et même service que l'application (`BookingRequestService`) ; l'hôte répond et le client paie depuis leur tableau de bord. En réservation instantanée, le site garde son parcours : la réservation est créée une fois le paiement vérifié. L'état `pending` ne concerne plus que les anciennes demandes, déjà payées.

**Anti-abus.** 3 demandes non payées au plus par client, car une demande retient des dates.

## Après le séjour et autour

- **Avis** : un par réservation, après le départ, par le même service pour le site et l'application (`ReviewService`).
- **Messagerie** : `MessagingService`. Les coordonnées sont masquées à l'enregistrement tant qu'aucune réservation du couple logement et client n'est payée. Un e-mail et une notification partent au premier message non lu.
- **Notifications** : `PushChannel` envoie après la réponse. Sans `FCM_CREDENTIALS`, rien ne part.
- **Litiges** : un signalement par réservation et par personne à la fois, traité dans les signalements du back-office. `RefundService` inscrit les remboursements au journal, sans dépasser le montant reçu.

## Argent

Montants entiers en XOF. L'acompte encaissé est égal à la commission (15 % aujourd'hui) ; le client règle le solde à l'hôte. L'hôte n'est crédité que si la plateforme a encaissé plus que sa commission. Les mouvements vont dans `ledger_entries` : paiement reçu, commission, remboursement. Ce journal est en ajout seul ; PostgreSQL refuse toute modification.

La **caution** est réglée et rendue de la main à la main entre le client et l'hôte : la plateforme l'affiche, mais ne l'encaisse pas.

## Modèle de données

Tables réutilisées, étendues et nouvelles : voir [docs/CADRAGE.md](docs/CADRAGE.md), section 4.

```
users ─┬─ owner_verifications
       ├─ properties ─┬─ rooms ─── media
       │              │     └─ tour_hotspots (pièce → pièce)
       │              ├─ availability_blocks, pricing_rules
       │              └─ bookings ─┬─ booking_checkouts, payments ─── refunds
       │                           ├─ reviews
       │                           └─ ledger_entries
       ├─ conversations ─── messages
       └─ device_tokens, otp_codes, audit_logs
```

## Visite virtuelle

`VirtualTourRepository` décrit une visite sans référence au moteur d'affichage : pièces, images par niveau de qualité, passages, plan, date de capture. Seul le niveau 360° existe ; un lecteur glTF ou photoréaliste pourra s'ajouter (phase 8). Draco et KTX2, prévus pour la 3D, ne servent pas ici.

- **Serveur.** Tables `rooms` et `tour_hotspots`. L'image doit être au format 2:1 et large d'au moins 2048 px. `PanoramaService` la redessine, sans métadonnées, en trois tailles : 1024 px (80 Ko), 2048 px (500 Ko), 4096 px (1,5 Mo). Avec 12 pièces au plus, une visite pèse au maximum 25 Mo environ.
- **Contrôle.** La visite est validée avec l'annonce. Ajouter ou supprimer une pièce renvoie l'annonce en validation ; changer un nom, un passage ou le plan, non. La date de capture, saisie par l'hôte, est affichée au client.
- **Lecteur.** `shaders/panorama.frag` projette l'image ; `PanoramaCamera` refait le même calcul en Dart pour placer les passages. Un test compare les deux.
- **Réseau lent.** L'aperçu s'affiche d'abord, puis l'image de 2048 px. Celle de 4096 px n'est demandée que si la précédente est arrivée en moins de 3 s et que le téléphone suit. Après 8 s, l'application propose les photos.
- **Téléphone modeste.** Au-delà de 40 ms par trame en moyenne sur 120 trames, l'image de 4096 px est abandonnée.
- **Cache.** `MediaCache` garde 150 Mo sur l'appareil et supprime les fichiers les moins récemment lus.

## Sécurité

- Chaque ressource est autorisée côté serveur ; un test vérifie l'accès croisé.
- Pièces d'identité : disque privé et consultations journalisées (phase 0), chiffrées avec `APP_KEY` (phase 3). Perdre cette clé rend les pièces illisibles ; la changer impose de garder l'ancienne dans `APP_PREVIOUS_KEYS`.
- Coordonnées GPS retirées des photos ; adresse exacte absente des réponses avant confirmation, position publique arrondie à 1 km environ, sur le site comme dans l'application.
- Référentiel : OWASP MASVS, revue complète en phase 7.
