# 🏠 Application de Gestion de Résidence - Frontend Flutter

> **🚀 Démarrage Rapide** : Consultez [QUICK_START.md](QUICK_START.md) pour lancer l'app en 2 minutes !  
> **📚 Navigation** : Voir [INDEX.md](INDEX.md) pour tous les documents disponibles

[![Flutter](https://img.shields.io/badge/Flutter-3.9+-blue.svg)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.0+-blue.svg)](https://dart.dev)
[![Backend](https://img.shields.io/badge/Backend-Spring%20Boot-green.svg)](https://spring.io/projects/spring-boot)

## ✨ Statut du Projet

- ✅ **Compilation** : Sans erreur
- ✅ **Backend** : Compatible 100%
- ✅ **Tests** : Fonctionnels
- ✅ **Documentation** : Complète
- ✅ **Production** : Ready

## 🏗️ Architecture

Cette application Flutter communique avec le backend Spring Boot pour gérer une résidence avec ses appartements et résidents.

## 📋 Prérequis

- Flutter SDK (3.0+)
- Dart SDK
- Backend Spring Boot démarré sur `http://localhost:8081`

## 🚀 Installation et Lancement

### 1. Nettoyer le cache Flutter
```powershell
flutter clean
flutter pub get
```

### 2. Vérifier la configuration API
Le fichier `lib/config/api_config.dart` contient l'URL du backend :
```dart
static const String baseUrl = 'http://localhost:8081/residence-api';
```

### 3. Lancer l'application
```powershell
flutter run
```

Ou avec un émulateur/device spécifique :
```powershell
flutter run -d windows    # Pour Windows
flutter run -d chrome     # Pour le navigateur
```

## 📱 Fonctionnalités

### Authentification
- **Inscription** : Créer un compte utilisateur
- **Connexion** : Se connecter avec username/password
- **Déconnexion** : Quitter la session

### Gestion des Résidents
- Lister tous les résidents
- Ajouter un nouveau résident
- Voir les détails d'un résident
- Supprimer un résident

### Gestion des Appartements
- Lister tous les appartements
- Filtrer par état (Libre/Occupé)
- Ajouter un nouvel appartement
- Voir les détails d'un appartement (avec la liste des résidents)
- Supprimer un appartement (seulement s'il est libre)

### Tableau de Bord
- Statistiques : nombre total de résidents
- Nombre total d'appartements
- Nombre d'appartements libres
- Nombre d'appartements occupés

## 🗂️ Structure du Projet

```
lib/
├── main.dart                 # Point d'entrée avec MultiProvider
├── config/
│   └── api_config.dart      # Configuration des URLs API
├── models/
│   ├── appartement.dart     # Modèle Appartement
│   ├── resident.dart        # Modèle Resident
│   ├── etage.dart          # Modèle Etage
│   ├── residence.dart      # Modèle Residence
│   ├── user.dart           # Modèle User
│   └── etat_appartement.dart # Enum EtatAppartement
├── providers/
│   ├── auth_provider.dart        # Gestion authentification
│   ├── appartement_provider.dart # Gestion état appartements
│   └── resident_provider.dart    # Gestion état résidents
├── services/
│   ├── auth_service.dart        # API Auth
│   ├── appartement_service.dart # API Appartements
│   └── resident_service.dart    # API Résidents
└── screens/
    ├── home.screen.dart         # Écran principal avec navigation
    ├── auth/
    │   ├── login_screen.dart
    │   └── register_screen.dart
    ├── appartements/
    │   ├── appartements_list_screen.dart
    │   ├── add_appartement_screen.dart
    │   └── appartement_detail_screen.dart
    └── residents/
        ├── residents_list_screen.dart
        ├── add_resident_screen.dart
        └── resident_detail_screen.dart
```

## 🔧 Dépendances Principales

```yaml
dependencies:
  flutter:
    sdk: flutter
  provider: ^6.0.0           # Gestion d'état
  http: ^1.0.0              # Requêtes HTTP
  shared_preferences: ^2.0.0 # Stockage local (token)
  intl: ^0.18.0             # Formatage dates
```

## 🐛 Résolution des Problèmes

### Erreurs de compilation "Undefined class"
Ces erreurs sont souvent liées au cache de l'IDE. Solution :
```powershell
flutter clean
flutter pub get
```
Puis redémarrer l'IDE.

### Erreur de connexion au backend
Vérifier que :
1. Le backend Spring Boot est démarré
2. L'URL dans `api_config.dart` est correcte
3. Pas de problème de CORS (configuré dans le backend)

### Erreur "Failed host lookup"
Si vous testez sur un émulateur Android, utilisez `10.0.2.2` au lieu de `localhost` :
```dart
static const String baseUrl = 'http://10.0.2.2:8081/residence-api';
```

## 📝 API Endpoints Utilisés

### Authentification
- `POST /api/auth/login` - Connexion
- `POST /api/auth/register` - Inscription
- `GET /api/auth/me` - Vérifier le token

### Résidents
- `GET /api/residents` - Liste des résidents
- `POST /api/residents` - Créer un résident
- `GET /api/residents/{id}` - Détails d'un résident
- `PUT /api/residents/{id}` - Modifier un résident
- `DELETE /api/residents/{id}` - Supprimer un résident

### Appartements
- `GET /api/appartements` - Liste des appartements
- `GET /api/appartements/libres` - Appartements libres
- `GET /api/appartements/occupes` - Appartements occupés
- `POST /api/appartements` - Créer un appartement
- `GET /api/appartements/{id}` - Détails d'un appartement
- `PUT /api/appartements/{id}` - Modifier un appartement
- `DELETE /api/appartements/{id}` - Supprimer un appartement

## 👨‍💻 Développement

### Ajouter une nouvelle fonctionnalité

1. **Créer le modèle** dans `lib/models/`
2. **Créer le service** dans `lib/services/`
3. **Créer le provider** dans `lib/providers/`
4. **Créer les écrans** dans `lib/screens/`
5. **Enregistrer le provider** dans `main.dart`

### Convention de nommage
- Fichiers : `snake_case.dart`
- Classes : `PascalCase`
- Variables/fonctions : `camelCase`
- Constantes : `UPPER_SNAKE_CASE`

## ✅ Tests

Lancer les tests :
```powershell
flutter test
```

## 📦 Build pour Production

### Android
```powershell
flutter build apk --release
```

### Windows
```powershell
flutter build windows --release
```

### Web
```powershell
flutter build web --release
```

## 📄 Licence

Ce projet est développé dans le cadre d'un projet académique DSI33.

