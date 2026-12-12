# Journalisation

OWL n'a qu'une sortie texte pour les journaux : la sortie standard. `cEbJournal` (dans `ebony/journal/`) y écrit **une ligne JSON par événement**, dans un format stable que les hébergeurs savent collecter.

## Format

```text
{"ts":"2026-11-30T15:09:33Z","niveau":"info","message":"Application démarrée"}
```

- `ts` : instant en UTC, précision d'**une seconde** (OWL ne fournit pas de fraction de seconde).
- `niveau` : `debug`, `info`, `warn` ou `error`.
- `message` : texte libre.
- Les champs que vous ajoutez viennent ensuite, **triés par nom**. Leurs valeurs sont des chaînes.
- Un champ appelé `ts`, `niveau` ou `message` est renommé `_ts`, `_niveau`, `_message` : une clé n'apparaît jamais deux fois.
- Jamais de saut de ligne dans une ligne : un message sur plusieurs lignes est écrit avec `\n`. Les accents restent tels quels (UTF-8).

Un projet neuf écrit `Application démarrée` au démarrage et `Application arrêtée` à l'arrêt du service. Une exception non attrapée dans une route donne au client un `500` `{"code":"erreur_interne",…}` sans détail interne ; elle n'écrit aucune ligne de journal d'elle-même : journalisez-la vous-même si vous voulez la garder.

## Régler le niveau

`LOG_NIVEAU` dans `.env` fixe le niveau minimum : `debug`, `info` (défaut), `warn` ou `error`. En dessous, l'événement est ignoré. Voir [Configuration](configuration.md).

## Utilisation dans votre code

Le journal de l'application est accessible une fois l'application démarrée :

```owl
oJournal est un cEbJournal <- cEbServiceApplication.Application().Journal()
oJournal.Info("traitement terminé")
oJournal.Erreur("service distant injoignable")

champs est un tableau associatif
champs["route"] = "/bonjour/Ada"
champs["code"] = "200"
oJournal.Ecrit("info", "requête", champs)
```

Hors de l'application (dans un test, par exemple), on construit le journal soi-même : `cEbJournal(oSortie, oHorloge, "info")`, le troisième paramètre étant le **niveau minimum**. Un niveau inconnu vaut `info` : un journal ne lève jamais d'exception à cause de ce qu'on lui demande d'écrire.

## À savoir

- **Aucun secret** dans un message ni dans un champ : le journal écrit tel quel ce qu'on lui donne (voir la [configuration](configuration.md)).
- Les tests utilisent `cEbSortieJournalFictive` (garde les lignes) et `cEbHorlogeFictive` (heure fixe), sans rien écrire sur la sortie.
