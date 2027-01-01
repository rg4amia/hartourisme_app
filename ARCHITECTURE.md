# Architecture

Cible validée en phase 1. Le socle (phase 2) et les annonces (phase 3) sont en place : `core`, `auth`, `listings`, `hosting`, et côté API le compte, la lecture des séjours, la recherche et l'espace hôte. Le reste est à venir. Les choix et leurs raisons sont dans [DECISIONS.md](DECISIONS.md).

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

Fonctionnalités : `auth`, `listings` (recherche et fiche), `hosting` (espace hôte) ; à venir `tour`, `booking`, `payment`, `messaging`, `reviews`, `favorites`.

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
| Catalogue | `GET listings`, `listings/{id}`, `listings/{id}/availability`, `listing-options` ; `listings/{id}/tour` (à venir) |
| Séjour | `POST quotes`, `POST bookings`, `GET bookings`, `bookings/{id}`, `POST bookings/{id}/cancel`, `bookings/{id}/payments`, `GET bookings/{id}/receipt` |
| Social | `GET·POST conversations`, `conversations/{id}/messages` ; `POST bookings/{id}/review` ; `PUT·DELETE favorites/{property}` ; `POST reports` |
| Hôte | `POST host/verification` ; `host/listings` (CRUD, `submit`, `photos`) ; à venir : `host/listings/{id}/rooms`, `tour`, `blocks`, `pricing-rules` ; `POST host/bookings/{id}/accept`, `reject` ; `GET host/stats` |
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
| `confirmed` | `in_progress`, puis `completed` | dates du séjour |
| `confirmed` | `cancelled` | annulation, selon la politique figée à la réservation |
| `cancelled` | `refunded` | remboursement confirmé par Paystack |

**Dates.** Contrainte d'exclusion PostgreSQL sur le bien et `[arrivée, départ)`. Elle couvre déjà les états `pending` et `confirmed` ; en phase 5 elle couvrira `pending_approval`, `pending_payment`, `confirmed` et `in_progress`.

**Tentatives de paiement.** `booking_checkouts` (phase 0) retient aujourd'hui les dates 15 minutes avant que la réservation existe. En phase 5, la réservation est créée d'abord et porte la retenue ; `booking_checkouts` ne garde que les tentatives, une réservation pouvant en avoir plusieurs.

**Paiement tardif.** Réservation si les dates sont libres, sinon statut « à rembourser ».

**Anti-abus.** Nombre limité de demandes simultanées par client, car une demande retient des dates.

## Argent

Montants entiers en XOF. L'acompte encaissé est égal à la commission (15 % aujourd'hui) ; le client règle le solde à l'hôte. L'hôte n'est crédité que si la plateforme a encaissé plus que sa commission. Chaque mouvement ira dans `ledger_entries`, en ajout seul (phase 5).

La **caution** est réglée et rendue de la main à la main entre le client et l'hôte : la plateforme l'affiche, mais ne l'encaisse pas.

## Modèle de données

Tables réutilisées, étendues et nouvelles : voir [docs/CADRAGE.md](docs/CADRAGE.md), section 4.

```
users ─┬─ owner_verifications
       ├─ properties ─┬─ rooms ─── media
       │              ├─ virtual_tours ─── tour_hotspots (pièce → pièce)
       │              ├─ availability_blocks, pricing_rules
       │              └─ bookings ─┬─ booking_checkouts, payments ─── refunds
       │                           ├─ reviews
       │                           └─ ledger_entries
       ├─ conversations ─── messages
       └─ device_tokens, otp_codes, audit_logs
```

## Visite virtuelle

`VirtualTourRepository` renvoie une visite décrite sans référence au moteur d'affichage : pièces, images par niveau de qualité, passages, plan, date de capture. Un lecteur par niveau (360°, glTF, photoréaliste) est choisi selon la visite, l'appareil et le réseau, avec repli sur les photos.

## Sécurité

- Chaque ressource est autorisée côté serveur ; un test vérifie l'accès croisé.
- Pièces d'identité : disque privé et consultations journalisées (phase 0), chiffrées avec `APP_KEY` (phase 3). Perdre cette clé rend les pièces illisibles ; la changer impose de garder l'ancienne dans `APP_PREVIOUS_KEYS`.
- Coordonnées GPS retirées des photos ; adresse exacte absente des réponses avant confirmation, position publique arrondie à 1 km environ, sur le site comme dans l'application.
- Référentiel : OWASP MASVS, revue complète en phase 7.
