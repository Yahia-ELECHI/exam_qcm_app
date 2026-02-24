# 📖 Guide d'Utilisation - Exam QCM

## 🚀 Démarrage Rapide

### Installation et Lancement

```bash
# 1. Naviguer dans le dossier du projet
cd exam_qcm_app

# 2. Installer les dépendances
flutter pub get

# 3. Lancer l'application
flutter run
```

## 🎯 Fonctionnalités Principales

### 1. Connexion

**Première utilisation :**
- L'application s'ouvre sur l'écran de connexion
- Entrez votre **nom complet**
- Entrez votre **adresse email**
- Cliquez sur **"Commencer"**
- Vos informations sont sauvegardées localement

**Connexions suivantes :**
- L'application se souvient de vous
- Vous accédez directement à l'écran d'accueil

### 2. Navigation dans l'Application

L'application comporte **3 sections principales** accessibles via la barre de navigation en bas :

#### 📚 Examens (Accueil)
- Affiche tous les examens disponibles
- Chaque carte d'examen montre :
  - Titre et catégorie
  - Niveau de difficulté (Débutant, Intermédiaire, Avancé)
  - Nombre de questions
  - Durée estimée
- Cliquez sur un examen pour voir les détails

#### 📊 Résultats
- Statistiques globales :
  - Nombre total d'examens passés
  - Score moyen
  - Total de réponses correctes
- Historique complet de tous vos examens
- Pour chaque résultat :
  - Date et heure
  - Score et pourcentage
  - Temps écoulé
  - Statut (Réussi/Échoué)

#### 👤 Profil
- Informations personnelles
- Statistiques de performance
- Paramètres :
  - Notifications
  - Mode sombre
  - Langue
- Options :
  - Aide
  - À propos
  - Politique de confidentialité
  - Déconnexion

### 3. Passer un Examen

#### Étape 1 : Sélection
1. Sur l'écran d'accueil, parcourez les examens disponibles
2. Cliquez sur l'examen de votre choix

#### Étape 2 : Détails de l'Examen
Vous verrez :
- Description complète
- Informations détaillées :
  - Nombre de questions
  - Durée totale
  - Score de passage (70%)
- Cliquez sur **"Commencer l'examen"**

#### Étape 3 : Passage de l'Examen

**Interface :**
- **En haut** : Numéro de question actuelle / Total
- **Timer** : Compte à rebours en temps réel
  - Vert : Temps suffisant
  - Rouge : Moins de 5 minutes restantes
- **Barre de progression** : Avancement visuel
- **Question** : Texte de la question
- **Options** : 4 choix de réponse (A, B, C, D)

**Navigation :**
- **Bouton "Précédent"** : Revenir à la question précédente
- **Bouton "Suivant"** : Passer à la question suivante
- **Bouton "Terminer"** : Apparaît à la dernière question
- **Icône grille** (en bas à droite) : Navigation rapide

**Sélection de réponse :**
- Cliquez sur une option pour la sélectionner
- L'option sélectionnée est mise en surbrillance
- Vous pouvez changer votre réponse à tout moment
- Les questions non répondues restent grisées

**Navigation Rapide (Grille) :**
- Cliquez sur l'icône de grille
- Vue d'ensemble de toutes les questions
- **Vert** : Question répondue
- **Gris** : Question non répondue
- **Bleu** : Question actuelle
- Cliquez sur un numéro pour y accéder directement

#### Étape 4 : Soumission
1. Répondez à toutes les questions (ou autant que possible)
2. Cliquez sur **"Terminer"**
3. Confirmez la soumission dans la boîte de dialogue
4. Le timer s'arrête automatiquement à 0

### 4. Consulter les Résultats

**Écran de Résultats :**

**En-tête :**
- Icône de statut (✓ Réussi / ✗ Échoué)
- Message de félicitations ou d'encouragement

**Score Principal :**
- Pourcentage affiché en grand
- Indication "Score final"

**Statistiques Détaillées :**
- ✓ **Réponses correctes** (en vert)
- ✗ **Réponses incorrectes** (en rouge)
- ⊝ **Questions sautées** (en orange)

**Informations Complémentaires :**
- Questions totales
- Temps écoulé
- Date et heure de passage

