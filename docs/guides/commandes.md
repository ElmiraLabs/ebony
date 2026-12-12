# Référence des commandes

`ebony aide` liste toutes les commandes. Cette page donne, pour chacune, ce qu'elle fait et ses options. Les commandes qu'un outil (un IDE, un script) doit lire ont une option `--json`.

## Les commandes

| Commande | Ce qu'elle fait |
|---|---|
| `ebony new <nom>` | crée un projet dans un nouveau dossier, qui compile et démarre sous `owl serve`. Le nom est libre (`ebony new "Café de la Gare"` crée le dossier `cafe-de-la-gare`). Option : `--json`. |
| `ebony init` | ajoute Ebony à un projet OWL existant, sans rien écraser. Mêmes options que `new`, sans nom. Voir [adopter un projet](adopter-un-projet.md). |
| `ebony add <module>` | ajoute un module au projet du dossier courant. Aucun module n'est publié pour l'instant : la commande existe pour la suite. Option : `--json`. |
| `ebony env` | examine la configuration du projet sans le démarrer, sans jamais montrer la valeur d'un secret. |
| `ebony request GET /chemin` | envoie une requête HTTP à un service en cours d'exécution. Options : `--header Nom:valeur` (répétable), `--body texte`, `--port N` ou `--url adresse`. |
| `ebony doctor` | vérifie l'environnement : dossier, installation, écriture, version d'OWL, état du projet. |
| `ebony restore` | restaure le dossier `ebony/` dans un projet cloné avec git. |
| `ebony upgrade` | aligne `ebony/` et `ebony.conf` sur l'Ebony installé, et signale, s'il y en a un, les variables de configuration manquantes. |
| `ebony install`, `ebony uninstall` | installent ou retirent Ebony pour l'utilisateur (Windows). Voir [l'installation](installation.md). |
| `ebony aide` | affiche la liste des commandes (`ebony` seul fait de même). |
| `ebony --version` | affiche la version d'Ebony. |

Aucune commande de création (`new`, `init`, `add`) ne remplace un fichier qui existe.

## `new`

```powershell
ebony new boutique
cd boutique
```

Le projet créé a une porte d'entrée REST, un fichier de routes avec une route d'exemple, un test et une copie de la bibliothèque d'exécution. Sa disposition est décrite dans [la structure d'un projet](structure.md) ; le chemin complet jusqu'à une réponse est dans [les premiers pas](premiers-pas.md).

## `doctor`

```powershell
ebony doctor
```

Cinq contrôles, dans cet ordre : accès au dossier, installation d'Ebony, écriture dans le dossier courant, version d'OWL, état du projet (version de `ebony/` comparée au minimum noté dans `ebony.conf`). Chacun est `OK`, avertissement ou erreur, avec la correction à faire. Le bilan finit par le nombre d'erreurs et d'avertissements.

## `env`

```powershell
ebony env
```

Lit `config/env.json`, `.env` et `.env.secrets` (s'ils existent : un projet neuf n'a pas de schéma, et `ebony env` répond alors qu'aucune variable n'est contrôlée) et affiche la configuration du projet, sans le démarrer. La valeur d'un secret n'est jamais affichée. Voir [la configuration](configuration.md).

## `request`

```powershell
ebony request GET /
ebony request GET /bonjour/Ada --port 8089
```

Envoie la requête à `http://127.0.0.1:8080` (l'adresse d'`owl serve` par défaut) et affiche le statut, la durée, les en-têtes et le corps. `--url http://hote:port` vise un autre service. Avec le lanceur `.cmd` de Windows, un argument qui contient `&`, `%` ou `^` doit être entre guillemets (`ebony request GET "/a?x=1&y=2"`) ; depuis Windows PowerShell 5.1, il faut en plus des guillemets simples autour des guillemets doubles.

## `restore` et `upgrade`

Le dossier `ebony/` d'un projet n'est pas versionné : après un `git clone`, `ebony restore` le recrée d'après la version minimale notée dans `ebony.conf`. `ebony upgrade` sert quand Ebony a changé : il remet `ebony/` et `ebony.conf` à la version installée. Voir [`ebony.conf`](ebony-conf.md).

## Utiliser Ebony depuis un outil

Avec `--json`, les commandes `new`, `init`, `add`, `env`, `doctor` et `request` rendent **une seule ligne JSON** sur la sortie standard. En cas d'échec : `{"ok":false,"error":"…"}`.

`ebony doctor --json` rend un objet de ce type (exemple) :

```json
{"ok":true,"ebony":"0.1.5","owl":"1.11.0","checks":[{"id":"acces-dossier","status":"ok","label":"…","message":"…","correction":""}],"errors":0,"warnings":0}
```

`status` vaut `ok`, `warning` ou `error`. `ok` est faux dès qu'il y a une erreur ; un avertissement ne le change pas. Les identifiants des contrôles sont, dans l'ordre : `acces-dossier`, `installation`, `ecriture`, `version-owl`, `etat-projet`.

### Codes de sortie

| Code | Sens |
|---|---|
| 0 | réussite (un avertissement de `doctor` ne change pas le code) |
| 1 | échec de la commande, dont une erreur de `doctor` |
| 2 | usage incorrect : commande inconnue, argument ou option manquant ou inconnu |
| 70 | erreur interne |

Un échec affiche une seule ligne `ebony : <cause>`, jamais une pile d'appels.

Chaque lancement d'`ebony` prend quelques secondes (OWL analyse tout le code à chaque lancement). Un outil qui l'appelle doit le faire en arrière-plan et garder le résultat.
