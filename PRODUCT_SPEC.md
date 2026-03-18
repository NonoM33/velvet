# VELVET — Product Specification v1.0
> Premier opérateur ferroviaire grande vitesse privé de France
> App Mobile — iOS & Android
> Stack : Flutter 3.x · Feature-first Clean Architecture · BLoC · Riverpod

---

## Vision Produit

> **"Le voyage réinventé. Du premier tap à l'arrivée."**

Velvet n'est pas une app de réservation de plus. C'est un compagnon de voyage intelligent qui anticipe, rassure et enchante. Là où SNCF impose de la friction, Velvet offre de la fluidité. Là où SNCF cache ses algorithmes, Velvet est transparente. Là où SNCF réagit aux problèmes, Velvet les anticipe.

### Principes fondateurs

| Principe | Manifestation dans l'app |
|---|---|
| **Confiance** | IA explicable, prix transparents, score de fiabilité visible |
| **Fluidité** | Booking en < 3 taps, zéro formulaire inutile |
| **Proactivité** | L'app agit avant que le voyageur n'ait besoin de demander |
| **Élégance** | Design luxe accessible, animations intentionnelles |
| **Personnalisation** | L'app apprend, s'adapte, mémorise |

---

## Design System

### Palette de couleurs

```
Primary     Forest Green   #0C2D1E   → CTA, headers, brand
Secondary   Velvet Lilac   #C4AAE8   → accents, highlights, IA indicators
Background  Ivory White    #F8F6F1   → light mode background
Dark BG     Deep Forest    #0A1A12   → dark mode background
Surface     #FFFFFF / #111D16
Text        Charcoal       #1A1A1A
Muted       #6B7280
Error       #E53E3E
Success     #22C55E
Warning     #F59E0B
```

### Typographie

```
Display     DM Serif Display  → grands titres, hero screens
Heading     DM Sans Bold      → sous-titres, section headers
Body        DM Sans Regular   → contenu, descriptions
Caption     DM Sans Medium    → labels, prix, tags
Mono        JetBrains Mono    → codes, billets, QR
```

### Animations — Principes

- **Duration** : 200ms (micro) / 350ms (transition) / 600ms (hero)
- **Curve** : `Curves.easeOutCubic` par défaut, `spring` pour les cartes
- **Philosophy** : Chaque animation a un but — guider l'attention, confirmer une action, créer de la magie
- **Performance** : 60fps minimum, 120fps sur appareils compatibles

### Composants Core

- `VelvetButton` — primary / secondary / ghost / destructive
- `VelvetCard` — glassmorphism optionnel, border radius 20px
- `VelvetInput` — floating label, validation inline
- `VelvetChip` — filtres, tags, sélecteurs
- `VelvetBottomSheet` — modale contextuelle avec handle
- `VelvetSnackbar` — feedback haptic + visuel
- `ShimmerLoader` — skeleton loading pour tous les états asynchrones
- `AIBadge` — indicateur "Suggéré par l'IA" avec icône lilac

---

## Architecture Flutter

```
lib/
├── core/
│   ├── di/                    # Riverpod providers globaux
│   ├── theme/                 # Colors, typography, component themes
│   ├── router/                # GoRouter — routes nommées
│   ├── network/               # Dio client, interceptors, error handling
│   ├── error/                 # Failure types, exception mappers
│   ├── extensions/            # Dart extensions (DateTime, String, etc.)
│   └── widgets/               # Shared UI components
│
├── features/
│   ├── onboarding/            # Splash, tour, auth
│   ├── search/                # Home + recherche intelligente
│   ├── booking/               # Résultats, siège, paiement, confirmation
│   ├── trips/                 # Mes voyages, billets, QR
│   ├── journey/               # Live in-train experience
│   ├── ai/                    # Prédictions, recommandations
│   ├── disruption/            # Alertes, rebooking, remboursements
│   └── profile/               # Profil, fidélité, préférences
│
└── main.dart
```

**Pattern par feature :**
```
feature/
├── data/
│   ├── datasources/           # remote (API) + local (cache)
│   ├── models/                # JSON serializable (freezed)
│   └── repositories/          # implémentation concrète
├── domain/
│   ├── entities/              # objets métier purs
│   ├── repositories/          # interfaces abstraites
│   └── usecases/              # une classe = une règle métier
└── presentation/
    ├── bloc/                  # BLoC : events / states / bloc
    ├── pages/                 # écrans complets
    └── widgets/               # composants propres à la feature
```

**Stratégie de test :**
- Unit tests : UseCases, BLoC, Repositories (mocktail)
- Widget tests : composants isolés
- Integration tests : parcours critiques (booking end-to-end)
- Objectif couverture : **≥ 80% sur domain + presentation/bloc**

---

## Épics & User Stories

---

### EPIC 1 — Onboarding & Authentification

---

#### US-001 · Splash Screen & Brand Discovery

**En tant que** nouvel utilisateur
**Je veux** découvrir la marque Velvet à l'ouverture de l'app
**Afin de** comprendre immédiatement le positionnement premium du service

**Critères d'acceptation :**
- [ ] CA-1 : Le logo Velvet s'anime avec un fondu + légère montée (600ms) sur fond Forest Green
- [ ] CA-2 : La tagline "Le voyage réinventé" apparaît après le logo (200ms delay)
- [ ] CA-3 : Redirection automatique vers Onboarding (si 1ère ouverture) ou Home (si déjà connecté) après 2s
- [ ] CA-4 : Pas de splash si l'app reprend depuis le background