**Actions Disponibles :**
- **"Revoir les réponses"** : Mode révision détaillé
- **"Retour à l'accueil"** : Retour au menu principal

### 5. Mode Révision

**Accès :**
- Depuis l'écran de résultats, cliquez sur "Revoir les réponses"

**Fonctionnalités :**

**Pour chaque question :**
- **Bandeau de statut** :
  - Vert : Réponse correcte
  - Rouge : Réponse incorrecte
- **Question** : Texte complet
- **Options** :
  - Votre réponse (si incorrecte, en rouge)
  - La bonne réponse (en vert)
  - Les autres options (grisées)
- **Explication** : Détails sur la bonne réponse

**Navigation :**
- Parcourez toutes les questions une par une
- Boutons "Précédent" et "Suivant"
- Bouton "Terminer" à la fin

### 6. Historique des Résultats

**Accès :**
- Onglet "Résultats" dans la barre de navigation

**Vue d'Ensemble :**
- **Statistiques globales** en haut
- **Liste chronologique** de tous vos examens

**Détails de chaque résultat :**
- Titre de l'examen
- Badge de statut (Réussi/Échoué)
- Date et heure
- Durée
- Barre de progression visuelle
- Score en pourcentage
- Répartition des réponses

## 💡 Conseils et Astuces

### Pour Réussir vos Examens

1. **Gestion du temps**
   - Surveillez le timer régulièrement
   - Ne passez pas trop de temps sur une question
   - Utilisez la grille pour voir les questions non répondues

2. **Stratégie de réponse**
   - Répondez d'abord aux questions faciles
   - Marquez mentalement les questions difficiles
   - Revenez-y avec le temps restant

3. **Utilisation de la révision**
   - Lisez toutes les explications
   - Comprenez pourquoi vous vous êtes trompé
   - Notez les concepts à revoir

4. **Suivi de progression**
   - Consultez régulièrement vos statistiques
   - Identifiez vos points faibles
   - Repassez les examens pour améliorer votre score

### Fonctionnalités Utiles

- **Rafraîchissement** : Tirez vers le bas sur les listes pour actualiser
- **Retour en arrière** : Utilisez le bouton retour du téléphone avec précaution pendant un examen
- **Confirmation** : L'application demande toujours confirmation avant de quitter un examen

## ❓ Questions Fréquentes

**Q : Puis-je mettre l'application en pause pendant un examen ?**
R : Non, le timer continue même si vous quittez l'application. Il est recommandé de terminer l'examen en une seule session.

**Q : Que se passe-t-il si le temps est écoulé ?**
R : L'examen est automatiquement soumis avec les réponses que vous avez données.

**Q : Puis-je repasser un examen ?**
R : Oui, vous pouvez passer le même examen autant de fois que vous le souhaitez. Chaque tentative est enregistrée dans l'historique.

**Q : Les questions sont-elles toujours les mêmes ?**
R : Les questions sont sélectionnées aléatoirement dans la base de données pour chaque passage.

**Q : Comment est calculé le score de passage ?**
R : Le score de passage est fixé à 70%. Vous devez obtenir au moins 70% de bonnes réponses pour réussir.

**Q : Mes données sont-elles sauvegardées ?**
R : Oui, toutes vos données (profil, résultats) sont sauvegardées localement sur votre appareil.

**Q : Puis-je utiliser l'application hors ligne ?**
R : Oui, l'application fonctionne entièrement hors ligne. Toutes les données sont stockées localement.

## 🔧 Dépannage

**L'application ne démarre pas :**
- Vérifiez que Flutter est correctement installé
- Exécutez `flutter doctor` pour diagnostiquer les problèmes
- Réinstallez les dépendances avec `flutter pub get`

**Les données ne se sauvegardent pas :**
- Vérifiez les permissions de stockage de l'application
- Réinstallez l'application si nécessaire

**L'application est lente :**
- Fermez les autres applications
- Redémarrez votre appareil
- Vérifiez l'espace de stockage disponible

## 📞 Support

Pour toute question ou problème :
- Consultez la documentation complète dans README.md
- Ouvrez une issue sur GitHub
- Contactez le support technique

---

**Bonne chance pour vos examens ! 🎓**
