# 🏗️ Architecture de l'Application Exam QCM

## Vue d'Ensemble

Exam QCM est une application Flutter suivant une architecture **MVVM** (Model-View-ViewModel) avec le pattern **Provider** pour la gestion d'état.

## 📁 Structure des Dossiers

```
exam_qcm_app/
├── lib/
│   ├── models/              # Modèles de données
│   │   ├── exam.dart
│   │   ├── question.dart
│   │   ├── exam_result.dart
│   │   └── user.dart
│   │
│   ├── providers/           # Providers (State Management)
│   │   ├── auth_provider.dart
│   │   ├── exam_provider.dart
│   │   └── results_provider.dart
│   │
│   ├── screens/             # Écrans UI
│   │   ├── login_screen.dart
│   │   ├── home_screen.dart
│   │   ├── exam_detail_screen.dart
│   │   ├── exam_taking_screen.dart
│   │   ├── exam_result_screen.dart
│   │   ├── review_screen.dart
│   │   ├── results_screen.dart
│   │   └── profile_screen.dart
│   │
│   ├── services/            # Services métier
│   │   └── database_service.dart
│   │
│   └── main.dart           # Point d'entrée
│
├── pubspec.yaml            # Dépendances
├── README.md              # Documentation principale
├── GUIDE_UTILISATION.md   # Guide utilisateur
└── ARCHITECTURE.md        # Ce fichier

```

## 🎯 Couches de l'Application

### 1. Models (Modèles de Données)

#### `user.dart`
```dart
class User {
  - id: String
  - name: String
  - email: String
  - createdAt: DateTime
}
```
Représente un utilisateur de l'application.

#### `exam.dart`
```dart
class Exam {
  - id: String
  - title: String
  - description: String
  - category: String
  - duration: int (minutes)
  - totalQuestions: int
  - difficulty: String
  - imageUrl: String
}
```
Représente un examen disponible.

#### `question.dart`
```dart
class Question {
  - id: String
  - questionText: String
  - options: List<String> (4 options)
  - correctAnswerIndex: int
  - explanation: String?
  - category: String
  - difficulty: String
}
```
Représente une question QCM.

#### `exam_result.dart`
```dart
class ExamResult {
  - id: String
  - examId: String
  - examTitle: String
  - completedAt: DateTime
  - score: int
  - totalQuestions: int
  - correctAnswers: int
  - wrongAnswers: int
  - skippedAnswers: int
  - timeTaken: int (minutes)
  - userAnswers: Map<String, int>
  
  Computed properties:
  - percentage: double
  - isPassed: bool (>= 70%)
}
```
Représente le résultat d'un examen passé.

### 2. Providers (Gestion d'État)

#### `AuthProvider`
**Responsabilités :**
- Gestion de l'authentification utilisateur
- Sauvegarde/récupération de la session
- État de connexion

**Méthodes principales :**
- `checkAuthStatus()` : Vérifie si l'utilisateur est connecté
- `login(name, email)` : Connecte l'utilisateur
- `logout()` : Déconnecte l'utilisateur

**État géré :**
- `currentUser: User?`
- `isLoading: bool`
- `isAuthenticated: bool`

#### `ExamProvider`
**Responsabilités :**
- Gestion du catalogue d'examens
- Gestion du passage d'examen
- Navigation entre questions
- Soumission des réponses

**Méthodes principales :**
- `loadExams()` : Charge tous les examens
- `startExam(exam)` : Démarre un examen
- `answerQuestion(questionId, answerIndex)` : Enregistre une réponse
- `nextQuestion()` / `previousQuestion()` : Navigation
- `goToQuestion(index)` : Navigation directe
- `submitExam(exam)` : Soumet l'examen et calcule le résultat

**État géré :**
- `exams: List<Exam>`
- `currentQuestions: List<Question>`
- `userAnswers: Map<String, int>`
- `currentQuestionIndex: int`
- `currentQuestion: Question?`

#### `ResultsProvider`
**Responsabilités :**
- Gestion de l'historique des résultats
- Calcul des statistiques globales

**Méthodes principales :**
- `loadResults()` : Charge l'historique
- `getResultsByExamId(examId)` : Filtre par examen

**État géré :**
- `results: List<ExamResult>`
- `totalExamsTaken: int`
- `averageScore: double`
- `totalCorrectAnswers: int`

### 3. Services

#### `DatabaseService`
**Responsabilités :**
- Gestion de la base de données SQLite
- CRUD operations
- Initialisation avec données d'exemple

**Tables :**
- `users` : Utilisateurs
- `exams` : Examens disponibles
- `questions` : Questions
- `exam_results` : Résultats d'examens

**Méthodes principales :**
- `getAllExams()` : Récupère tous les examens
- `getQuestionsByCategory(category)` : Questions par catégorie
- `getRandomQuestions(count)` : Questions aléatoires
- `saveExamResult(result)` : Sauvegarde un résultat
- `getAllExamResults()` : Récupère l'historique
- `saveUser(user)` / `getUser()` : Gestion utilisateur

