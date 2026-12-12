# Introduction

> **Ebony est un framework pour OWL qui apporte une structure, des conventions et des outils pour construire des API maintenables, sans enfermer le développeur dans une boîte noire.**

**OWL** est un langage de programmation dont les mots-clés sont en français (`SI`, `ALORS`, `FIN`, `POUR TOUT`). Sa commande `owl` vérifie, exécute et teste un projet, et lance un serveur HTTP avec `owl serve`. Il n'a **aucun rapport** avec l'OWL du W3C (le *Web Ontology Language*). Ebony est un projet indépendant, non affilié à l'équipe d'OWL.

Ebony apporte à OWL ce que les frameworks apportent à leur langage : une façon cohérente de structurer un projet, d'écrire ses routes et d'exposer une application. Sa structure s'inspire d'[AdonisJS](https://adonisjs.com), un framework Node.js.

Ce dépôt est le **cœur** : la commande `ebony` et la petite bibliothèque d'exécution (`Eb*`) que chaque projet généré embarque. Le cœur contient :

- un **projet de départ** : `ebony new` écrit un service REST qui compile et démarre sous `owl serve` ;
- un **routeur** pour déclarer ses routes dans un seul fichier, avec groupes, ressources, routes nommées et middlewares ;
- un **contexte de requête** qui rassemble la requête et la réponse ;
- une **gestion centrale des erreurs** ;
- un **conteneur d'injection** ;
- des outils de diagnostic : `ebony doctor`, `ebony env`, `ebony request`.

Le code généré est du code OWL ordinaire, dans votre projet : vous le lisez, vous le modifiez, et il reste à vous.

> **Préversion 0.1.5.** Ebony est encore en développement : ses commandes, ses conventions et ses fonctionnalités peuvent évoluer.

## Pour qui

Ebony s'adresse aux développeurs OWL qui veulent une API structurée, avec des routes déclarées au même endroit, et qui veulent garder la main sur le code produit.

Aujourd'hui, le framework sert à faire des API REST. Les applications web et de bureau ne sont pas encore disponibles.

## Principes

**Votre code vous appartient.** Ebony génère du code OWL lisible dans votre projet et ne remplace jamais un fichier existant. Ebony ne supprime rien sans le dire : seule `ebony uninstall` supprime des fichiers, dans un périmètre borné et annoncé.

**Explicite plutôt que magique.** OWL n'a ni espaces de noms ni paquets : les noms globaux de la bibliothèque commencent donc par `Eb`. Rien n'est deviné : une route existe parce qu'elle est écrite dans `start/Routes.owl`.

**Des couches séparées.** Chaque accès au système (disque, horloge, sortie) passe par un contrat, avec un adaptateur réel et un adaptateur de test : on peut tester sans toucher au disque.

**Un cœur modulaire.** Le cœur ne dépend d'aucun module. Un module est un ensemble de fichiers qui s'ajoute à un projet avec `ebony add`.
