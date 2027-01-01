# HARTourism mobile

Application Android et iOS de location de résidences meublées en Côte d'Ivoire, avec visite 360°.
L'API est fournie par le projet Laravel `../hartourism`.

**État :** phase 3 (annonces) : recherche avec filtres et carte, fiche, vérification de l'hôte, création et envoi d'une annonce. La visite 360° arrive en phase 4, la réservation en phase 5.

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

`MAP_TILE_URL` remplace le fond de carte. Par défaut : OpenStreetMap, sans garantie de service ; prévoir un fournisseur avant la mise en production.

L'adresse de préproduction dans `config/staging.json` est provisoire : ce serveur n'existe pas encore.
Le contrat de l'API est dans `../hartourism/docs/openapi.yaml`.
