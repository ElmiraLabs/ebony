# Installer Ebony

**Prérequis** : [OWL](https://github.com/followthewhiteowl/neowl) doit être installé et accessible depuis les variables d'environnement (`PATH`) de votre machine : la commande `owl --version` doit répondre. La version minimale est indiquée par la [compatibilité](compatibilite.md). Ebony tourne sous Windows et sous Linux ; l'installateur n'installe pas OWL.

## Installer

**Windows** (PowerShell, sans droits d'administrateur) :

```powershell
irm https://github.com/ElmiraLabs/ebony/releases/latest/download/install.ps1 | iex
```

**Linux** :

```sh
curl -fsSL https://github.com/ElmiraLabs/ebony/releases/latest/download/install.sh | sh
```

## Vérifier l'installation

Ouvrez un **nouveau terminal** (le `PATH` n'est lu qu'au démarrage d'un terminal), puis :

```sh
ebony --version
ebony doctor
```

`ebony doctor` contrôle cinq points : l'accès au dossier courant, l'installation d'Ebony, l'écriture dans le dossier courant, la version d'OWL et l'état du projet (« sans objet » hors d'un projet). Il se lance n'importe où et rend 0 s'il n'y a aucune erreur.

## Retirer Ebony

- **Windows** : `ebony uninstall` retire Ebony du `PATH` et supprime les versions installées par l'installateur. Fermez d'abord les terminaux ouverts dans le dossier d'Ebony.
- **Linux** : `curl -fsSL https://github.com/ElmiraLabs/ebony/releases/latest/download/install.sh | sh -s -- --uninstall`. Les commandes `ebony install` et `ebony uninstall` n'existent pas sous Linux : elles modifient le `PATH` par le registre de Windows et répondent par un refus (code 2).

Le retrait est borné dans les deux cas : il ne supprime que les dossiers de version posés par l'installateur (et, sous Linux, le lien `ebony` s'il pointe dans ce dossier). C'est la seule opération d'Ebony qui supprime des fichiers. Vos projets ne sont jamais touchés.

## Depuis les sources

Pour travailler sur Ebony lui-même, ou sans l'installateur, clonez le dépôt (`git` est alors nécessaire).

```powershell
git clone https://github.com/ElmiraLabs/ebony C:\sources\ebony
C:\sources\ebony\bin\ebony.cmd install
```

Sous Linux :

```sh
git clone https://github.com/ElmiraLabs/ebony ~/ebony
chmod +x ~/ebony/bin/ebony
ln -s ~/ebony/bin/ebony ~/.local/bin/ebony
```

Pour mettre à jour : `git pull` dans le clone, puis `ebony install` (Windows).
