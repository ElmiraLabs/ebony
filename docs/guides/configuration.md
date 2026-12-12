# Configuration et secrets

Ebony lit la configuration d'un projet dans deux fichiers, placés dans le dossier de travail du service, et la contrôle d'après un schéma.

**Un projet neuf n'a ni variable, ni schéma, ni fichier de configuration.** Sans module, rien n'est à configurer : `ebony new` n'écrit ni `config/env.json`, ni `.env.exemple`, ni `.env.secrets.exemple`. Ces fichiers apparaissent quand un module déclare des variables (`ebony add <module>`) ; les modules facultatifs arriveront ensuite (voir la [feuille de route](https://github.com/ElmiraLabs/ebony/blob/main/ROADMAP.md)). Ce guide décrit le mécanisme, que vous pouvez aussi utiliser à la main.

## Les deux fichiers

| Fichier | Contenu | Versionné |
|---|---|---|
| `.env` | configuration **sans secret** | non |
| `.env.secrets` | les **secrets** et rien d'autre : mots de passe, clés | non |

- **Format** : une ligne `CLÉ=valeur`. Un `#` en début de ligne commence un commentaire (pas en fin de ligne : un `#` dans un mot de passe reste dans la valeur). Les guillemets autour de la valeur sont facultatifs.
- **Ordre de lecture** : `.env` d'abord, puis `.env.secrets`. Une clé présente dans les deux prend la valeur de `.env.secrets`. Une valeur vide compte comme absente.
- **Deux fichiers**, parce que la configuration se décrit dans un dépôt de déploiement, alors que les secrets viennent du coffre de l'hébergeur et se montent seuls.

## Ce que `ebony new` écrit pour la configuration

Rien, à une exception : le `.gitignore` généré contient `.env`, `.env.secrets`, `ebony/` et `storage/`, de sorte que ces fichiers ne sont jamais commités.

Quand un module ajoute des variables, vous trouvez :

- `config/env.json` : le **schéma** de la configuration (voir plus bas) ;
- `.env.exemple` et `.env.secrets.exemple` : les modèles de `.env` et de `.env.secrets`, une ligne `CLE=défaut` par variable déclarée. Copiez-les en `.env` et `.env.secrets`, puis adaptez.

Vous pouvez aussi créer vous-même `config/env.json`, `.env` et `.env.secrets` : ils sont lus dès qu'ils existent.

## Une variable que le cœur lit : `LOG_NIVEAU`

`LOG_NIVEAU` règle le seuil du journal : `debug`, `info` (défaut), `warn` ou `error` (voir le [journal](journalisation.md)). Un projet neuf n'a pas de schéma, mais elle est lue si `.env` la contient : avec `LOG_NIVEAU=warn`, la ligne « Application démarrée » (niveau `info`) n'est plus écrite (vérifié sur un projet neuf). Pour qu'`ebony env` la contrôle, déclarez-la dans `config/env.json`.

## En production

L'hébergeur lance le service avec le dossier de travail du projet et **monte les fichiers à ces deux emplacements** :

```text
<dossier de travail>/.env
<dossier de travail>/.env.secrets
```

Aucune modification du code n'est nécessaire. Un secret de conteneur (par exemple monté sous `/run/secrets/`) se rattache à `.env.secrets` par un montage ou un lien. Voir [Déployer](deployer.md).

## Le schéma `config/env.json`

Un fichier de **données** (jamais du code : on le lit sans rien exécuter) qui déclare chaque variable. Il est contrôlé au démarrage ; une valeur absente ou du mauvais type arrête le service avec un message clair.

```json
{
	"variables": [
		{ "cle": "APP_NOM", "type": "texte", "defaut": "essai" },
		{ "cle": "APP_PORT", "type": "port", "defaut": "8080" },
		{ "cle": "APP_CLE", "type": "texte", "obligatoire": true, "secret": true },
		{ "cle": "LOG_NIVEAU", "type": "liste", "valeurs": ["debug", "info", "warn", "error"], "defaut": "info" }
	]
}
```

| Membre | Rôle |
|---|---|
| `cle` | nom de la variable : lettres ASCII, chiffres, soulignés, sans commencer par un chiffre ; unique |
| `type` | `texte`, `entier`, `booleen`, `port` (1 à 65535), `chemin` ou `liste` (avec `valeurs`) |
| `obligatoire` | faux par défaut ; ne se combine pas avec `defaut` |
| `defaut` | texte ou entier, contrôlé comme les autres valeurs |
| `secret` | faux par défaut ; la valeur d'un secret n'apparaît jamais dans un message |
| `description` | facultative |

Une variable de `.env` que le schéma ne déclare pas reste lisible, sans contrôle. Sans fichier de schéma, rien n'est contrôlé. Un booléen s'écrit `true`, `false`, `1`, `0`, `oui` ou `non`.

Une configuration invalide arrête le démarrage en listant **toutes** les erreurs. Avec le schéma ci-dessus et `APP_PORT=abc` dans `.env`, sans `APP_CLE` :

```text
Configuration invalide (2 erreur(s)) :
- APP_PORT : un port (entier de 1 à 65535) attendu, reçu « abc » (lu dans .env).
- APP_CLE : obligatoire, mais absente de .env et de .env.secrets (et sans valeur par défaut).
```

`owl serve` affiche alors ce message, puis « owl serve : demarrage impossible », et le service n'écoute pas. Pour un secret, le message dit « valeur d'un secret, non affichée » : la valeur n'est jamais écrite.

## Examiner la configuration : `ebony env`

```powershell
ebony env           # texte lisible
ebony env --json    # une ligne JSON, pour un outil
```

À lancer dans le dossier d'un projet. Rien n'est démarré ni écrit : la commande lit `config/env.json`, `.env` et `.env.secrets` comme l'application, donc avec le même verdict. Pour chaque variable, elle montre sa source (`.env`, `.env.secrets`, `defaut` ou `absente`), sa validité et l'erreur éventuelle. Avec le schéma ci-dessus, une fois les valeurs corrigées :

```text
Configuration de C:\…\essai
  ok     APP_NOM (texte) : defaut = essai
  ok     APP_PORT (port) : .env = 9000
  ok     APP_CLE (texte) : .env.secrets [secret]
  ok     LOG_NIVEAU (liste) : defaut = info
```

Pour une variable `secret`, la valeur n'apparaît jamais, ni en texte ni en JSON. Le code de sortie est 0 si la configuration est valide, 1 sinon. Dans un projet sans `config/env.json` (un projet neuf), `ebony env` répond « Pas de schéma (config/env.json absent) : aucune variable n'est contrôlée. » et se termine par le code 0 ; `ebony env --json` répond `"schema":false,"variables":[],"errors":[]`.