**Tests d'acceptation :**
```gherkin
Scénario : Première ouverture
  Étant donné que c'est la première ouverture de l'app
  Quand l'app se lance
  Alors le splash Velvet s'affiche avec animation logo
  Et après 2s l'onboarding est affiché

Scénario : Utilisateur connecté
  Étant donné que l'utilisateur est déjà authentifié
  Quand l'app se lance
  Alors le home est affiché directement après le splash

Scénario : Retour background
  Étant donné que l'app était en arrière-plan
  Quand l'utilisateur revient sur l'app
  Alors le splash n'est PAS affiché
```

---

#### US-002 · Tour Onboarding

**En tant que** nouvel utilisateur
**Je veux** découvrir les 3 valeurs clés de Velvet en quelques secondes
**Afin de** comprendre pourquoi cette app va changer mon expérience du train

**Critères d'acceptation :**
- [ ] CA-1 : 3 slides paginables avec illustration animée (Lottie), titre, sous-titre
- [ ] CA-2 : Slide 1 — "Réservez en 3 taps" | Slide 2 — "L'IA travaille pour vous" | Slide 3 — "Zéro surprise"
- [ ] CA-3 : Indicateur de progression (dots) visible
- [ ] CA-4 : Bouton "Passer" disponible dès le slide 1
- [ ] CA-5 : CTA "Commencer" sur le slide 3
- [ ] CA-6 : Parallax léger sur les illustrations au swipe

**Tests d'acceptation :**
```gherkin
Scénario : Navigation slides
  Étant donné que l'onboarding est affiché
  Quand je swipe vers la gauche
  Alors le slide suivant apparaît avec animation
  Et le dot actif se met à jour

Scénario : Skip
  Étant donné que je suis sur n'importe quel slide
  Quand je tape "Passer"
  Alors je suis redirigé vers l'écran d'inscription

Scénario : Complétion
  Étant donné que je suis sur le slide 3
  Quand je tape "Commencer"
  Alors je suis redirigé vers l'écran d'inscription
```

---

#### US-003 · Création de compte

**En tant que** nouvel utilisateur
**Je veux** créer un compte Velvet rapidement
**Afin de** accéder à l'expérience personnalisée et gérer mes voyages

**Critères d'acceptation :**
- [ ] CA-1 : Formulaire : Prénom, Nom, Email, Mot de passe (8 car. min, 1 majuscule, 1 chiffre)
- [ ] CA-2 : Validation inline en temps réel (pas à la soumission)
- [ ] CA-3 : Option "Continuer avec Apple" et "Continuer avec Google"
- [ ] CA-4 : Confirmation email envoyée après inscription
- [ ] CA-5 : Lien vers CGU & Politique de confidentialité
- [ ] CA-6 : Mot de passe masqué par défaut, toggle visible

**Tests d'acceptation :**
```gherkin
Scénario : Inscription classique valide
  Étant donné que je remplis tous les champs valides
  Quand je tape "Créer mon compte"
  Alors un email de confirmation est envoyé
  Et je suis redirigé vers l'écran de vérification

Scénario : Email déjà utilisé
  Étant donné que j'entre un email déjà enregistré
  Quand je tape "Créer mon compte"
  Alors un message "Compte existant — Connexion ?" s'affiche
  Et un lien vers la connexion est proposé

Scénario : Mot de passe invalide
  Étant donné que je saisis un mot de passe < 8 caractères
  Alors l'indicateur de force affiche "Trop court" en rouge
  Et le bouton de soumission est désactivé
```

---

#### US-004 · Connexion

**En tant que** utilisateur existant
**Je veux** me connecter rapidement à mon compte
**Afin d'** accéder à mes voyages et préférences

**Critères d'acceptation :**
- [ ] CA-1 : Email + mot de passe, ou Apple/Google Sign-in
- [ ] CA-2 : Biométrie (FaceID / Fingerprint) si déjà activée
- [ ] CA-3 : Session persistante (token refresh transparent)
- [ ] CA-4 : Message d'erreur générique (ne pas indiquer si c'est l'email ou le MDP)
- [ ] CA-5 : Lien "Mot de passe oublié" visible

**Tests d'acceptation :**
```gherkin
Scénario : Connexion réussie
  Étant donné que je saisis des identifiants valides
  Quand je tape "Se connecter"
  Alors je suis redirigé vers Home avec animation

Scénario : Biométrie
  Étant donné que la biométrie est activée
  Quand j'ouvre l'app
  Alors la biométrie est proposée automatiquement

Scénario : Identifiants incorrects
  Étant donné que je saisis un mauvais mot de passe
  Quand je tape "Se connecter"
  Alors "Identifiants incorrects" s'affiche sans préciser lequel
  Et après 5 tentatives le compte est temporairement verrouillé (15min)
```

---

#### US-005 · Récupération de mot de passe

**En tant que** utilisateur ayant oublié son mot de passe
**Je veux** le réinitialiser rapidement
**Afin de** retrouver l'accès à mon compte