### 4. Screens (Interface Utilisateur)

#### `LoginScreen`
- Formulaire de connexion
- Validation des champs
- Navigation vers HomeScreen

#### `HomeScreen`
- Navigation principale (Bottom Navigation Bar)
- 3 onglets : Examens, Résultats, Profil
- Contient `ExamsListScreen` pour la liste des examens

#### `ExamDetailScreen`
- Détails d'un examen
- Informations complètes
- Bouton pour démarrer l'examen

#### `ExamTakingScreen`
- Interface de passage d'examen
- Timer en temps réel
- Barre de progression
- Navigation entre questions
- Grille de navigation rapide
- Confirmation de soumission

#### `ExamResultScreen`
- Affichage du résultat
- Animations de succès/échec
- Statistiques détaillées
- Boutons d'action (révision, retour)

#### `ReviewScreen`
- Révision des réponses
- Affichage des bonnes/mauvaises réponses
- Explications détaillées
- Navigation question par question

#### `ResultsScreen`
- Statistiques globales
- Historique des examens
- Cartes de résultats avec détails

#### `ProfileScreen`
- Informations utilisateur
- Statistiques personnelles
- Paramètres
- Déconnexion

## 🔄 Flux de Données

### Flux d'Authentification
```
LoginScreen
    ↓
AuthProvider.login()
    ↓
DatabaseService.saveUser()
    ↓
SharedPreferences (session)
    ↓
HomeScreen
```

### Flux de Passage d'Examen
```
HomeScreen → ExamDetailScreen
    ↓
ExamProvider.startExam()
    ↓
DatabaseService.getRandomQuestions()
    ↓
ExamTakingScreen
    ↓ (user answers)
ExamProvider.answerQuestion()
    ↓ (submit)
ExamProvider.submitExam()
    ↓
DatabaseService.saveExamResult()
    ↓
ExamResultScreen
```

### Flux de Consultation des Résultats
```
ResultsScreen
    ↓
ResultsProvider.loadResults()
    ↓
DatabaseService.getAllExamResults()
    ↓
Display results list
```

## 🎨 Design Patterns Utilisés

### 1. Singleton Pattern
- `DatabaseService.instance` : Instance unique de la base de données

### 2. Provider Pattern
- Gestion d'état réactive
- Séparation de la logique métier et de l'UI
- Notification automatique des changements

### 3. Repository Pattern
- `DatabaseService` agit comme repository
- Abstraction de la source de données

### 4. Factory Pattern
- Méthodes `fromMap()` dans les modèles
- Création d'objets à partir de données brutes

## 📊 Gestion de l'État

### État Local (StatefulWidget)
Utilisé pour :
- Animations
- Formulaires
- Navigation interne

### État Global (Provider)
Utilisé pour :
- Authentification
- Données d'examens
- Résultats
- Partage entre écrans

## 🗄️ Persistance des Données

### SQLite (via sqflite)
- Stockage structuré
- Requêtes SQL
- Relations entre tables

**Avantages :**
- Performance
- Requêtes complexes
- Intégrité des données

### SharedPreferences
- Session utilisateur
- Préférences simples

**Avantages :**
- Rapide
- Simple
- Clé-valeur

## 🎯 Principes de Conception

### SOLID Principles

**S - Single Responsibility**
- Chaque classe a une responsabilité unique
- Providers séparés par domaine

**O - Open/Closed**
- Modèles extensibles via héritage
- Nouveaux providers sans modifier existants

**L - Liskov Substitution**
- Interfaces cohérentes
- Polymorphisme respecté

**I - Interface Segregation**
- Providers spécialisés
- Pas de méthodes inutiles

**D - Dependency Inversion**
- Dépendance aux abstractions (Provider)
- Injection de dépendances

### Clean Architecture
- Séparation des couches
- Indépendance du framework
- Testabilité

## 🧪 Testabilité

L'architecture permet :
- **Unit tests** : Modèles et providers
- **Widget tests** : Écrans individuels
- **Integration tests** : Flux complets

## 🚀 Performance

### Optimisations
- Chargement lazy des données
- Pagination potentielle
- Cache en mémoire (providers)
- Requêtes SQL optimisées

### Gestion Mémoire
- Dispose des controllers
- Fermeture de la base de données
- Nettoyage des listeners

## 🔐 Sécurité

- Validation des entrées utilisateur
- Pas de données sensibles en clair
- Session locale sécurisée
- Pas d'exposition de données

## 📈 Évolutivité

L'architecture permet facilement :
- Ajout de nouveaux types d'examens
- Intégration d'une API backend
- Ajout de fonctionnalités (badges, classements)
- Support multilingue
- Thèmes personnalisés

## 🔄 Maintenance

### Points d'Extension
- Nouveaux providers
- Nouveaux écrans
- Nouveaux services
- Nouveaux modèles

### Bonnes Pratiques
- Code documenté
- Nommage cohérent
- Structure claire
- Séparation des responsabilités

---

**Cette architecture garantit une application maintenable, testable et évolutive.**
