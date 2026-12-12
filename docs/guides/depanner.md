# Dépanner

Voici les pannes les plus fréquentes, avec les messages tels qu'ils s'affichent. Pour un diagnostic général, lancez `ebony doctor` dans le dossier du projet : cinq contrôles (accès au dossier, installation, écriture, version d'OWL, état du projet), un bilan, et pour chaque problème ce qu'il faut faire.

## Les commandes

### `'owl' n'est pas reconnu en tant que commande interne ou externe`

`owl` n'est pas dans le `PATH` du terminal. Installez OWL, ou ouvrez un **nouveau** terminal si vous venez de le faire : un `PATH` modifié n'est lu qu'au démarrage d'un terminal. Contrôle : `owl --version`. La version minimale est dans la [compatibilité](compatibilite.md) ; une version plus ancienne donne un avertissement de `ebony doctor`.

### `Ce dossier n'est pas un projet ebony : ebony.conf est introuvable`

Vous n'êtes pas à la racine d'un projet. `ebony env`, `restore`, `upgrade` et `add` se lancent dans le dossier qui contient `ebony.conf` : ils ne remontent pas vers les dossiers parents. Pour créer un projet : `ebony new <nom>`.

### `Commande inconnue : « zzz ». Essayez « ebony aide ».`

Le nom de la commande est faux (code de sortie 2). `ebony aide` liste les commandes.

### `'cEbServiceApplication' : variable inconnue ou inaccessible`

Le dossier `ebony/` (la bibliothèque) manque. C'est normal après un `git clone`, car `ebony/` n'est pas versionné. Lancez `ebony restore`, puis `owl --check projet.owl` passe.

### Une erreur de syntaxe dans l'un de vos fichiers

`owl --check projet.owl` répond en JSON, avec le fichier et la ligne :

```json
{"errors":[{"file":"start/Routes.owl","line":1,"message":"start/Routes.owl:3 : Expression attendue."}]}
```

Le numéro de la ligne en cause est dans le texte du message.

## La configuration

### `ebony env` signale une variable en erreur

`ebony env` lit `config/env.json`, `.env` et `.env.secrets` comme l'application, et dit d'où vient la valeur de chaque variable. Dans un projet neuf, qui n'a pas de `config/env.json`, il répond « Pas de schéma (config/env.json absent) : aucune variable n'est contrôlée. » (code 0) : ce n'est pas une erreur. Exemple avec `LOG_NIVEAU=Info` déclarée comme liste de `debug`, `info`, `warn`, `error` :

```text
  ERREUR LOG_NIVEAU (liste) : .env

Erreurs (1) :
  - LOG_NIVEAU : l'une de ces valeurs : debug, info, warn, error attendu, reçu « Info » (lu dans .env).
```

Une valeur de liste s'écrit exactement comme dans le schéma, en minuscules. Au démarrage, la même erreur arrête le service : voir [la configuration](configuration.md).

### Le service ne démarre pas : `Configuration invalide`

`owl serve` écrit « Configuration invalide (n erreur(s)) » suivi de la liste des erreurs, puis « owl serve : demarrage impossible ». Corrigez `.env` ou `.env.secrets` d'après la liste ; `ebony env` donne le même verdict sans démarrer le service.

### Mes variables de `.env` ne sont pas prises en compte

Le service lit `.env`, `.env.secrets` et `config/env.json` relativement à son **dossier de travail**. Lancez `owl serve` depuis la racine du projet ; avec un superviseur, réglez son dossier de travail. Voir [déployer](deployer.md).

## Le lancement du service

### `ecoute impossible sur 127.0.0.1:8080 (bind (code 10048))`

Le port est déjà pris, souvent par une instance précédente du service. Choisissez un autre port (`owl serve --port 8081`) ou arrêtez le processus qui l'occupe (sous Windows, `Get-NetTCPConnection -LocalPort 8080` donne son identifiant). Le premier service n'est pas touché.

### `GET /zzz` répond 404 `Route inconnue.`

C'est le comportement normal pour une route que le projet ne déclare pas : `{"code":"introuvable","message":"Route inconnue."}`. Les routes de votre projet sont dans `start/Routes.owl`.

### Sous PowerShell, `curl` ne se comporte pas comme prévu

Utilisez `curl.exe` : `curl` est un alias de `Invoke-WebRequest`. Pour lire le corps d'une réponse d'erreur, ajoutez `-i`. PowerShell 5.1 retire les guillemets d'un JSON passé en argument : écrivez le corps dans un fichier et envoyez-le avec `--data-binary @fichier`. `ebony request` évite ces pièges pour un essai rapide : `ebony request GET /health --port 8080`.

## Les tests

### `ALL CLEAR (0 suites, 0 assertions)`

Ce n'est pas une réussite : rien n'a été exécuté. Un projet neuf n'a aucun test. Avec `--filter`, un nom qui ne correspond à aucun nom de fichier (la casse compte) donne aussi 0 suite et le code 0. Vérifiez le nombre de suites, et utilisez `owl test -vv` pour voir quelle assertion échoue. Voir [Tester](tests.md).

## Les chemins avec des accents

Sous Windows, si `owl` refuse un fichier donné par un chemin absolu accentué (« cannot open file »), lancez-le depuis le dossier du projet avec des chemins relatifs, ou mettez OWL à jour (voir la [compatibilité](compatibilite.md)). Un projet placé dans un dossier accentué est le cas le plus fragile : si les erreurs persistent, déplacez-le dans un dossier au nom ASCII.

## Si rien de cela ne correspond

Lancez la commande avec `--json` quand elle l'accepte (une ligne, `{"ok":false,"error":"…"}`), relevez le code de sortie ([les commandes](commandes.md)) et ouvrez un [ticket](https://github.com/ElmiraLabs/ebony/issues) avec la commande, la sortie complète, `ebony --version`, `owl --version` et votre système.
