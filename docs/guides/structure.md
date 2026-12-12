# Structure d'un projet

Voici ce que `ebony new boutique` écrit, vérifié sur un projet réel :

```text
boutique/
├── ebony.conf              nom, kit, modules, version minimale d'Ebony
├── projet.owl              le projet OWL (point d'entrée)
├── .gitignore              ignore ebony/, storage/, .env et .env.secrets
├── AGENTS.md               consignes pour un assistant de code
├── README.md
├── start/                  le démarrage
│   ├── ServiceBoutique.owl   la porte d'entrée du service
│   └── Routes.owl            vos routes
├── tests/
│   └── unitaires/
│       └── test_Routes.owl   un test de la route d'exemple
└── ebony/                  la bibliothèque d'exécution (ignorée par git)
```

Les fichiers générés ne contiennent aucun commentaire : ce guide est leur explication.

Un projet sans module n'a ni `config/`, ni `.env`, ni `start/Composants.owl` : ces fichiers apparaissent quand un module en a besoin (voir [la configuration](configuration.md)). Les modules facultatifs arriveront ensuite : voir la [feuille de route](https://github.com/ElmiraLabs/ebony/blob/main/ROADMAP.md).

## Ce qui est à vous

Tout, sauf `ebony/`.

| Fichier | Rôle |
|---|---|
| `start/Routes.owl` | **vos routes**, déclarées au routeur. Un projet neuf a une route d'exemple, `GET /`. Voir [Routes, contexte et middlewares](routes.md). |
| `start/ServiceBoutique.owl` | la **porte d'entrée** du service : `GET /health` et une opération par verbe HTTP qui confie tout le reste au routeur. Le chemin d'une requête est décrit dans [l'architecture](architecture.md). |
| `projet.owl` | le projet OWL : son nom et ses langues. |
| `ebony.conf` | le fichier de métadonnées d'Ebony : nom, identifiant, version minimale de la bibliothèque. Voir [`ebony.conf`](ebony-conf.md). |
| `AGENTS.md` | consignes pour un assistant de code ou pour quelqu'un qui arrive sur le projet. Adaptez-le. |
| `tests/unitaires/test_Routes.owl` | un test de la route d'exemple : il envoie `GET /` au routeur en mémoire. `owl test` le lance. |

## Ce qui n'est pas à vous : `ebony/`

`ebony/` est la **bibliothèque d'exécution** : le routeur, le contexte de requête, le conteneur d'injection, la configuration, le journal et le cycle de vie de l'application. OWL ne lit que le dossier du projet : la bibliothèque est donc copiée dans le projet, et tous ses noms commencent par `Eb`.

- Ne la modifiez pas.
- Elle est **ignorée par git** : après un `git clone`, `ebony restore` la recrée d'après la version minimale notée dans `ebony.conf`, comme `npm install` recrée `node_modules`.
- `ebony upgrade` l'aligne sur la version d'Ebony installée.

Elle est rangée par sujet : `ebony/http/` (routeur, contexte, erreurs), `ebony/conteneur/`, `ebony/config/`, `ebony/cycle/` (démarrage et arrêt), `ebony/journal/` et `ebony/validation/`.

## Les noms

Le nom du projet est libre (accents et espaces permis). Ebony en déduit :

- le **dossier** : `Café de la Gare` donne `cafe-de-la-gare` ;
- l'**identifiant OWL**, préfixé par `App` : `AppCafeDeLaGare`. Il préfixe les procédures de vos fichiers de démarrage (`AppCafeDeLaGareDeclareRoutes`), parce qu'OWL n'a pas d'espaces de noms : un nom de haut niveau est unique dans tout le projet.

## Ajouter ses propres dossiers

Ebony n'impose rien en dehors de `start/` et `ebony/` : vos contrôleurs, services et tests se rangent où vous voulez, sous le dossier du projet (OWL charge tous les `.owl` qu'il y trouve). Les tests se nomment `test_*.owl` et se lancent avec `owl test` : voir [Tester](tests.md). Un dossier dont le nom commence par un point est ignoré par OWL.
