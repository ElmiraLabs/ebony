# Ebony sous Linux

Le parcours de création d'un projet (`new`, `doctor`, `env`, `owl test`, `owl serve`) fonctionne sous Linux avec le lanceur `bin/ebony`.

> Testé sous Ubuntu 24.04 (WSL 2), avec l'installateur. Versions prises en charge : voir la [compatibilité](compatibilite.md).

## Installer

1. **OWL** : l'archive Linux de la [release d'OWL](https://github.com/followthewhiteowl/neowl/releases), avec `owl` dans le `PATH`.
2. **Ebony** :

   ```sh
   curl -fsSL https://github.com/ElmiraLabs/ebony/releases/latest/download/install.sh | sh
   ```

3. **Le `PATH`** : si `~/.local/bin` n'y est pas, l'installateur vous donne la ligne à ajouter à `~/.profile`. Ouvrez ensuite un nouveau terminal.

Vérifiez avec `ebony --version`, puis `ebony doctor` dans un dossier de travail. Le [guide d'installation](installation.md) détaille ce que fait l'installateur, la mise à jour, le retrait et l'installation depuis les sources.
## Ce qui diffère de Windows

- **Pas de `ebony install` ni de `ebony uninstall`** : ils modifient le `PATH` par le registre de Windows. Sous Linux, ils refusent sans rien faire (code 2). Pour retirer Ebony : `curl -fsSL https://github.com/ElmiraLabs/ebony/releases/latest/download/install.sh | sh -s -- --uninstall`.
- **Les chemins** : Ebony garde le style `/` d'un chemin Linux dans ses messages. Deux chemins qui ne diffèrent que par la casse sont deux dossiers.
- **Le lanceur** `bin/ebony` accepte les mêmes options que `bin/ebony.cmd` et rend le même code de sortie.
