# Déployer une application

Ebony n'a pas de commande de déploiement : une application est un projet OWL ordinaire, que l'on lance avec `owl serve`. Ce guide dit ce dont le service a besoin sur un serveur, et donne l'exemple d'une unité systemd sous Linux.

> Les versions prises en charge sont dans la [compatibilité](compatibilite.md).

## Ce qu'il faut sur le serveur

- **OWL**, dans la version de référence.
- **Le dossier du projet**, avec son dossier `ebony/` (la bibliothèque d'exécution). `ebony/` n'est pas versionné : sur une machine qui vient de cloner le projet, lancez `ebony restore` (Ebony doit donc y être installé : voir l'[installation](installation.md)), ou copiez le dossier `ebony/` d'une machine qui l'a.
- **Les fichiers de configuration**, s'il y en a : un projet neuf n'en a pas (voir la [configuration](configuration.md)). S'ils existent, ils doivent être à leur place dans le dossier du projet (voir ci-dessous).

## Le dossier de travail

Le service lit sa configuration **relativement au dossier de travail** (voir la [configuration](configuration.md)) :

```text
<dossier du projet>/projet.owl
<dossier du projet>/.env             la configuration, sans secret (facultatif)
<dossier du projet>/.env.secrets     les secrets (facultatif)
<dossier du projet>/config/env.json  le schéma de la configuration (facultatif)
```

Lancez toujours `owl serve` depuis la racine du projet ; avec un superviseur, réglez son dossier de travail (`WorkingDirectory` pour systemd, « Démarrer dans » pour une tâche Windows). Avant le lancement, `ebony env` vérifie la configuration sans démarrer le service.

## Lancer

```sh
owl serve --port 8080 --bind 0.0.0.0
```

- Sans option, le service écoute sur `127.0.0.1:8080`, donc **uniquement en local**. `--bind 0.0.0.0` l'expose sur toutes les interfaces.
- `--port` et `--bind` sont les seules options acceptées.
- Si le projet a un schéma de configuration (un projet neuf n'en a pas), une configuration invalide arrête le démarrage, avec toutes les erreurs listées.
- `owl serve` compile le projet à chaque lancement : le service n'écoute qu'après cette compilation, qui dure de quelques secondes à plus d'une dizaine de secondes selon la taille du projet. Ne réglez pas une sonde de supervision plus stricte.

## Sous systemd

Une unité pour `owl serve` (ici dans `/home/ebony/application`) :

```ini
[Unit]
Description=Application Ebony (owl serve)
After=network.target

[Service]
Type=simple
User=ebony
WorkingDirectory=/home/ebony/application
ExecStart=/usr/local/bin/owl serve --port 8080 --bind 127.0.0.1
Restart=on-failure
RestartSec=2

[Install]
WantedBy=multi-user.target
```

Enregistrez-la dans `/etc/systemd/system/application.service`, puis :

```sh
sudo systemctl daemon-reload
sudo systemctl enable --now application
```

`WorkingDirectory` est indispensable : sans lui, `ebony/VERSION` (lu par la route d'exemple) et, s'ils existent, `.env` et `config/env.json` ne sont pas trouvés.

## Surveiller

- **Santé** : `GET /health` répond `200` et `{"statut":"ok"}` quand l'application tourne, `503` sinon.
- **Journal** : une ligne JSON par événement sur la sortie standard (voir le [journal](journalisation.md)). Au démarrage, des lignes de texte ordinaire se mêlent aux lignes JSON (la trace du bloc `Projet`, écrite deux fois, et la ligne d'écoute d'OWL) : votre collecteur doit les tolérer. Avec systemd : `journalctl -u application -o cat`.
- **Une requête à la fois** : le service traite les requêtes les unes après les autres. Tenez-en compte avant de promettre un débit.