**Critères d'acceptation :**
- [ ] CA-1 : Saisie email → email de reset envoyé en < 30s
- [ ] CA-2 : Lien de reset valide 24h
- [ ] CA-3 : Nouveau mot de passe conforme aux règles de sécurité
- [ ] CA-4 : Confirmation de changement + déconnexion de toutes les sessions

**Tests d'acceptation :**
```gherkin
Scénario : Reset réussi
  Étant donné que je saisis mon email enregistré
  Quand je tape "Envoyer le lien"
  Alors un email avec lien de reset est envoyé
  Et un message de confirmation s'affiche

Scénario : Email inconnu
  Étant donné que je saisis un email non enregistré
  Alors le même message de confirmation s'affiche (sécurité)
```

---

### EPIC 2 — Recherche & Booking

---

#### US-010 · Recherche de voyage

**En tant que** voyageur
**Je veux** rechercher un voyage Velvet en quelques secondes
**Afin de** trouver le train qui correspond à mon besoin

**Critères d'acceptation :**
- [ ] CA-1 : Champs : Départ, Arrivée, Date, Nombre de voyageurs
- [ ] CA-2 : Autocomplétion des gares (debounce 300ms)
- [ ] CA-3 : Swap Départ/Arrivée en 1 tap avec animation
- [ ] CA-4 : Sélecteur de date avec calendrier (prix indicatifs affichés par jour)
- [ ] CA-5 : Recherches récentes affichées sous le formulaire
- [ ] CA-6 : Destinations suggérées par l'IA (basées sur l'historique)
- [ ] CA-7 : Aller simple / Aller-retour toggle

**Tests d'acceptation :**
```gherkin
Scénario : Recherche standard
  Étant donné que je remplis Départ=Paris, Arrivée=Bordeaux, Date=demain
  Quand je tape "Rechercher"
  Alors les résultats s'affichent en < 2 secondes

Scénario : Swap gares
  Étant donné que Départ=Paris et Arrivée=Bordeaux
  Quand je tape l'icône swap
  Alors Départ=Bordeaux et Arrivée=Paris avec animation rotate

Scénario : Suggestion IA
  Étant donné que j'ai voyagé 3x Paris→Bordeaux le vendredi
  Quand j'ouvre la recherche un vendredi
  Alors "Paris → Bordeaux" est suggéré en premier avec badge "Recommandé"
```

---

#### US-011 · Calendrier prix intelligent

**En tant que** voyageur flexible sur les dates
**Je veux** voir les prix sur un calendrier mensuel
**Afin de** choisir la date la moins chère

**Critères d'acceptation :**
- [ ] CA-1 : Calendrier mensuel avec prix par jour (vert=cheap, orange=moyen, rouge=cher)
- [ ] CA-2 : Prédiction IA : "Les prix vont augmenter dans 2 jours" avec badge lilac
- [ ] CA-3 : Vue "Mois le moins cher" disponible
- [ ] CA-4 : Sélection d'une date redirige vers les résultats filtrés
- [ ] CA-5 : Skeleton loading pendant le chargement des prix

**Tests d'acceptation :**
```gherkin
Scénario : Affichage calendrier
  Étant donné que je suis sur la sélection de date
  Quand le calendrier se charge
  Alors chaque jour affiche un prix indicatif coloré

Scénario : Prédiction prix
  Étant donné que les prix vont augmenter prochainement
  Quand j'affiche le calendrier
  Alors un encart IA "Réservez avant [date]" s'affiche
```

---

#### US-012 · Liste des résultats

**En tant que** voyageur
**Je veux** voir tous les trains disponibles pour mon trajet
**Afin de** choisir celui qui correspond le mieux à mes besoins

**Critères d'acceptation :**
- [ ] CA-1 : Carte par train : heure départ, heure arrivée, durée, prix, disponibilité
- [ ] CA-2 : Badge "Meilleur rapport qualité/prix" (IA) sur la suggestion optimale
- [ ] CA-3 : Filtres : Prix, Heure départ, Classe (1ère / 2ème)
- [ ] CA-4 : Indicateur de remplissage (Très dispo / Quelques places / Dernières places)
- [ ] CA-5 : Animation entrée des cartes (stagger 50ms par carte)
- [ ] CA-6 : Pull-to-refresh

**Tests d'acceptation :**
```gherkin
Scénario : Résultats chargés
  Étant donné que la recherche Paris→Bordeaux demain est effectuée
  Quand les résultats s'affichent
  Alors les trains sont triés par heure de départ
  Et le train recommandé par l'IA est mis en avant

Scénario : Filtre prix
  Étant donné que j'applique un filtre prix croissant
  Alors les trains sont retriés immédiatement avec animation
```

---

#### US-013 · Sélection de siège

**En tant que** voyageur
**Je veux** choisir mon siège précis dans le train
**Afin de** voyager dans les meilleures conditions

**Critères d'acceptation :**
- [ ] CA-1 : Vue wagon interactive (plan 2D) avec couleurs : libre (vert), occupé (gris), ma sélection (lilac)
- [ ] CA-2 : Navigation entre wagons par swipe ou liste
- [ ] CA-3 : Filtres siège : Fenêtre / Couloir, Sens de marche, Calme, Prise USB
- [ ] CA-4 : Suggestion IA : "Votre siège habituel 12A est libre" si historique > 3 voyages
- [ ] CA-5 : Siège sélectionné visible en résumé fixe en bas d'écran
- [ ] CA-6 : Option "Choisir pour moi" (IA sélectionne le meilleur dispo)

