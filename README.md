# HARTourism mobile

Application Android et iOS de location de résidences meublées en Côte d'Ivoire, avec visite 360°.
L'API est fournie par le projet Laravel `../hartourism`.

**État :** phase 5 (réservation et paiement en mode test) : prix, demande, accord de l'hôte, acompte par Paystack, reçu. Reste à essayer sur téléphone : un paiement de test complet, puis la visite 360° de la phase 4 (gyroscope, vraie photo, réseau lent).

- [Cadrage](docs/CADRAGE.md) : existant, modèle de données, phases et critères d'acceptation
- [Architecture](ARCHITECTURE.md)
- [Décisions](DECISIONS.md)
- [Maquettes](docs/maquettes/index.html) : à ouvrir dans un navigateur

## Développement

Flutter 3.44 (canal stable). Un fichier de `config/` fixe l'environnement ; il ne contient aucun secret.

```bash
# API, depuis ../hartourism
php artisan serve

# Application, sur l'émulateur Android
flutter pub get
flutter run --dart-define-from-file=config/dev.json
```

`10.0.2.2` désigne le Mac vu depuis l'émulateur Android. Sur simulateur iOS, ajoutez `--dart-define=API_BASE_URL=http://127.0.0.1:8000/api/v1`.

```bash
flutter analyze
flutter test
# Parcours complet, API et émulateur démarrés
# (la recherche demande au moins une annonce en ligne)
flutter test integration_test --dart-define-from-file=config/dev.json
```

Fluidité de la visite 360°, sur un téléphone Android branché en USB (débogage USB activé) :

```bash
flutter drive --profile --driver=test_driver/integration_test.dart \
  --target=integration_test/tour_performance_test.dart
```

Le test affiche le temps de calcul des trames et l'écart entre deux trames affichées. Il échoue si plus de 5 % des écarts dépassent 33 ms (30 images par seconde).

Paiement : les clés Paystack de test (`sk_test_`, `pk_test_`) se mettent dans le `.env` du serveur, jamais dans l'application. En local, Paystack ne peut pas joindre le webhook : l'application demande au serveur de vérifier. En production, le planificateur Laravel doit tourner (`bookings:expire` chaque minute, `payments:reconcile` chaque jour).

Notifications (Android) : ajouter `FIREBASE_API_KEY`, `FIREBASE_APP_ID`, `FIREBASE_SENDER_ID` et `FIREBASE_PROJECT_ID` au fichier de `config/` (valeurs de la console Firebase), et sur le serveur `FCM_CREDENTIALS`, chemin du compte de service gardé hors du dépôt. Sans ces valeurs, l'application fonctionne sans notifications. Le planificateur lance aussi `bookings:complete` chaque heure.

`MAP_TILE_URL` remplace le fond de carte. Par défaut : OpenStreetMap, sans garantie de service ; prévoir un fournisseur avant la mise en production.

L'adresse de préproduction dans `config/staging.json` est provisoire : ce serveur n'existe pas encore.
Le contrat de l'API est dans `../hartourism/docs/openapi.yaml`.
