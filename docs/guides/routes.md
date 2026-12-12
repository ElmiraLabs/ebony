# Routes, contexte et middlewares

Dans un projet Ebony, vos routes s'écrivent dans **un seul fichier**, `start/Routes.owl`, comme dans AdonisJS. Le service généré (`start/Service<Nom>.owl`) reçoit chaque requête et la confie au **routeur** ; c'est ce fichier qui dit quelle procédure répond à quelle adresse.

Les adresses sont à la racine, sans préfixe. Le service répond lui-même à `GET /health` ; tout le reste passe par vos routes. Pour mettre des routes sous un préfixe, utilisez un groupe : `cEbRouteur.Groupe("api", …)` donne `/api/…` (vérifié : `GET /api/clients/7` répond, `GET /clients/7` donne 404).

## Le fichier de routes

Un projet neuf contient une route d'exemple :

```owl
AppBoutiqueRoutes est une CollectionDeProcédures
	PROCEDURE AppBoutiqueDeclareRoutes()
		cEbRouteur.Get("", (c) => c.EcritTexte("Bienvenue sur Ebony " + Remplace(Remplace(fChargeTexte("ebony/VERSION"), Caract(13), ""), Caract(10), ""))).Nomme("accueil")
	FIN
FIN
```

`GET /` répond `Bienvenue sur Ebony 0.1.5` (la version est lue dans `ebony/VERSION`, donc elle suit `ebony upgrade`). La procédure `…DeclareRoutes` est appelée **une fois**, au démarrage du service ; elle porte le préfixe de l'identifiant de votre projet (`AppBoutique` pour `boutique`) parce que les procédures d'une Collection sont globales en OWL.

Une route est un **modèle d'adresse** et un **gestionnaire** : une procédure qui reçoit le contexte de la requête (`c`), ou une lambda comme ci-dessus. Une lambda OWL ne voit que les variables globales : dès qu'un gestionnaire grossit, écrivez-le comme une procédure.

```owl
AppBoutiqueRoutes est une CollectionDeProcédures
	PROCEDURE Salue(oC est un cEbContexte)
		oC.EcritTexte("Bonjour " + oC.LitParam("nom"))
	FIN

	PROCEDURE AppBoutiqueDeclareRoutes()
		cEbRouteur.Get("bonjour/:nom", AppBoutiqueRoutes.Salue).Nomme("bonjour")
	FIN
FIN
```

## Les méthodes et les adresses

| Méthode du routeur | Verbe HTTP |
|---|---|
| `Get`, `Post`, `Put`, `Patch` | `GET`, `POST`, `PUT`, `PATCH` |
| `Supprime` | `DELETE` (`Delete` est refusé comme nom de méthode par OWL) |

Dans le modèle d'adresse :

- `clients/:id` : un **segment variable**, lu par `c.LitParam("id")` ;
- `bonjour/:nom?` : un segment variable **facultatif** ;
- à égalité, la route qui a le plus de segments fixes gagne (`clients/nouveau` avant `clients/:id`) ; sinon la première déclarée.