**Tests d'acceptation :**
```gherkin
Scénario : Sélection manuelle
  Étant donné que la carte wagon est affichée
  Quand je tape sur un siège libre
  Alors le siège passe en lilac et le résumé bas se met à jour

Scénario : Suggestion IA
  Étant donné que j'ai pris le siège 12A lors de mes 3 derniers voyages
  Quand j'arrive sur la sélection
  Alors une suggestion "12A · Votre habituel · Disponible" s'affiche en premier

Scénario : Siège occupé
  Quand je tape sur un siège gris
  Alors rien ne se passe (non sélectionnable)
```

---

#### US-014 · Récapitulatif & Informations voyageur

**En tant que** voyageur
**Je veux** vérifier mon voyage et renseigner mes informations en un minimum d'étapes
**Afin de** finaliser ma réservation rapidement

**Critères d'acceptation :**
- [ ] CA-1 : Récap complet : trajet, date, siège, prix total (TTC)
- [ ] CA-2 : Nom/Prénom pré-rempli depuis le profil
- [ ] CA-3 : Ajout de voyageurs supplémentaires simplifié
- [ ] CA-4 : Option carte de réduction (Avantage, Senior, etc.)
- [ ] CA-5 : Possibilité d'ajouter un bagage (si option dispo)

**Tests d'acceptation :**
```gherkin
Scénario : Infos pré-remplies
  Étant donné que je suis connecté avec un profil complet
  Quand j'arrive sur le récapitulatif
  Alors nom, prénom et email sont déjà renseignés

Scénario : Voyageur supplémentaire
  Quand j'ajoute un voyageur
  Alors un formulaire compact apparaît en bas de page
```

---

#### US-015 · Paiement

**En tant que** voyageur
**Je veux** payer mon billet de façon sécurisée et rapide
**Afin de** finaliser ma réservation sans friction

**Critères d'acceptation :**
- [ ] CA-1 : Apple Pay et Google Pay en priorité (1 tap)
- [ ] CA-2 : Carte bancaire sauvegardée en option
- [ ] CA-3 : Ajout nouvelle carte CB (Stripe)
- [ ] CA-4 : Indicateur de sécurité (SSL, PCI DSS)
- [ ] CA-5 : Timeout de 10 minutes sur le panier (timer visible)
- [ ] CA-6 : Animation de succès post-paiement (confetti ou pulse vert)

**Tests d'acceptation :**
```gherkin
Scénario : Paiement Apple Pay
  Étant donné que Apple Pay est configuré
  Quand je tape "Payer avec Apple Pay"
  Alors Face ID est demandé
  Et si validé, la confirmation apparaît en < 3s

Scénario : Timeout panier
  Étant donné que le panier est ouvert depuis 10 minutes
  Alors une modale "Votre sélection a expiré" s'affiche
  Et je suis renvoyé aux résultats

Scénario : Échec paiement
  Étant donné que la carte est refusée
  Alors un message clair s'affiche
  Et les autres moyens de paiement sont proposés
```

---

#### US-016 · Confirmation & Ticket Digital

**En tant que** voyageur ayant payé
**Je veux** recevoir immédiatement mon billet digital
**Afin de** voyager sereinement

**Critères d'acceptation :**
- [ ] CA-1 : Écran de confirmation avec animation success (check animé, couleur verte)
- [ ] CA-2 : Billet sous forme de carte glassmorphism : trajet, date, siège, QR code
- [ ] CA-3 : Email de confirmation envoyé en < 30s
- [ ] CA-4 : Billet accessible offline (stockage local chiffré)
- [ ] CA-5 : Partage du billet (lien + PDF)

**Tests d'acceptation :**
```gherkin
Scénario : Confirmation réussie
  Étant donné que le paiement est validé
  Alors l'écran de confirmation s'affiche avec animation
  Et le billet est accessible dans "Mes voyages" immédiatement

Scénario : Accès offline
  Étant donné que je suis sans connexion
  Quand j'ouvre mon billet
  Alors le QR code s'affiche correctement (cache local)
```

---

#### US-017 · Ajout au Wallet

**En tant que** voyageur
**Je veux** ajouter mon billet à Apple Wallet ou Google Wallet
**Afin de** l'avoir toujours accessible même sans ouvrir l'app

**Critères d'acceptation :**
- [ ] CA-1 : Bouton "Ajouter à Apple Wallet / Google Wallet" sur l'écran billet
- [ ] CA-2 : Pass Wallet avec design Velvet (couleurs brand)
- [ ] CA-3 : Mise à jour automatique du pass en cas de changement de siège ou retard
- [ ] CA-4 : Notification Wallet activée automatiquement (H-2 départ)

**Tests d'acceptation :**
```gherkin
Scénario : Ajout Wallet réussi
  Quand je tape "Ajouter à Apple Wallet"
  Alors le pass Velvet apparaît dans Apple Wallet
  Et une notification est programmée pour H-2 départ

Scénario : Retard → update Wallet
  Étant donné qu'un retard de 20 min est détecté
  Alors le pass Wallet se met à jour automatiquement
  Et une notification push informe le voyageur
```

---

### EPIC 3 — Mes Voyages

---

#### US-020 · Liste des voyages à venir

