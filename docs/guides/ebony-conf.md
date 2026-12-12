# `ebony.conf` : le fichier qui désigne un projet

`ebony.conf` est un fichier JSON à la **racine** du projet. C'est lui qui fait d'un dossier un projet Ebony : `env`, `restore`, `upgrade` et `add` le cherchent dans le dossier courant (pas dans les dossiers parents) et répondent « Ce dossier n'est pas un projet ebony : ebony.conf est introuvable » sans lui. `ebony new` et `ebony init` l'écrivent. **Il se versionne avec git**, contrairement à `ebony/`.

## Un exemple

Celui d'un projet créé par `ebony new essai --kit slim` :

```json
{
	"ebony": {
		"version": "0.1.5"
	},
	"projet": {
		"Nom": "essai",
		"dossier": "essai",
		"identifiant": "AppEssai",
		"type": "api",
		"kit": "slim"
	},
	"modules": []
}
```

| Membre | Rôle | Lu par |
|---|---|---|
| `ebony.version` | version **minimale** de la bibliothèque `ebony/` que le projet demande | `ebony restore`, `ebony upgrade`, `ebony doctor` |
| `modules` | les modules du projet, hors cœur (vide pour un projet neuf) | `ebony restore`, `ebony upgrade`, `ebony add` |
| `projet.Nom`, `dossier`, `identifiant` | le nom libre, le dossier déduit (`Café de la Gare` donne `cafe-de-la-gare`) et l'identifiant OWL (`AppCafeDeLaGare`) | informatifs |
| `projet.type`, `projet.kit` | le type d'application (toujours `"api"`) et le kit (point de départ du projet) | informatifs (un outil, comme un IDE, peut les lire) |

« Informatif » veut dire qu'aucune commande d'Ebony ne relit ce membre : le modifier ne change rien à leur comportement.

## `ebony.version` : une version minimale

Comme un `^0.1.0` dans un `package.json` : le projet demande une bibliothèque **au moins aussi récente, de la même génération**, c'est-à-dire le même numéro majeur, et le même mineur tant que le majeur est 0. Une 0.1.3 satisfait `0.1.0` ; une 0.0.9 et une 0.9.0 non.

Ce qui se passe avec l'Ebony 0.1.5 installé :

| `ebony.version` | Résultat |
|---|---|
| `0.1.5` | tout va bien |
| `0.2.0` (plus récente que l'installation) | `ebony doctor` avertit ; `ebony restore` et `ebony upgrade` refusent (code 1) : installez un Ebony d'au moins la version demandée. `ebony upgrade` ne rétrograde jamais un projet. |
| `0.0.5` (autre génération, plus ancienne) | `ebony doctor` avertit et conseille `ebony upgrade` ; `ebony upgrade` écrit `ebony.version` = `0.1.5` |
| `abc` ou absente | `ebony doctor` donne une erreur (code 1) : « ebony.version entre guillemets, par exemple 0.1.0 » |

`ebony upgrade` réécrit le fichier en entier dans la forme d'`ebony new` (tabulations, fins de ligne LF, saut de ligne final). Le JSON n'a pas de commentaires, donc rien n'est perdu, mais une mise en forme personnelle serait refaite.

## `modules` : ce que le projet a

`modules` liste les modules que le projet a ajoutés à la bibliothèque `ebony/`. Un projet neuf n'en a aucun : `[]`. Sans module, un projet n'a ni variable ni schéma de configuration : `config/env.json`, `.env` et `.env.secrets` apparaissent quand un module en déclare (voir [la configuration](configuration.md)), et `ebony env` le dit. `ebony restore` et `ebony upgrade` recopient dans `ebony/` le cœur puis les modules listés ; un module listé que l'installation n'a pas ne peut pas être recopié.

Ajouter un nom à la main ne **copie** pas le module. Pour ajouter un module à un projet existant, utilisez `ebony add <module>` : il copie la bibliothèque du module, écrit ses fichiers et note le module ici, en dernier. Le `kit` noté ne change pas : il dit le point de départ du projet, alors que `modules` dit ce qu'il a. Il n'y a pas de commande pour retirer un module. Pour l'instant, aucun module n'est publié : voir la [feuille de route](https://github.com/ElmiraLabs/ebony/blob/main/ROADMAP.md).

## Après un git clone du projet

Le dossier `ebony/` (la bibliothèque d'exécution) n'est pas versionné, comme `node_modules`. Après un `git clone` de votre projet, lancez :

```sh
ebony restore
```

`restore` recopie `ebony/` d'après la version minimale notée dans `ebony.conf`. Pour aligner ensuite le projet sur l'Ebony installé, lancez `ebony upgrade`. Aucune des deux commandes ne rétrograde un projet : si `ebony.conf` demande une version plus récente que celle installée, elles refusent (code 1) et vous demandent d'installer un Ebony plus récent.

`upgrade` ne met à jour que `ebony/` et `ebony.conf`. Le code de votre projet (`start/`, vos routes, vos classes) reste tel quel. Si un projet a un schéma de configuration et qu'une version plus récente d'Ebony demande une variable, `upgrade` ne l'ajoute pas à `config/env.json`, qui est à vous : ajoutez-la à la main, puis vérifiez avec `ebony env` (voir [Configuration](configuration.md)).

## Éditer à la main

- Écrivez du **JSON strict** : guillemets doubles, pas de virgule finale, pas de commentaire, et pas de BOM en tête de fichier (un BOM rend `ebony.version` illisible).
- Après une modification, `ebony doctor` relit `ebony.version`. Un fichier abîmé donne un message à la lecture.
- Sans `ebony.conf`, `ebony doctor` dit « sans objet : ce dossier n'est pas un projet ebony » et les autres commandes refusent.
