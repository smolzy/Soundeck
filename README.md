# SoundDex

SoundDex est un Pokédex de sons du quotidien. Il enregistre un court extrait,
le classe directement sur le téléphone avec YAMNet, puis ajoute la découverte
au carnet local. Les comptes, le classement, le fil communautaire et le chat
sont des fonctions facultatives qui utilisent Supabase.

## Démo et captures

Captures réelles de l’application exécutée sur un téléphone Android, et non
des maquettes. Les pseudos et le message du chat visibles pendant la capture ont
été anonymisés.

<p align="center">
  <img src="docs/demo.gif" width="270" alt="Démo animée de SoundDex sur Android">
</p>

Captures d’écran :

| Écran | Capture Android |
| --- | --- |
| Accueil et bouton d’écoute | [01-accueil.png](docs/screenshots/01-accueil.png) |
| Connexion | [02-connexion.png](docs/screenshots/02-connexion.png) |
| Inscription | [03-inscription.png](docs/screenshots/03-inscription.png) |
| Résultats de reconnaissance | [04-resultats.png](docs/screenshots/04-resultats.png) |
| Carnet / Pokédex | [05-carnet.png](docs/screenshots/05-carnet.png) |
| Fiche d’un son | [06-fiche-son.png](docs/screenshots/06-fiche-son.png) |
| Classement | [07-classement.png](docs/screenshots/07-classement.png) |
| Direct et chat | [08-direct.png](docs/screenshots/08-direct.png) |
| Profil et médailles | [09-profil.png](docs/screenshots/09-profil.png) |

## Fonctionnalités

- Enregistrement audio local et classification avec YAMNet (521 classes).
- Résultats de reconnaissance avec scores de confiance.
- Carnet SQLite, filtres, fiches de sons et rareté.
- Synchronisation différée des découvertes lorsque le réseau revient.
- Authentification et fonctionnalités communautaires facultatives via Supabase.
- Classement hebdomadaire et global, fil de découvertes, chat et profil.
- L’audio enregistré n’est pas envoyé à Supabase.

## Stack technique

- Flutter / Dart, ciblant Android en priorité.
- YAMNet TensorFlow Lite pour la classification hors ligne.
- `record` pour l’enregistrement, `tflite_flutter` pour l’inférence.
- `sqflite` pour la base locale et `path_provider` pour les fichiers audio.
- `supabase_flutter` pour l’authentification et les fonctionnalités sociales.
- `connectivity_plus` pour relancer la synchronisation au retour du réseau.

Le modèle YAMNet et son fichier de classes sont distribués sous licence Apache
2.0. Voir [assets/models/README.txt](assets/models/README.txt).

## Architecture

```text
lib/
  models/       Modèles de données et résultats
  screens/      Accueil, carnet, classement, Direct, profil, authentification
  services/     Enregistrement, YAMNet, SQLite, synchronisation, Supabase
  widgets/      Composants d’interface partagés
  theme/        Palette et thème

Téléphone (fonctionne hors ligne)      Supabase (facultatif, connecté)
┌───────────────────────────────┐      ┌──────────────────────────┐
│ Micro → YAMNet TFLite         │      │ Authentification         │
│ Audio local                   │      │ Profils et découvertes   │
│ Carnet SQLite (source fiable) │ ───► │ Classement et rareté     │
│ File des découvertes à sync.  │      │ Fil, messages, rapports  │
└───────────────────────────────┘      └──────────────────────────┘
```

Le carnet SQLite reste la source de vérité pour les découvertes de l’app. Une
perte de réseau ne bloque ni l’enregistrement ni la reconnaissance : les
découvertes non synchronisées sont conservées sur l’appareil puis renvoyées à
la connexion.

## Lancer l’application

Installe Flutter et Android SDK, puis récupère les dépendances :

```powershell
flutter pub get
```

Pour les fonctions Supabase, utilise l’URL du projet et sa clé publique
`anon`/`publishable` au lancement :

```powershell
flutter run `
  --dart-define=SUPABASE_URL=https://ton-projet.supabase.co `
  --dart-define=SUPABASE_ANON_KEY=ta-cle-anon
```

Ces variables ne sont pas chargées depuis `.env` automatiquement. Le modèle
reste local, mais compte et fonctions sociales sont indisponibles si les
paramètres Supabase ne sont pas fournis. Le fichier [.env.example](.env.example)
montre les noms de variables attendus; les fichiers `.env` réels sont ignorés
par Git. N’intègre jamais une clé `sb_secret_` ou `service_role` dans
l’application.

Lancer les contrôles du projet :

```powershell
flutter analyze
flutter test
```

### Configuration Supabase

Configure le schéma et les politiques RLS du projet avant d’utiliser les
fonctions communautaires. La suppression sûre d’un compte utilise la fonction
SQL [`delete_current_user`](supabase/migrations/20261130_delete_current_user.sql) :
exécute cette migration dans le SQL Editor Supabase. Elle supprime le compte
authentifié et les données serveur associées, mais conserve le carnet et les
fichiers audio locaux.

## Confidentialité

- Le microphone sert à enregistrer le son que l’utilisateur choisit
  d’identifier. La classification s’effectue localement sur le téléphone.
- **Les fichiers audio ne quittent pas l’appareil** et ne sont pas transmis à
  Supabase.
- Si l’utilisateur choisit les fonctions sociales, les données serveur
  comprennent son adresse courriel (gérée par Supabase Auth), son pseudo, ses
  découvertes (classe, score et date), ses messages et ses signalements.
- Le carnet local et les enregistrements restent sur l’appareil. La suppression
  du compte ne les efface pas.
- Voir [Politique de confidentialité](PRIVACY.md) pour le résumé complet.

## Licence

Le code de SoundDex est publié sous licence MIT, voir [LICENSE](LICENSE).
Les modèles, polices et autres ressources tierces restent soumis à leurs
licences respectives.
