# Tester une application Ebony

Les tests d'un projet Ebony sont des tests OWL ordinaires, lancés par `owl test` : Ebony n'a pas de lanceur de test à lui. Ce guide dit comment en écrire, les lancer et les lire. Il ne remplace pas la charte de test d'OWL (`owl learn test`).

## Ce que le projet contient

Un projet neuf a **un test**, `tests/unitaires/test_Routes.owl` : il déclare les routes, envoie `GET /` au routeur en mémoire et vérifie la réponse 200 et le mot « Bienvenue ». `owl test` y répond `ALL CLEAR (1 suites, 2 assertions, 1 scenarios)` (vérifié sur un projet neuf). Les autres tests sont les vôtres.

## Écrire un test

Un fichier `test_*.owl`, n'importe où dans le projet (par exemple `tests/unitaires/`) : `owl test` parcourt tous les dossiers. Chaque procédure dont le nom commence par `scenario_` est un scénario ; le commentaire qui la précède la décrit en une phrase. `dbgVérifieEgalité(obtenu, attendu, "libellé")` et `dbgVérifieVrai(condition, "libellé")` sont les assertions.

```owl
// Le prix total est le prix unitaire multiplié par la quantité.
PROCEDURE scenario_prix_total()
	dbgVérifieEgalité(2 * 3, 6, "deux fois trois")
FIN
```

Posé dans `tests/unitaires/test_prix.owl`, il est trouvé et exécuté. Pour les fixtures (`avantChaqueTest`, `apresChaqueTest`…) et le reste de la charte : `owl learn test`.

## Lancer

```powershell
owl test                          # tous les tests du projet
owl test -vv                      # une ligne par assertion, avec la valeur obtenue et attendue
owl test --filter test_prix       # les fichiers dont le nom contient « test_prix »
```

Le code de sortie est 0 si tout passe, 1 sinon.

## Lire un échec

Avec l'attendu changé de 6 en 7, `owl test` dit **quel fichier** échoue, pas quelle assertion (code 1) :

```text
Assertions failed :
  ✗ test_prix.owl (0/1)

   STATUS: 1 FAILURES
```

Relancez cette suite avec `-vv` :

```text
  FAIL: deux fois trois -- got 6 expected 7
  ✗ scenario scenario_prix_total (0 pass, 1 fail)
```

Le libellé (`deux fois trois`) est le dernier argument de l'assertion : écrivez-en un qui dise ce qui est vérifié. Un fichier qui ne compile pas est compté en `CRASH` : l'erreur de compilation est affichée avec le fichier et la ligne.
