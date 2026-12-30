# Météo — prévisions en un coup d’œil

Application Flutter en français pour consulter la météo actuelle d’une ville. Elle récupère les données de l’API Current Weather d’OpenWeatherMap et les présente dans une interface animée, avec des couleurs qui varient selon les conditions météo.

## Fonctionnalités

- Recherche météo par nom de ville.
- Température actuelle, ressenti, minima, maxima et description.
- Humidité, vitesse et direction du vent, pression et visibilité.
- Heures locales de lever et de coucher du soleil.
- Historique en mémoire des cinq dernières recherches.
- États de chargement et messages d’erreur pour les villes inconnues, les problèmes réseau, les délais dépassés et les erreurs de l’API.

## Prérequis

- Flutter avec un SDK Dart compatible avec la contrainte `^3.14.3` de `pubspec.yaml`.
- Un appareil ou émulateur Android/iOS, ou une cible Flutter configurée.
- Une clé API OpenWeatherMap avec accès à l’API météo actuelle.

Vérifiez votre installation :

```bash
flutter doctor
```

## Installation et lancement

À la racine du projet :

```bash
flutter pub get
flutter devices
flutter run
```

Pour cibler un appareil précis :

```bash
flutter run -d <identifiant_appareil>
```

Saisissez le nom d’une ville et appuyez sur **Obtenir la météo**. L’application utilise les unités métriques et demande les descriptions en français ; une connexion Internet est nécessaire.

## Configuration de l’API

La clé est actuellement configurée dans `MyApp.apiKey`, dans `lib/main.dart`. Remplacez-la par votre propre clé avant de lancer l’application.

## Tests et analyse

```bash
flutter analyze
flutter test
```

## Nettoyer les fichiers générés

Pour supprimer les sorties de compilation et les fichiers temporaires générés par Flutter :

```bash
flutter clean
```

Les dépendances seront re-téléchargées au prochain `flutter pub get`.

## Générer une version Android

```bash
flutter build apk --release
```

## Structure du projet

```text
lib/
  main.dart             Initialisation de l’application
  controllers/          Recherche et état météo
  models/               Modèle des données météo
  services/             Appels à OpenWeatherMap
  utils/                Thème et formatage des données
  views/                Écran de démarrage et écran météo
  widgets/              Composants d’interface réutilisables
assets/icon/            Icônes de l’application
test/                   Tests Flutter
```

## Documentation

- [Documentation Flutter](https://docs.flutter.dev/)
- [API Current Weather d’OpenWeatherMap](https://openweathermap.org/current)
