<div align="center">

<img src="assets/logo-ebony.png" width="200" alt="Logo Ebony : une tête d'éléphant souriant, oreilles orange">

# Ebony

**Le cœur du framework Ebony : des applications OWL structurées, générées par une commande.**

Inspiré d'AdonisJS, pour le langage de programmation [OWL](https://github.com/followthewhiteowl/neowl) (sans rapport avec l'OWL du W3C, le Web Ontology Language).

[![Version 0.1.5](https://img.shields.io/badge/Version-0.1.5-orange?style=for-the-badge)](https://github.com/ElmiraLabs/ebony/releases)
[![Licence MIT](https://img.shields.io/github/license/ElmiraLabs/ebony?style=for-the-badge&label=Licence)](LICENSE)
[![Plateformes : Windows et Linux](https://img.shields.io/badge/Plateformes-Windows%20%7C%20Linux-lightgrey?style=for-the-badge)](https://elmiralabs.github.io/ebony/guides/installation)

[Installation](#installation) ·
[Démarrage rapide](#démarrage-rapide) ·
[Documentation](https://elmiralabs.github.io/ebony/) ·
[Contribuer](#contribuer)

</div>

---

## Présentation

**Ebony** donne à OWL ce que les frameworks web donnent à leur langage : une façon **cohérente** de démarrer un projet, d'y déclarer ses routes et d'organiser une application.

Une commande crée un projet qui compile et démarre sous `owl serve`. Vos routes s'écrivent dans un fichier, `start/Routes.owl`, autour d'un **routeur**, d'un **contexte de requête**, de **middlewares**, d'une gestion centrale des erreurs et d'un **conteneur d'injection**, à la manière d'AdonisJS. Le code généré est lisible et reste le vôtre.

> **Préversion 0.1.5.** Cette version contient le **cœur** d'Ebony. Elle peut encore évoluer. Les modules facultatifs viendront ensuite : voir la [feuille de route](ROADMAP.md).
## Installation

Prérequis : [OWL](https://github.com/followthewhiteowl/neowl) doit être installé et accessible depuis les variables d'environnement (`PATH`) de votre machine : la commande `owl --version` doit répondre. La version minimale est indiquée dans la [page de compatibilité](https://elmiralabs.github.io/ebony/guides/compatibilite). Ebony tourne sous Windows et sous Linux.

**Windows** (PowerShell, sans droits d'administrateur) :

```powershell
irm https://github.com/ElmiraLabs/ebony/releases/latest/download/install.ps1 | iex
```

Ouvrez ensuite un nouveau terminal et lancez `ebony doctor`.

**Linux** :

```sh
curl -fsSL https://github.com/ElmiraLabs/ebony/releases/latest/download/install.sh | sh
```

Si `~/.local/bin` n'est pas dans votre `PATH`, l'installateur vous donne la ligne à ajouter à `~/.profile`. Lancez ensuite `ebony doctor`.

Chaque installateur vérifie la somme SHA-256 de l'archive téléchargée. Le [guide d'installation](https://elmiralabs.github.io/ebony/guides/installation) détaille ce qu'ils font, la mise à jour, le retrait et l'installation depuis les sources.

## Démarrage rapide

Ebony installé (voir [Installation](#installation)), créez un projet et lancez-le :

```powershell
ebony new boutique ; cd boutique
ebony doctor
owl serve --port 8080
```

Puis, dans un second terminal :

```powershell
curl.exe -s http://127.0.0.1:8080/          # Bienvenue sur Ebony 0.1.5
curl.exe -s http://127.0.0.1:8080/health    # {"statut":"ok"}
```

Ajoutez une route dans `start/Routes.owl` :

```owl
cEbRouteur.Get("bonjour/:nom?", (c) => c.EcritTexte("Bonjour " + c.LitParam("nom")))
```

Relancez `owl serve` : `GET /bonjour/Ada` répond `Bonjour Ada`. Sous Linux, `curl` à la place de `curl.exe`.
## Documentation

**Toute la documentation est sur [elmiralabs.github.io/ebony](https://elmiralabs.github.io/ebony/).** Pour commencer :

- [Introduction](https://elmiralabs.github.io/ebony/guides/introduction) : ce qu'est Ebony et sa philosophie.
- [Premiers pas](https://elmiralabs.github.io/ebony/guides/premiers-pas) et [routes, contexte et middlewares](https://elmiralabs.github.io/ebony/guides/routes).
- [Référence des commandes](https://elmiralabs.github.io/ebony/guides/commandes).
- [Adopter Ebony dans un projet existant](https://elmiralabs.github.io/ebony/guides/adopter-un-projet).

## Contribuer

Les contributions sont les bienvenues, même petites : un rapport de bug clair aide autant qu'une correction. Avant de commencer, lisez le [guide de contribution](https://github.com/ElmiraLabs/ebony/blob/main/.github/CONTRIBUTING.md) et le [code de conduite](https://github.com/ElmiraLabs/ebony/blob/main/.github/CODE_OF_CONDUCT.md). Pour signaler une faille de sécurité, suivez la [politique de sécurité](https://github.com/ElmiraLabs/ebony/blob/main/.github/SECURITY.md) : pas de ticket public.

Ebony est un projet indépendant, **non affilié** à l'équipe du langage OWL (NeOwl) : il s'appuie sur la commande `owl` publiée par ce projet, sans la modifier ni l'embarquer.

## Licence

[MIT](LICENSE), au nom d'ElmiraLabs.
