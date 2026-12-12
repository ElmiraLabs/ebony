# Compatibilité

Cette page indique les versions et les plateformes prises en charge. Les autres guides y renvoient : ils ne répètent pas les numéros.

## Versions

| Élément | Version |
|---|---|
| Ebony | 0.1.5 (préversion) |
| OWL | 1.11.0 minimum |

Ebony demande au moins la version 1.11.0 d'OWL, et `ebony doctor` avertit si la version installée est plus ancienne. Une version plus récente est acceptée. Les fonctions propres à une version plus récente ne sont pas utilisées.

## Plateformes

- **Windows** : PowerShell 5.1 ou plus récent, fourni avec le système.
- **Linux** : testé sous Ubuntu 26.04 avec WSL 2.

## Kit

Un projet créé par `ebony new` est un projet **`slim`** : le cœur d'Ebony seul (journal, routes, santé ; configuration dès qu'un module en déclare), sans module. `--kit slim` le demande explicitement. Les modules, quand il y en aura, s'ajouteront avec `ebony add` : voir la [feuille de route](https://github.com/ElmiraLabs/ebony/blob/main/ROADMAP.md).

Cette page est mise à jour à chaque version d'Ebony.
