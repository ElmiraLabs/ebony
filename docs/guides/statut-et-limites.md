# Où en est Ebony

Ebony 0.1.5 est une **préversion** : c'est le cœur d'un framework d'applications pour OWL. Cette page dit ce qui est disponible et ce qui ne l'est pas encore. La direction prise est décrite dans la [feuille de route](https://github.com/ElmiraLabs/ebony/blob/main/ROADMAP.md).

## Disponible

- **Créer un projet** : `ebony new` écrit un projet qui compile et démarre sous `owl serve` ; `ebony init` ajoute Ebony à un projet OWL existant (voir [Adopter Ebony](adopter-un-projet.md)).
- **Un service qui démarre l'application** : journal JSON, `GET /health`, route d'exemple dans `start/Routes.owl`.
- **Configuration** : `.env`, `.env.secrets` et un schéma `config/env.json`, contrôlés au démarrage et par `ebony env`. Un projet neuf n'a ni variable ni schéma : ils apparaissent quand un module en déclare (voir [Configuration](configuration.md)).
- **Bibliothèque d'exécution** : le dossier `ebony/`, ignoré par git, restauré par `ebony restore` et aligné par `ebony upgrade`.
- **Diagnostic et essais** : `ebony doctor`, et `ebony request` pour envoyer une requête HTTP au service.
- **Plateformes** : Windows et Linux : voir [Ebony sous Linux](linux.md) et la [compatibilité](compatibilite.md).

## Pas encore disponible

Ebony est en cours de construction autour de son cœur ; l'ordre et le contenu des étapes sont dans la [feuille de route](https://github.com/ElmiraLabs/ebony/blob/main/ROADMAP.md). Rien de ce qui suit n'est disponible aujourd'hui :

- **Des modules** : `ebony add` sait en ajouter à un projet, mais aucun n'est publié pour l'instant.
- **La connexion d'un utilisateur** et la gestion des comptes.
- **Le téléversement de fichiers, l'envoi d'e-mails et la limitation de débit.**
- **Les applications web, de bureau et mobile.**
