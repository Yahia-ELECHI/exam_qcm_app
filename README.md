# 📚 Exam QCM - Application de Préparation aux Certifications

Une application Flutter moderne pour passer des examens QCM et se préparer aux certifications professionnelles.

## ✨ Fonctionnalités

### 🔐 Authentification
- Connexion simple avec nom et email
- Sauvegarde de la session utilisateur
- Déconnexion sécurisée

### 📝 Examens
- **Catalogue d'examens** organisés par catégorie (Cloud Computing, Sécurité, etc.)
- **Niveaux de difficulté** : Débutant, Intermédiaire, Avancé
- **Timer intégré** pour chaque examen
- **Navigation fluide** entre les questions
- **Grille de navigation** pour accéder rapidement à n'importe quelle question
- **Indicateurs visuels** pour les questions répondues/non répondues

### ✅ Correction et Résultats
- **Correction automatique** à la fin de l'examen
- **Affichage détaillé** : score, pourcentage, temps écoulé
- **Statistiques complètes** : réponses correctes, incorrectes, sautées
- **Historique des examens** passés
- **Graphiques et statistiques** de progression

### 🔍 Mode Révision
- **Revue des réponses** après l'examen
- **Explications détaillées** pour chaque question
- **Identification visuelle** des bonnes et mauvaises réponses
- **Navigation** question par question

### 👤 Profil Utilisateur
- **Statistiques personnelles** : examens passés, score moyen
- **Paramètres** : notifications, thème, langue
- **Informations du compte**

## 🏗️ Architecture

### Structure du Projet
```
lib/
├── models/              # Modèles de données
│   ├── exam.dart
│   ├── question.dart
│   ├── exam_result.dart
│   └── user.dart
├── providers/           # Gestion d'état avec Provider
│   ├── auth_provider.dart
│   ├── exam_provider.dart
│   └── results_provider.dart
├── screens/             # Écrans de l'application
│   ├── login_screen.dart
│   ├── home_screen.dart
│   ├── exam_detail_screen.dart
│   ├── exam_taking_screen.dart
│   ├── exam_result_screen.dart
│   ├── review_screen.dart
│   ├── results_screen.dart
│   └── profile_screen.dart
├── services/            # Services (base de données, etc.)
│   └── database_service.dart
└── main.dart           # Point d'entrée
```

### Technologies Utilisées
- **Flutter** : Framework UI
- **Provider** : Gestion d'état
- **SQLite** : Base de données locale
- **SharedPreferences** : Stockage de préférences
- **Material Design 3** : Design moderne

### Packages Principaux
```yaml
provider: ^6.1.1          # Gestion d'état
sqflite: ^2.3.0           # Base de données SQLite
shared_preferences: ^2.2.2 # Stockage local
intl: ^0.19.0             # Formatage dates
uuid: ^4.3.3              # Génération d'IDs uniques
google_fonts: ^6.1.0      # Polices personnalisées
fl_chart: ^0.66.0         # Graphiques
animations: ^2.0.11       # Animations
```

## 🚀 Installation

### Prérequis
- Flutter SDK (3.7.0 ou supérieur)
- Dart SDK
- Un émulateur Android/iOS ou un appareil physique

### Étapes

1. **Cloner le projet**
```bash
cd exam_qcm_app
```

2. **Installer les dépendances**
```bash
flutter pub get
```

3. **Lancer l'application**
```bash
flutter run
```

## 📱 Utilisation

### Première Connexion
1. Ouvrez l'application
2. Entrez votre nom et email
3. Cliquez sur "Commencer"

### Passer un Examen
1. Sélectionnez un examen dans la liste
2. Consultez les détails (durée, nombre de questions)
3. Cliquez sur "Commencer l'examen"
4. Répondez aux questions
5. Utilisez les boutons "Précédent" et "Suivant" pour naviguer
6. Cliquez sur l'icône de grille pour une navigation rapide
7. Cliquez sur "Terminer" pour soumettre

### Consulter les Résultats
1. Après l'examen, consultez votre score
2. Cliquez sur "Revoir les réponses" pour la correction détaillée
3. Accédez à l'onglet "Résultats" pour l'historique complet

## 🎨 Captures d'Écran

### Écran de Connexion
- Design moderne avec gradient
- Formulaire simple et intuitif

### Écran d'Accueil
- Liste des examens disponibles
- Badges de difficulté colorés
- Informations sur durée et nombre de questions

### Passage d'Examen
- Timer en temps réel
- Barre de progression
- Options de réponse claires
- Navigation intuitive

### Résultats
- Score avec animation
- Statistiques détaillées
- Graphiques de performance

## 🗄️ Base de Données

L'application utilise SQLite avec les tables suivantes :

- **users** : Informations utilisateur
- **exams** : Catalogue d'examens
- **questions** : Questions et réponses
- **exam_results** : Historique des résultats

### Données d'Exemple
L'application inclut des données d'exemple pour :
- 3 examens (AWS, Azure, CompTIA Security+)
- 10 questions variées
- Différents niveaux de difficulté

## 🔄 Gestion d'État

L'application utilise le pattern Provider pour la gestion d'état :

- **AuthProvider** : Authentification et session utilisateur
- **ExamProvider** : Gestion des examens et passage de tests
- **ResultsProvider** : Historique et statistiques

## 🎯 Fonctionnalités Futures

- [ ] Mode hors ligne complet
- [ ] Synchronisation cloud
- [ ] Plus de catégories d'examens
- [ ] Mode entraînement (questions aléatoires)
- [ ] Partage de résultats
- [ ] Classements et badges
- [ ] Mode sombre
- [ ] Support multilingue
- [ ] Import/Export de questions
- [ ] Statistiques avancées avec graphiques

## 📄 Licence

Ce projet est sous licence MIT.

## 👨‍💻 Développement

Pour contribuer au projet :

1. Fork le projet
2. Créez une branche (`git checkout -b feature/AmazingFeature`)
3. Commit vos changements (`git commit -m 'Add AmazingFeature'`)
4. Push vers la branche (`git push origin feature/AmazingFeature`)
5. Ouvrez une Pull Request

## 📞 Support

Pour toute question ou problème, n'hésitez pas à ouvrir une issue sur GitHub.

---

**Exam QCM** - Préparez vos certifications avec confiance ! 🎓

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