**En tant que** voyageur
**Je veux** voir tous mes prochains voyages d'un coup d'œil
**Afin de** m'organiser et anticiper

**Critères d'acceptation :**
- [ ] CA-1 : Liste chronologique des voyages à venir avec carte résumée
- [ ] CA-2 : Carte : trajet, date, heure, siège, statut (Confirmé / En retard / Annulé)
- [ ] CA-3 : Badge de statut coloré et temps restant ("Dans 2h30")
- [ ] CA-4 : Voyage imminent (< 3h) mis en avant en haut de liste avec carte élargie
- [ ] CA-5 : Pull-to-refresh, loading skeleton

**Tests d'acceptation :**
```gherkin
Scénario : Voyage imminent mis en avant
  Étant donné que j'ai un train dans 2h
  Quand j'ouvre "Mes voyages"
  Alors ce train s'affiche en premier avec carte élargie et compte à rebours

Scénario : Aucun voyage
  Étant donné que je n'ai aucun voyage réservé
  Alors un état vide illustré s'affiche avec CTA "Réserver un voyage"
```

---

#### US-021 · Historique des voyages

**En tant que** voyageur
**Je veux** consulter mes voyages passés
**Afin de** retrouver un billet ou renouveler un voyage

**Critères d'acceptation :**
- [ ] CA-1 : Liste des voyages passés, triés par date (plus récent en premier)
- [ ] CA-2 : Filtres : date, trajet, montant
- [ ] CA-3 : Action rapide "Renouveler ce voyage" (pré-remplit la recherche)
- [ ] CA-4 : Export PDF de l'ensemble des billets (note de frais)

**Tests d'acceptation :**
```gherkin
Scénario : Renouveler
  Étant donné que je suis sur un voyage passé Paris→Bordeaux
  Quand je tape "Renouveler"
  Alors la recherche est pré-remplie avec ce trajet et la date de demain
```

---

#### US-022 · Détail d'un voyage

**En tant que** voyageur
**Je veux** voir tous les détails de mon voyage
**Afin de** préparer mon trajet

