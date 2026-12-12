# Premiers pas : de `ebony new` à une route qui répond

Un projet, une route, une réponse HTTP, en quelques commandes. Versions prises en charge : voir la [compatibilité](/guides/compatibilite). Les sorties citées sont celles du programme. Sous Linux : `curl` à la place de `curl.exe` (voir [Ebony sous Linux](linux.md)).

Prérequis : OWL et Ebony installés (voir [l'installation](installation.md)).

## 1. Créer le projet

```powershell
ebony new boutique
cd boutique
ebony doctor        # doit finir par « 0 erreur(s) »
```

`ebony new` écrit le projet (porte d'entrée REST, fichier de routes, un test, bibliothèque `ebony/`). Le nom est libre (`ebony new "Café de la Gare"` crée le dossier `cafe-de-la-gare`). Un projet neuf n'a ni variable ni fichier de configuration : ils apparaissent quand un module en a besoin (voir [la configuration](configuration.md)).

`ebony doctor` affiche cinq contrôles `[OK]` et un bilan :

```text
Bilan : 5 vérification(s), 0 erreur(s), 0 avertissement(s).
```

## 2. Lancer le service

Dans un premier terminal, à la racine du projet :

```powershell
owl serve --port 8080
```

OWL compile le projet, puis écrit `Service ServiceBoutique en ecoute sur http://127.0.0.1:8080`. Sans `--port`, `owl serve` écoute sur `127.0.0.1:8080` aussi.

## 3. L'interroger

Dans un second terminal :

```powershell
curl.exe -s http://127.0.0.1:8080/
# Bienvenue sur Ebony 0.1.5

curl.exe -s http://127.0.0.1:8080/health
# {"statut":"ok"}
```

`GET /health` est écrite dans la porte d'entrée du service (`start/ServiceBoutique.owl`). `GET /` est la route d'exemple de `start/Routes.owl` ; elle répond la version d'Ebony lue dans `ebony/VERSION`. Tout autre chemin est confié au routeur :

```powershell
curl.exe -s -i http://127.0.0.1:8080/zzz
# HTTP/1.1 404 Not Found
# {"code":"introuvable","message":"Route inconnue."}
```

Ebony a aussi sa propre commande pour interroger un service : `ebony request GET /` (voir [les commandes](commandes.md)).

## 4. Ajouter une route

Ouvrez `start/Routes.owl`. Il contient la route d'exemple :

```owl
AppBoutiqueRoutes est une CollectionDeProcédures
	PROCEDURE AppBoutiqueDeclareRoutes()
		cEbRouteur.Get("", (c) => c.EcritTexte("Bienvenue sur Ebony " + Remplace(Remplace(fChargeTexte("ebony/VERSION"), Caract(13), ""), Caract(10), ""))).Nomme("accueil")
	FIN
FIN
```

Ajoutez-y une route avec un paramètre d'adresse :

```owl
AppBoutiqueRoutes est une CollectionDeProcédures
	PROCEDURE AppBoutiqueDeclareRoutes()
		cEbRouteur.Get("", (c) => c.EcritTexte("Bienvenue sur Ebony " + Remplace(Remplace(fChargeTexte("ebony/VERSION"), Caract(13), ""), Caract(10), ""))).Nomme("accueil")
		cEbRouteur.Get("bonjour/:nom", (c) => c.EcritJson(`{"message":"Bonjour ` + c.LitParam("nom") + `"}`))
	FIN
FIN
```

Relancez `owl serve` (OWL n'a pas de rechargement à chaud : arrêtez le service avec Ctrl+C, puis relancez-le), puis :

```powershell
curl.exe -s http://127.0.0.1:8080/bonjour/Ada
# {"message":"Bonjour Ada"}

curl.exe -s -i -X POST http://127.0.0.1:8080/bonjour/Ada
# HTTP/1.1 405 Method Not Allowed
# {"code":"methode_non_permise","message":"Méthode non permise pour cette route."}
```

Les routes sont à la racine, sans préfixe ; `c` est le contexte de la requête. Les groupes, les ressources, les routes nommées, les contraintes sur les paramètres et les middlewares sont dans [Routes, contexte et middlewares](routes.md).

## À savoir

- **Après chaque changement, vérifiez la compilation** avec `owl --check projet.owl` (quelques secondes).
- **Les erreurs ont une forme unique** : `{"code":"…","message":"…"}`. Voir [Comment une requête traverse un projet](architecture.md#les-erreurs).
- **`owl serve` traite les requêtes une par une** : le temps d'une route retarde les suivantes.
- Un projet neuf a un test, `tests/unitaires/test_Routes.owl`, qui envoie `GET /` au routeur en mémoire.
- Les tests d'un projet se lancent avec `owl test` : voir [Tester](tests.md).
- Un projet cloné avec git n'a pas `ebony/` : lancez `ebony restore`.

## Pour aller plus loin

- [Comment une requête traverse un projet](architecture.md) : ce qui se passe entre la requête et la réponse.
- [La structure d'un projet](structure.md) : à quoi sert chaque fichier.
- [Où en est Ebony](statut-et-limites.md) : ce qui est disponible et ce qui ne l'est pas encore.
