# Ebony : feuille de route

Le framework d'applications pour le langage OWL, inspiré d'AdonisJS. Cette page dit ce que l'on construit et dans quel ordre.

> C'est une **direction**, pas un engagement : l'ordre peut changer, une étape peut être revue. Aucune date n'est donnée. Ebony est une préversion ; « disponible » veut dire ce que l'on peut installer aujourd'hui.

## Le cap

Ebony veut donner à OWL ce qu'AdonisJS donne à Node : une structure d'application claire, une commande qui écrit le code, et un cœur léger autour duquel s'ajoutent des modules. Le code généré vous appartient : vous le lisez et vous le modifiez.

## Disponible aujourd'hui : le cœur

- **Un projet prêt à tourner** : `ebony new` crée un projet qui compile et démarre sous `owl serve`, avec `ebony doctor`, `ebony env`, `ebony restore` et `ebony upgrade` pour le suivre.
- **Un fichier de routes** : vos routes s'écrivent dans `start/Routes.owl`, autour d'un **routeur** (routes nommées, groupes imbriqués, ressources, contraintes sur les paramètres).
- **Un contexte de requête** : la requête et la réponse au même endroit, avec un sac de données pour passer un état d'un middleware à la route.
- **Des middlewares** : enchaînement « en oignon », avec paramètres, au niveau du serveur, d'un groupe ou d'une route.
- **Une gestion centrale des erreurs** : un point unique qui décide de la réponse et du journal ; le détail d'une erreur du serveur ne sort jamais.
- **Un conteneur d'injection** : des fabriques rangées par nom, résolues à la demande.
- Windows et Linux, installation en une commande.

Le service natif d'OWL devient une porte d'entrée générée ; il reste disponible pour les cas particuliers.

## Ensuite

**Des modules facultatifs**, que l'on installe seulement si on en a besoin, comme dans AdonisJS : le cœur n'en dépend pas, ce sont eux qui dépendent du cœur.

- accès aux données, validation des requêtes, authentification ;
- sessions, messages flash et protection CSRF ;
- limitation du débit par route ;
- fichiers statiques servis par le routeur.

**Documentation.**

- Un guide par module, publié avec lui.
- Une première version stable, avec une promesse de compatibilité.

## Plus loin

- **Pages web** : des vues rendues côté serveur.
- **Applications de bureau**, avec la même structure.
- **Modules de tiers** : publier et installer un module écrit par d'autres.
- Temps réel (flux d'événements) et envoi de fichiers.

## Participer

Ebony est développé par ElmiraLabs. Les propositions et les retours passent par les tickets du dépôt [ElmiraLabs/ebony](https://github.com/ElmiraLabs/ebony).

---

Ebony est un projet indépendant pour le langage OWL (NeOwl) ; il n'est pas affilié à l'équipe d'OWL. Licence MIT, ElmiraLabs.