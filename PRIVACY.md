# Politique de confidentialité — SoundDex

SoundDex traite l’audio directement sur l’appareil. **Les enregistrements ne
sont ni téléversés ni envoyés à un serveur.**

## Données locales

Les extraits audio enregistrés, les résultats de reconnaissance et les
découvertes du carnet sont conservés localement sur le téléphone. Les
découvertes en attente de synchronisation restent sur l’appareil jusqu’à ce
qu’une connexion soit disponible.

## Données Supabase (facultatif)

Lorsque l’utilisateur crée un compte ou utilise les fonctions sociales,
SoundDex transmet à l’instance Supabase configurée :

- l’adresse courriel et les données d’authentification nécessaires au compte;
- le pseudo du profil;
- les découvertes (identifiant et nom de classe, score, date);
- les messages envoyés et les signalements créés.

Ces données servent à l’authentification, à la synchronisation, au classement,
au fil communautaire et au chat. Les règles d’accès sont gérées par Supabase
RLS. SoundDex n’utilise aucun service d’IA distant ni aucune API payante.

## Suppression et contrôle

L’utilisateur peut se déconnecter ou demander la suppression de son compte
depuis son profil. La suppression retire les données serveur associées au
compte, sous réserve de la configuration de la fonction SQL Supabase
documentée dans le README. Elle ne supprime pas le carnet ni les fichiers
audio locaux; ceux-ci peuvent être supprimés depuis l’appareil.

## Contact

Pour toute question relative à la confidentialité, contactez le mainteneur du
projet via le dépôt GitHub SoundDex.
