# 🛠️ Commandes Utiles - Exam QCM

## 📦 Installation et Configuration

### Installer les dépendances
```bash
flutter pub get
```

### Mettre à jour les dépendances
```bash
flutter pub upgrade
```

### Vérifier les dépendances obsolètes
```bash
flutter pub outdated
```

## 🚀 Lancement de l'Application

### Lancer en mode debug
```bash
flutter run
```

### Lancer en mode release
```bash
flutter run --release
```

### Lancer sur un appareil spécifique
```bash
# Lister les appareils disponibles
flutter devices

# Lancer sur un appareil spécifique
flutter run -d <device-id>
```

### Lancer sur Chrome (Web)
```bash
flutter run -d chrome
```

### Lancer sur Windows
```bash
flutter run -d windows
```

## 🔍 Analyse et Tests

### Analyser le code
```bash
flutter analyze
```

### Formater le code
```bash
flutter format lib/
```

### Lancer les tests
```bash
flutter test
```

### Tests avec couverture
```bash
flutter test --coverage
```

## 🏗️ Build et Compilation

### Build APK (Android)
```bash
# Debug
flutter build apk --debug

# Release
flutter build apk --release

# Split par ABI (taille réduite)
flutter build apk --split-per-abi
```

### Build App Bundle (Android - recommandé pour Play Store)
```bash
flutter build appbundle --release
```

### Build iOS
```bash
flutter build ios --release
```

### Build Windows
```bash
flutter build windows --release
```

### Build Web
```bash
flutter build web --release
```

## 🧹 Nettoyage

### Nettoyer le projet
```bash
flutter clean
```

### Nettoyer et réinstaller
```bash
flutter clean
flutter pub get
```

## 🔧 Maintenance

### Vérifier l'environnement Flutter
```bash
flutter doctor
```

### Vérifier en détail
```bash
flutter doctor -v
```

### Mettre à jour Flutter
```bash
flutter upgrade
```

### Vérifier la version
```bash
flutter --version
```

## 📱 Gestion des Appareils

### Lister les appareils connectés
```bash
flutter devices
```

### Lister les émulateurs disponibles
```bash
flutter emulators
```

### Lancer un émulateur
```bash
flutter emulators --launch <emulator-id>
```

## 🐛 Débogage

### Logs en temps réel
```bash
flutter logs
```

### Activer le mode verbose
```bash
flutter run -v
```

### Hot reload (pendant l'exécution)
```
Appuyez sur 'r' dans le terminal
```

### Hot restart (pendant l'exécution)
```
Appuyez sur 'R' dans le terminal
```

### Ouvrir DevTools
```bash
flutter pub global activate devtools
flutter pub global run devtools
```

## 📊 Performance

### Profiler l'application
```bash
flutter run --profile
```

### Analyser la taille de l'APK
```bash
flutter build apk --analyze-size
```

### Mesurer la performance de build
```bash
flutter build apk --verbose
```

## 🔐 Signature Android (pour release)

### Générer une clé de signature
```bash
keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

### Vérifier la signature
```bash
keytool -list -v -keystore ~/upload-keystore.jks -alias upload
```

## 📦 Packages

### Ajouter un package
```bash
flutter pub add <package_name>
```

### Ajouter un package en dev
```bash
flutter pub add --dev <package_name>
```

### Supprimer un package
```bash
flutter pub remove <package_name>
```

## 🌐 Internationalisation

### Générer les fichiers de traduction
```bash
flutter gen-l10n
```

## 📸 Captures d'Écran

### Prendre une capture d'écran
```bash
flutter screenshot
```

## 🔄 Git (Gestion de Version)

### Initialiser Git
```bash
git init
git add .
git commit -m "Initial commit - Exam QCM App"
```

### Créer un .gitignore pour Flutter
Le fichier `.gitignore` est déjà créé par Flutter avec les bonnes exclusions.

### Commandes Git courantes
```bash
# Voir le statut
git status

# Ajouter des fichiers
git add .

# Commit
git commit -m "Description des changements"

# Push vers GitHub
git remote add origin <url-repo>
git push -u origin main
```

## 📱 Commandes Spécifiques à l'App

### Réinitialiser la base de données
```bash
# Désinstaller l'app et la réinstaller
flutter clean
flutter run
```

### Vider le cache de l'app (Android)
```bash
adb shell pm clear com.example.exam_qcm_app
```

## 🎯 Workflow de Développement Recommandé

### 1. Démarrage
```bash
flutter pub get
flutter run
```

### 2. Développement
- Modifier le code
- Hot reload automatique (sauvegarde)
- Tester les changements

### 3. Avant Commit
```bash
flutter analyze
flutter format lib/
flutter test
```

### 4. Build Release
```bash
flutter clean
flutter pub get
flutter build apk --release
```

## 🚨 Résolution de Problèmes

### Problème de dépendances
```bash
flutter clean
rm pubspec.lock
flutter pub get
```

### Problème de build
```bash
flutter clean
flutter pub get
flutter pub upgrade
flutter run
```

### Problème de cache
```bash
flutter pub cache repair
```

### Réinitialiser Flutter
```bash
flutter clean
flutter pub cache clean
flutter pub get
```

## 📚 Documentation

### Générer la documentation du code
```bash
dart doc .
```

### Ouvrir la documentation Flutter
```bash
flutter doctor
# Puis suivre les liens dans la sortie
```

## 🎨 Assets et Ressources

### Générer les icônes d'app
```bash
# Installer le package
flutter pub add --dev flutter_launcher_icons

# Configurer dans pubspec.yaml puis :
flutter pub run flutter_launcher_icons
```

### Générer le splash screen
```bash
# Installer le package
flutter pub add --dev flutter_native_splash

# Configurer dans pubspec.yaml puis :
flutter pub run flutter_native_splash:create
```

## 💡 Astuces

### Raccourcis pendant l'exécution
- `r` : Hot reload
- `R` : Hot restart
- `h` : Aide
- `q` : Quitter
- `d` : Détacher (laisser l'app tourner)
- `c` : Nettoyer la console
- `v` : Ouvrir DevTools

### Améliorer la vitesse de build
```bash
# Utiliser le cache Gradle (Android)
flutter build apk --no-shrink

# Build incrémental
flutter run --fast-start
```

## 🔗 Liens Utiles

- Documentation Flutter : https://docs.flutter.dev/
- Pub.dev (packages) : https://pub.dev/
- Flutter DevTools : https://docs.flutter.dev/tools/devtools
- Flutter GitHub : https://github.com/flutter/flutter

---

**Ces commandes couvrent l'essentiel du développement Flutter pour Exam QCM !**