Une route peut être **nommée** (`.Nomme("clients.show")`), contrainte (`.Contrainte("id", "^[0-9]+$")` : le paramètre doit correspondre à l'expression) et liée à un hôte (`.Domaine(...)`). `cEbRouteur.Url("clients.show", tParametres)` rend l'adresse d'une route nommée (sans préfixe, sauf celui des groupes : une route `clients/:id` nommée `clients.show` dans un groupe `api` donne `/api/clients/42`).

Une adresse inconnue répond **404** ; une adresse connue avec une autre méthode répond **405**.

## Groupes et ressources

Un **groupe** donne un préfixe à toutes les routes qu'une procédure déclare ; les groupes s'imbriquent.

```owl
PROCEDURE DeclareV1()
	cEbRouteur.Get("clients", AppBoutiqueRoutes.AfficheClients).Nomme("clients.liste")
FIN

PROCEDURE AppBoutiqueDeclareRoutes()
	cEbRouteur.Groupe("v1", AppBoutiqueRoutes.DeclareV1)
FIN
```

`GET /v1/clients` répond.

Une **ressource** déclare d'un coup les cinq routes d'un contrôleur : `cEbRouteur.Ressource("produits", oControleur)`. Le contrôleur est une classe qui implémente l'interface `iEbControleur` (`Index`, `Montre`, `Cree`, `Met`, `Efface`, chacune reçoit le contexte) ; les routes sont nommées `produits.index`, `produits.show`, `produits.store`, `produits.update` et `produits.destroy`.

`ebony make controller Produit` écrit ce contrôleur pour vous : `app/http/ControleurProduit.owl`, une classe `cControleurProduit` qui implémente `iEbControleur`, avec une réponse de départ par action (`[]`, `{}`, 201, 204) à remplacer. Le nom peut avoir plusieurs mots (`ebony make controller Bon de commande` donne `cControleurBonDeCommande`). La commande ne touche pas à `start/Routes.owl` : elle affiche les deux lignes à y ajouter, dans la procédure qui déclare vos routes.

```owl
oControleur est un cControleurProduit
cEbRouteur.Ressource("produit", oControleur)
```

Elle ne remplace jamais un fichier : si `ControleurProduit.owl` existe, rien n'est écrit. `--dry-run` dit ce qui serait écrit, `--json` donne le résultat pour un outil.

## Le contexte de la requête

Chaque gestionnaire reçoit un `cEbContexte` : la requête et la réponse au même endroit.

| Pour lire | Méthode |
|---|---|
| un segment de l'adresse | `c.LitParam("id")` |
| un paramètre de la query (`?page=2`) | `c.LitQuery("page")` |
| le corps brut | `c.LitCorps()` |
| un champ de formulaire | `c.LitFormulaire("nom")` |
| un en-tête, quelle que soit la casse | `c.LitEntete("Content-Type")` |
| un cookie | `c.LitCookie("nom")` |

Chaque lecture rend un texte, vide si la valeur est absente.

| Pour répondre | Méthode |
|---|---|
| du JSON | `c.EcritJson("{...}")` |
| du texte | `c.EcritTexte("...")` |
| fixer le statut | `c.Statut(201)` |
| rediriger (302) | `c.Redirige("/ailleurs")` |
| un en-tête | `c.PoseEntete("X-Version", "1")` |

La réponse s'écrit **en chaîne** : `c.Statut(201).EcritJson("{...}")`. Une valeur à passer d'un middleware à la route se range dans le sac de données de la requête : `c.PoseDonnee("utilisateur", "ada")`, relu par `c.Donnee("utilisateur")`.

## Les middlewares

Un middleware est une procédure qui reçoit le contexte et décide de la suite. `c.Suivant()` passe au middleware suivant, puis à la route ; ce qui est écrit après `Suivant()` s'exécute au retour (enchaînement « en oignon »). Un middleware qui n'appelle pas `Suivant()` **arrête la chaîne** et répond lui-même.

```owl
PROCEDURE ExigeEntete(oC est un cEbContexte)
	SI oC.LitEntete("X-Cle") = "" ALORS
		oC.Arrête(401, `{"code":"non_autorise","message":"X-Cle est exigé."}`)
	SINON
		oC.Suivant()
	FIN
FIN
```

Où le brancher :

- `cEbRouteur.UtiliseGlobal(proc)` : toutes les routes déclarées ensuite ;
- `cEbRouteur.GroupeUtilise("v1", proc, DeclareV1)` : toutes les routes d'un groupe ;
- `cEbRouteur.Get(...).Utilise(proc)` : une seule route ;
- `.UtiliseParam(proc, "limite", "3/60")` : avec une paire clé/valeur que le middleware lit par `c.ParamMiddleware("limite")`.

`ebony make middleware Journal` écrit un middleware de départ : `app/http/MiddlewareJournal.owl`, une Collection `<Identifiant>MiddlewareJournal` (l'identifiant de votre projet, par exemple `AppBoutique`) avec la procédure `<Identifiant>PasseJournal`, qui appelle seulement `Suivant()`. La commande ne touche pas à `start/Routes.owl` : elle affiche les trois façons de le brancher, avec les noms exacts, par exemple `cEbRouteur.UtiliseGlobal(AppBoutiqueMiddlewareJournal.AppBoutiquePasseJournal)`. Comme `make controller`, elle ne remplace jamais un fichier ; `--dry-run` et `--json` existent.

## Les erreurs

Une exception levée dans un gestionnaire ou un middleware devient une réponse : le routeur l'attrape. `cEbRouteur.Abandonne(404, "Client introuvable")` lève une erreur HTTP ; `ExceptionDéclenche(403, "Interdit")` aussi.

La réponse standard est une ligne JSON `{"code":"introuvable","message":"Client introuvable"}` ; le statut HTTP est celui de l'erreur. Les codes 400, 401, 404, 409, 415, 422 et 503 ont leur `code` habituel ; une erreur du serveur (500, ou une exception qui n'est pas HTTP) répond toujours le même message, **sans montrer le détail**.

Pour changer la réponse d'un code, ou de toutes les erreurs :

- `cEbRouteur.GereCode(418, proc)` : un gestionnaire pour ce code (il reçoit le contexte et le message) ;
- `cEbRouteur.GereGlobal(proc)` : un gestionnaire pour toutes les exceptions sans gestionnaire propre ;
- `cEbRouteur.Rapporte(proc)` : appelé pour les erreurs du serveur seulement, pour les journaliser.

## Le conteneur d'injection

Pour qu'un contrôleur reçoive ses dépendances, rangez des **fabriques** par nom dans le conteneur, au démarrage, puis résolvez-les :

```owl
cEbConteneur.LieUnique("depot", UneFabriqueDeDepot)     // créé à la première résolution, puis partagé
cEbConteneur.Lie("horloge", UneFabriqueDHorloge)         // un objet neuf à chaque résolution
unDepot est un cDepot <- cEbConteneur.Resous("depot")
```

Il n'y a pas de câblage automatique : la fabrique construit l'objet et lui passe ses dépendances par le constructeur. `Resous` rend une valeur sans type, rangez-la dans une variable typée avec `<-` (`unDepot est un cDepot <- cEbConteneur.Resous("depot")`) : avec `=`, OWL 1.11 range une copie de l'objet, et l'instance partagée n'est plus celle que vous modifiez. Un nom inconnu ou en double lève une erreur.

## Voir les routes déclarées

`ebony route list` affiche les routes du projet courant, sans démarrer le service, une ligne par route et dans l'ordre de déclaration :

```
GET /  [accueil]
GET /v1/clients/:id  [clients.show]
POST /v1/clients  [clients.store]
```

La première fois, ebony écrit `ebony-routes.owl` à la racine du projet : un petit script qui appelle la procédure de vos routes (`AppBoutiqueDeclareRoutes()`) puis affiche la liste. Il est à vous, ebony ne le remplace jamais ; si vous renommez cette procédure dans `start/Routes.owl`, changez aussi son nom dans le script. Vous pouvez l'ajouter à git ou l'ignorer. La commande lance `owl ebony-routes.owl`, donc OWL compile le projet : comptez la même durée qu'un `owl --check`.

Un projet sans route répond « Aucune route déclarée dans ce projet. ». La liste vient de `cEbRouteur.ListeRoutes()`, que vous pouvez aussi appeler vous-même.

## Limites à connaître

- Une lambda ne capture rien : elle ne voit que les variables globales.
- Un appel **qualifié** par le nom d'une Collection (`MaCollection.Procedure(...)`) marche depuis une procédure, pas depuis une méthode de classe ni depuis le service. Dans ces deux cas, appelez la procédure sans la qualifier.
- Le service traite **une requête à la fois** : le temps d'une route retarde les suivantes.
- `OPTIONS` n'atteint pas votre code : OWL répond 404 avant.
