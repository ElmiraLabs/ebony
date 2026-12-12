# Glossaire

Les mots d'Ebony. Certains (service, route) n'ont pas le même sens en OWL et dans une application : la dernière section les sépare.

| Mot | Sens dans Ebony |
|---|---|
| **OWL** | Le langage de programmation dans lequel Ebony et les projets générés sont écrits (mots-clés français, commande `owl`). Sans rapport avec l'OWL du W3C, le Web Ontology Language des ontologies ; Ebony n'est pas affilié à l'équipe d'OWL. |
| **Projet** | Un dossier OWL (`projet.owl`) que désigne `ebony.conf` : voir [`ebony.conf`](ebony-conf.md). |
| **Kit** | Le point de départ d'un projet, noté dans `ebony.conf` (`projet.kit`). `slim` : le cœur seul. |
| **Module** | Une fonctionnalité facultative qu'`ebony add` ajoute à un projet, et que `ebony.conf` liste dans `modules`. Aucun n'est publié pour l'instant. |
| **Bibliothèque `ebony/`** | Le code d'exécution d'Ebony, copié dans le dossier `ebony/` du projet. Ignoré par git, restauré par `ebony restore`, aligné par `ebony upgrade`. Ne la modifiez pas. |
| **Application** | L'objet unique (`cEbApplication`) qui charge la configuration, ouvre le journal et démarre les composants. Le service le crée au démarrage. |
| **Composant** | Un élément qu'un module ajoute à l'application et qui s'ouvre au démarrage et se ferme à l'arrêt. Un projet neuf n'en a aucun. |
| **Route** | Une adresse et une méthode HTTP (`GET /`). Les routes d'un projet neuf se déclarent dans `start/Routes.owl`. |
| **Routeur** | Ce qui associe une requête à la route qui la traite (`cEbRouteur`). |
| **Contexte** | L'objet que reçoit une route et par lequel elle lit la requête et écrit la réponse (`cEbContexte`). |
| **Schéma de configuration** | `config/env.json` : la liste des variables, avec leur type : voir [Configuration](configuration.md). |
| **Santé** | La route `GET /api/health`, qui répond 200 tant que l'application tourne et 503 sinon. |

## Service OWL et service d'une application : deux choses

Un **`ServiceREST`** est un type d'OWL : un fichier qui déclare des routes et que `owl serve` monte. Le fichier `start/Service<Nom>.owl` d'un projet en est un : c'est lui qui démarre l'application, monte le routeur d'Ebony et répond à `/api/health`.

Quand un guide dit « le service » seul, il parle de ce `ServiceREST` ; on dit « le service OWL » quand il faut le distinguer d'une classe de votre application.

## Route d'OWL et route d'Ebony

Une `OpérationHTTP` est la façon native d'OWL de déclarer une route dans un `ServiceREST`. Le routeur d'Ebony déclare les siennes dans `start/Routes.owl` ; le service d'un projet créé par `ebony new` passe à ce routeur les requêtes qu'il reçoit (ses opérations `AiguilleGet`, `AiguillePost`…). Le guide [Adopter Ebony](adopter-un-projet.md) montre un service qui n'utilise que des `OpérationHTTP`.
