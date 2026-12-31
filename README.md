# HARTourism mobile

Application Android et iOS de location de résidences meublées en Côte d'Ivoire, avec visite 360°.
L'API est fournie par le projet Laravel `../hartourism`.

**État :** cadrage (phase 1) rédigé. Le code mobile commence en phase 2 ; `lib/` contient encore le modèle Flutter par défaut.

- [Cadrage](docs/CADRAGE.md) : existant, modèle de données, phases et critères d'acceptation
- [Architecture](ARCHITECTURE.md)
- [Décisions](DECISIONS.md)
- [Maquettes](docs/maquettes/index.html) : à ouvrir dans un navigateur

## Développement

Flutter 3.44 (canal stable).

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```