**Critères d'acceptation :**
- [ ] CA-1 : Informations complètes : trajet, gares, quai (si disponible), wagon, siège
- [ ] CA-2 : QR code visible immédiatement
- [ ] CA-3 : Carte de la gare d'arrivée (plan intégré)
- [ ] CA-4 : Correspondances suggérées (bus, métro depuis la gare d'arrivée)
- [ ] CA-5 : Option "Modifier mon siège" (si disponible)

---

#### US-023 · QR Code billet

**En tant que** voyageur
**Je veux** présenter mon billet au contrôleur via QR code
**Afin de** voyager sans billet papier

**Critères d'acceptation :**
- [ ] CA-1 : QR code affiché en grand, lisible à 50cm
- [ ] CA-2 : Luminosité écran maximisée automatiquement
- [ ] CA-3 : QR code fonctionnel offline (généré et signé localement)
- [ ] CA-4 : QR code dynamique (rotation toutes les 60s pour anti-fraude)

---

#### US-024 · Partage de voyage

**En tant que** voyageur
**Je veux** partager les détails de mon voyage
**Afin d'** informer mes proches de mes horaires

**Critères d'acceptation :**
- [ ] CA-1 : Partage via lien universel (WhatsApp, iMessage, email)
- [ ] CA-2 : Le lien affiche : trajet, heure arrivée, gare
- [ ] CA-3 : Option d'ajout automatique à l'agenda (iCal, Google Cal)

---

### EPIC 4 — Live Journey (Expérience In-Train)

---

#### US-030 · Position du train en temps réel

**En tant que** voyageur en déplacement
**Je veux** voir où se trouve mon train sur la carte
**Afin de** suivre l'avancement de mon voyage

**Critères d'acceptation :**
- [ ] CA-1 : Carte animée avec position du train (actualisation toutes les 30s)
- [ ] CA-2 : Prochain arrêt mis en avant, distance et temps estimé
- [ ] CA-3 : Barre de progression du trajet (% parcouru)
- [ ] CA-4 : Mode "En voyage" activé automatiquement à H-15min du départ
- [ ] CA-5 : Carte utilisable offline (cache des tuiles)

**Tests d'acceptation :**
```gherkin
Scénario : Mode en voyage
  Étant donné que mon train part dans 15 minutes
  Quand j'ouvre l'app
  Alors le mode "En voyage" s'active automatiquement
  Et la carte de position est en premier plan

Scénario : Offline
  Étant donné que je suis sans connexion (tunnel)
  Alors la dernière position connue s'affiche avec indicateur "Hors ligne"
```

---

#### US-031 · Affluence prédite par wagon

**En tant que** voyageur
**Je veux** connaître l'affluence dans chaque wagon
**Afin de** me positionner confortablement

**Critères d'acceptation :**
- [ ] CA-1 : Vue wagon avec jauge d'affluence (vert/orange/rouge)
- [ ] CA-2 : Prédiction IA de l'affluence à l'embarquement (avant le départ)
- [ ] CA-3 : Suggestion "Le wagon 4 est plus calme aujourd'hui"
- [ ] CA-4 : Actualisation en temps réel pendant le voyage

---

#### US-032 · Heure d'arrivée prédite (IA)

**En tant que** voyageur
**Je veux** connaître l'heure d'arrivée prévue avec fiabilité
**Afin de** organiser mes correspondances

**Critères d'acceptation :**
- [ ] CA-1 : Heure d'arrivée prédite par l'IA (météo, historique réseau, état rame)
- [ ] CA-2 : Intervalle de confiance affiché ("Arrivée prévue 14h32 ± 3min — Confiance 87%")
- [ ] CA-3 : Alerte si risque de retard détecté (> 5min)
- [ ] CA-4 : Comparaison heure officielle vs prédiction IA

**Tests d'acceptation :**
```gherkin
Scénario : Prédiction normale
  Étant donné que le train est en cours
  Alors "Arrivée estimée 14h32 · Confiance 92%" s'affiche
  Et la couleur est verte (bonne confiance)

Scénario : Risque retard
  Étant donné que l'IA détecte un risque de retard de 12 min
  Alors une alerte orange "Possible retard ~12 min" s'affiche
  Avant même l'annonce officielle
```

---

#### US-033 · Commande de services à la place

**En tant que** voyageur en 1ère classe
**Je veux** commander repas et boissons depuis mon siège
**Afin de** vivre une expérience premium sans me déplacer

**Critères d'acceptation :**
- [ ] CA-1 : Menu digital disponible après le départ
- [ ] CA-2 : Commande simple (tap item → panier → confirmation)
- [ ] CA-3 : Paiement via méthode sauvegardée (sans re-saisie)
- [ ] CA-4 : Statut commande (Envoyée / En préparation / En route)
- [ ] CA-5 : Notification push quand la commande arrive

---

#### US-034 · Statut Wifi bord

**En tant que** voyageur
**Je veux** connaître la qualité du wifi à bord
**Afin de** planifier mon travail pendant le trajet

**Critères d'acceptation :**
- [ ] CA-1 : Indicateur wifi (Excellent / Correct / Faible / Indisponible)
- [ ] CA-2 : Zones de couverture prévisionnelles (tunnels, sections sans réseau)
- [ ] CA-3 : Connexion automatique au wifi Velvet si accord préalable

---

#### US-035 · Mode "En Voyage" Automatique

**En tant que** voyageur
**Je veux** que l'app bascule automatiquement en mode voyage
**Afin d'** avoir les informations utiles sans chercher

**Critères d'acceptation :**
- [ ] CA-1 : Activation automatique H-15 avant le départ
- [ ] CA-2 : Interface simplifiée : position, heure arrivée, services
- [ ] CA-3 : Désactivation automatique 15 min après l'arrivée
- [ ] CA-4 : Option de désactivation manuelle

---

### EPIC 5 — IA & Personnalisation

---

#### US-040 · Recommandations personnalisées

**En tant que** voyageur régulier
**Je veux** recevoir des suggestions de voyages adaptées à mes habitudes
**Afin de** découvrir des opportunités sans chercher

**Critères d'acceptation :**
- [ ] CA-1 : Carousel de recommandations sur le home (min 3, max 6)
- [ ] CA-2 : Badge "Pour vous · IA" avec icône lilac sur chaque carte
- [ ] CA-3 : Explication simple : "Basé sur vos voyages du vendredi"
- [ ] CA-4 : Action rapide "Voir les disponibilités" sur chaque carte
- [ ] CA-5 : Possibilité de masquer une suggestion ("Pas intéressé")

**Tests d'acceptation :**
```gherkin
Scénario : Recommandation basée sur l'historique
  Étant donné que j'ai voyagé Paris→Bordeaux 4 vendredi de suite
  Quand j'ouvre l'app un mercredi
  Alors "Paris → Bordeaux · Vendredi prochain · À partir de €29" est suggéré

Scénario : Pas intéressé
  Quand je rejette une suggestion
  Alors elle disparaît et n'est plus proposée pendant 30 jours
```

---

#### US-041 · Calendrier prix avec prédiction IA

**En tant que** voyageur flexible
**Je veux** que l'IA me dise si les prix vont monter ou baisser
**Afin de** réserver au meilleur moment

**Critères d'acceptation :**
- [ ] CA-1 : Icône trend sur chaque jour (↑ ↓ →) avec couleur
- [ ] CA-2 : Message contextuel : "Les prix augmentent dans 3 jours pour ce trajet"
- [ ] CA-3 : "Meilleur moment pour réserver" mis en évidence
- [ ] CA-4 : Précision du modèle affichée (ex: "Prédiction à 83%")

---

#### US-042 · Apprentissage des préférences siège

**En tant que** voyageur régulier
**Je veux** que l'app mémorise mes préférences de siège
**Afin de** ne pas reconfigurer à chaque voyage

**Critères d'acceptation :**
- [ ] CA-1 : Après 3 voyages avec le même type de siège, suggestion automatique
- [ ] CA-2 : Préférences éditables dans le profil
- [ ] CA-3 : Mémorisation : fenêtre/couloir, sens marche, wagons silencieux
- [ ] CA-4 : Notification si le siège habituel est occupé et proposition d'alternative

---

#### US-043 · Alertes prix intelligentes

**En tant que** voyageur
**Je veux** être alerté quand le prix d'un trajet que je surveille baisse
**Afin de** ne pas rater une bonne offre

**Critères d'acceptation :**
- [ ] CA-1 : Ajout d'un trajet en surveillance depuis la recherche
- [ ] CA-2 : Notification push quand le prix baisse de > 15%
- [ ] CA-3 : Max 3 trajets surveillés simultanément (freemium)
- [ ] CA-4 : Durée de surveillance : 7 jours par défaut, renouvelable

---

#### US-044 · Profil voyageur affaires

**En tant que** voyageur professionnel
**Je veux** un mode "Affaires" adapté à mes besoins
**Afin de** optimiser mes déplacements pro

**Critères d'acceptation :**
- [ ] CA-1 : Mode "Voyageur affaires" activable dans le profil
- [ ] CA-2 : Suggestions prioritairement en 1ère classe, horaires business
- [ ] CA-3 : Note de frais générée automatiquement (PDF) par voyage
- [ ] CA-4 : Facture TVA téléchargeable pour chaque voyage

---

#### US-045 · Score de confiance arrivée

**En tant que** voyageur
**Je veux** voir la probabilité que mon train arrive à l'heure
**Afin de** anticiper mes correspondances

**Critères d'acceptation :**
- [ ] CA-1 : Score visible dès la liste des résultats ("98% à l'heure historiquement")
- [ ] CA-2 : Détail du calcul accessible : météo, historique ligne, état rame
- [ ] CA-3 : Score mis à jour en temps réel pendant le voyage
- [ ] CA-4 : Couleur : vert > 90%, orange 70-90%, rouge < 70%

---

#### US-046 · Notifications push contextuelles

**En tant que** voyageur
**Je veux** recevoir des notifications pertinentes et non intrusives
**Afin de** rester informé sans être spammé

**Critères d'acceptation :**
- [ ] CA-1 : Notification H-24 : "Votre train demain — tout est prêt"
- [ ] CA-2 : Notification H-2 : "Départ dans 2h · Voici votre billet"
- [ ] CA-3 : Notification en cas de changement de quai
- [ ] CA-4 : Notification si retard détecté (proactif)
- [ ] CA-5 : Paramétrage granulaire dans les réglages
- [ ] CA-6 : Quiet hours respectées (22h–7h sauf urgence)

---

### EPIC 6 — Gestion des Perturbations

---

#### US-050 · Alerte proactive de retard

**En tant que** voyageur
**Je veux** être prévenu d'un retard AVANT qu'il soit officiel
**Afin de** réorganiser mon planning à temps

**Critères d'acceptation :**
- [ ] CA-1 : Détection proactive via modèle IA (météo, réseau, historique)
- [ ] CA-2 : Notification push "Risque de retard détecté · ~15 min" avant annonce officielle
- [ ] CA-3 : Message explicatif : "Fort trafic sur la LGV Tours-Bordeaux"
- [ ] CA-4 : Mise à jour en temps réel si le retard évolue

**Tests d'acceptation :**
```gherkin
Scénario : Détection proactive
  Étant donné qu'une tempête affecte la LGV Atlantique
  Quand l'IA prédit un retard probable de 20 min
  Alors une notification "Retard probable · 20 min estimés" est envoyée
  Avant l'annonce officielle de SNCF Réseau

Scénario : Retard confirmé
  Quand le retard est confirmé officiellement
  Alors la notification est mise à jour avec la durée exacte
```

---

#### US-051 · Rebooking en 1 tap

**En tant que** voyageur impacté par une perturbation
**Je veux** rebooker sur un autre train en 1 tap
**Afin de** minimiser l'impact sur mon planning

**Critères d'acceptation :**
- [ ] CA-1 : CTA "Changer de train" visible immédiatement en cas de perturbation
- [ ] CA-2 : Options alternatives pré-sélectionnées par l'IA (meilleur compromis délai/confort)
- [ ] CA-3 : Rebooking sans frais si perturbation ≥ 30 min
- [ ] CA-4 : Confirmation en < 2 taps
- [ ] CA-5 : Nouveau billet généré immédiatement

**Tests d'acceptation :**
```gherkin
Scénario : Rebooking simple
  Étant donné que mon train a 45 min de retard
  Quand je tape "Changer de train"
  Alors 3 alternatives s'affichent (prochains trains disponibles)
  Et le meilleur choix IA est mis en avant
  Quand je confirme
  Alors mon nouveau billet est disponible immédiatement
```

---

#### US-052 · Remboursement automatique

**En tant que** voyageur
**Je veux** être remboursé automatiquement en cas d'annulation ou retard significatif
**Afin de** ne pas avoir à faire des démarches

**Critères d'acceptation :**
- [ ] CA-1 : Remboursement automatique déclenché si retard > 60 min ou annulation
- [ ] CA-2 : Notification "Remboursement de €XX initié" avec délai estimé
- [ ] CA-3 : Suivi du remboursement dans "Mes voyages"
- [ ] CA-4 : Option bon d'achat Velvet (+10%) en alternative au remboursement

---

#### US-053 · Plan B suggéré

**En tant que** voyageur impacté par une perturbation majeure
**Je veux** voir toutes mes options alternatives
**Afin de** choisir la meilleure solution

**Critères d'acceptation :**
- [ ] CA-1 : Si aucun train disponible : suggestion combinaisons (train+bus, train+taxi)
- [ ] CA-2 : Estimation coût total de chaque option
- [ ] CA-3 : Booking de l'option choisie directement depuis l'app

---

#### US-054 · Communication en direct

**En tant que** voyageur en situation de perturbation
**Je veux** suivre les informations en direct
**Afin de** rester informé et calme

**Critères d'acceptation :**
- [ ] CA-1 : Feed d'informations live sur l'écran perturbation
- [ ] CA-2 : Accès au chat support (bot + humain si nécessaire)
- [ ] CA-3 : Heure de prochaine mise à jour annoncée

---

### EPIC 7 — Profil & Fidélité

---

#### US-060 · Gestion du profil

**En tant que** utilisateur
**Je veux** gérer mon profil et mes informations personnelles
**Afin de** personnaliser mon expérience

**Critères d'acceptation :**
- [ ] CA-1 : Modification : photo, prénom, nom, email, téléphone
- [ ] CA-2 : Gestion des documents de voyage (CNI, passeport)
- [ ] CA-3 : Préférences de voyage (siège, repas, accessibilité)
- [ ] CA-4 : Langue de l'app (FR/EN)

---

#### US-061 · Programme de fidélité

**En tant que** voyageur régulier
**Je veux** cumuler des points à chaque voyage
**Afin de** bénéficier d'avantages exclusifs

**Critères d'acceptation :**
- [ ] CA-1 : 1 point par euro dépensé
- [ ] CA-2 : Niveaux : Vert (0-999pts) → Argent (1000-4999pts) → Or (5000+pts)
- [ ] CA-3 : Avantages par niveau : upgrade, salon, annulation gratuite
- [ ] CA-4 : Barre de progression vers le niveau suivant visible sur le profil
- [ ] CA-5 : Points utilisables en réduction lors du paiement

**Tests d'acceptation :**
```gherkin
Scénario : Gain de points
  Étant donné que j'ai payé un billet à €45
  Quand le voyage est terminé
  Alors 45 points sont crédités sur mon compte
  Et une notification "45 points gagnés !" est envoyée

Scénario : Passage de niveau
  Étant donné que j'atteins 1000 points
  Alors une animation de niveau "Argent" s'affiche
  Et les nouveaux avantages sont présentés
```

---

#### US-062 · Statistiques de voyage

**En tant que** voyageur régulier
**Je veux** voir mes statistiques de voyage
**Afin de** mieux comprendre mes habitudes et CO2 économisé

**Critères d'acceptation :**
- [ ] CA-1 : Nombre total de voyages, km parcourus, temps à bord
- [ ] CA-2 : Équivalent CO2 économisé vs voiture/avion
- [ ] CA-3 : Trajet favori, gare favorite
- [ ] CA-4 : Graphique mensuel des dépenses

---

#### US-063 · Préférences & Paramètres

**En tant que** utilisateur
**Je veux** contrôler tous les paramètres de l'app
**Afin de** personnaliser mon expérience

**Critères d'acceptation :**
- [ ] CA-1 : Thème : clair / sombre / système
- [ ] CA-2 : Notifications : paramétrage granulaire par type
- [ ] CA-3 : Biométrie : activation/désactivation
- [ ] CA-4 : Données & confidentialité : export, suppression
- [ ] CA-5 : Accessibilité : taille de texte, contraste élevé

---

#### US-064 · Cartes de paiement

**En tant que** utilisateur
**Je veux** gérer mes moyens de paiement enregistrés
**Afin de** payer rapidement à chaque réservation

**Critères d'acceptation :**
- [ ] CA-1 : Ajout / suppression de cartes bancaires
- [ ] CA-2 : Carte par défaut configurable
- [ ] CA-3 : Affichage : type, 4 derniers chiffres, date d'expiration
- [ ] CA-4 : Alerte si carte expire dans < 30 jours

---

## Stratégie de Test

### Pyramide de test

```
         /\
        /  \      E2E Tests (5%)
       /----\     → Parcours booking complet
      /      \    Integration Tests (25%)
     /--------\   → BLoC + Repository, API mocked
    /          \  Unit Tests (70%)
   /------------\ → UseCases, Entities, BLoC logic
```

### Standards de qualité

| Métrique | Objectif |
|---|---|
| Couverture globale | ≥ 80% |
| Couverture domain/ | ≥ 95% |
| Couverture presentation/bloc/ | ≥ 90% |
| Temps de build CI | < 5 min |
| Taille APK release | < 25 MB |
| Cold start time | < 2s |
| Frame rate animations | 60fps (120fps sur appareils compatibles) |

### Conventions de test

```dart
// Unit test BLoC — convention
group('SearchBloc', () {
  blocTest<SearchBloc, SearchState>(
    'emits [Loading, Loaded] when search succeeds',
    build: () => SearchBloc(searchTrains: mockUseCase),
    act: (bloc) => bloc.add(SearchRequested(query: validQuery)),
    expect: () => [isA<SearchLoading>(), isA<SearchLoaded>()],
  );
});
```

---

## Roadmap de Livraison

| Phase | Épics | Période |
|---|---|---|
| **MVP Alpha** | Onboarding, Booking (base), Mes Voyages | Q1 2027 |
| **Beta** | Live Journey, Perturbations, Wallet | Q2 2027 |
| **Launch** | IA Personnalisation, Fidélité, Services bord | Q3 2027 |
| **Post-launch** | Mode Affaires, Statistiques avancées, Plan B | Q4 2027 |

---

*Document maintenu par l'équipe Produit Velvet — v1.0 · Mars 2026*
