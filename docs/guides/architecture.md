# Comment une requête traverse un projet Ebony

Ce guide explique ce qui se passe entre l'arrivée d'une requête HTTP et la réponse, et **où écrire quoi** dans un projet créé par `ebony new`. Les noms de fichiers sont ceux d'un projet `boutique` (voir [la structure](structure.md)).

## Le chemin d'une requête

```text
Requête HTTP                GET /bonjour/Ada
      │
      ▼
owl serve                   monte le service du projet (start/ServiceBoutique.owl)
      │
      ▼
Service généré              GET /health : il y répond lui-même ;
      │                     tout autre chemin : une opération par verbe HTTP
      ▼                     (AiguilleGet, AiguillePost, AiguillePut, AiguillePatch, AiguilleDelete)
Contexte de requête         cEbContexte : méthode, segments de l'adresse, corps, en-têtes
      │
      ▼
Routeur                     cEbRouteur.Repond : choisit la route (sinon 404 ou 405)
      │
      ▼
Middlewares                 ceux du serveur, puis ceux des groupes, puis ceux de la route ;
      │                     chacun appelle Suivant() ou répond lui-même
      ▼
Route                       le gestionnaire de start/Routes.owl : lit le contexte, écrit la réponse
      │
      ▼
Réponse                     statut, type, en-têtes et corps recopiés dans la réponse d'OWL
```

Le **service** généré ne contient aucune de vos routes. Il convertit la requête native d'OWL en un `cEbContexte` (OWL ne permet pas de passer sa requête à une procédure), le remet au routeur, puis recopie le statut, le type de contenu, les en-têtes et le corps du contexte dans la réponse d'OWL.

## Les étapes

**1. Le démarrage.** Au lancement, `FinInitialisation` du service crée l'application (configuration, journal), la démarre, puis appelle la procédure de `start/Routes.owl` qui déclare les routes. Cette procédure s'exécute **une fois** : les routes vivent en mémoire jusqu'à l'arrêt. Voir [Routes, contexte et middlewares](routes.md).

**2. Le choix de la route.** Le routeur compare l'adresse et la méthode à chaque route déclarée. Si plusieurs routes correspondent, il prend celle qui a le plus de segments littéraux ; à égalité, la première déclarée. Si aucune route ne correspond à l'adresse, la réponse est un `404` ; si une route existe pour l'adresse mais pour un autre verbe, c'est un `405` :

```text
GET  /zzz          →  404  {"code":"introuvable","message":"Route inconnue."}
POST /bonjour/Ada  →  405  {"code":"methode_non_permise","message":"Méthode non permise pour cette route."}
```

**3. Les middlewares.** Un middleware est une procédure qui reçoit le contexte. Il peut agir avant la route, appeler `Suivant()` pour passer au middleware suivant (ou à la route quand il n'y en a plus), puis agir après. Un middleware qui n'appelle pas `Suivant()` arrête la chaîne ; `Arrête(code, texte)` répond tout de suite.

**4. La route.** Le gestionnaire lit ce dont il a besoin dans le contexte (`LitParam`, `LitQuery`, `LitCorps`, `LitEntete`…) et écrit la réponse (`EcritTexte`, `EcritJson`, `Statut`, `Redirige`, `PoseEntete`). Le contexte garde la réponse en mémoire ; le service la recopie à la fin.

## Les erreurs

Tout le routage s'exécute dans un bloc qui attrape les exceptions : **une exception levée dans un middleware ou dans une route devient la réponse**, par un point unique. Pour répondre par une erreur HTTP depuis une route, levez l'exception :

```owl
cEbRouteur.Abandonne(404, "Produit introuvable")
```

Le routeur décide de la réponse dans cet ordre :

1. si un **rapporteur** est posé (`cEbRouteur.Rapporte`), il est appelé pour les erreurs du serveur (code 500 et plus, ou exception qui n'est pas HTTP), jamais pour une erreur du client. Le service généré en pose un, qui écrit une ligne dans le journal ;
2. un gestionnaire propre à ce code (`cEbRouteur.GereCode(code, procédure)`), s'il existe ;
3. sinon le gestionnaire global (`cEbRouteur.GereGlobal(procédure)`), s'il existe ;
4. sinon la **réponse standard** : `{"code":"…","message":"…"}`.

La réponse standard garde le code pour 400, 401, 404, 409, 415, 422 et 503, et pour toute autre erreur du client (403, 405…), qui reçoit le code `erreur_http`. Tout le reste est un `500` au message fixe (`{"code":"erreur_interne","message":"Une erreur interne est survenue."}`) : **le détail d'une erreur du serveur va au journal, jamais au client**.

Une exception levée en dehors du routage passe par le gestionnaire `surErreur` du service, qui utilise le même gestionnaire central.

Le routeur et ses gestionnaires d'erreurs sont détaillés dans [Routes, contexte et middlewares](routes.md#les-erreurs).

## Où écrire quoi

- **Une route** : dans `start/Routes.owl`, dans la procédure qui déclare les routes.
- **Un gestionnaire long** : une procédure d'une Collection de votre projet, que la route désigne (une lambda OWL ne voit que les variables globales).
- **Un traitement commun à plusieurs routes** (journal d'accès, contrôle d'un en-tête) : un middleware, posé sur un groupe ou sur le serveur.
- **Une réponse d'erreur propre à un code** : `GereCode`.
- **Ce qui dépend du démarrage de l'application** (configuration, journal) : la bibliothèque `ebony/` s'en charge ; ne la modifiez pas.

Les fichiers générés sont les vôtres, sauf `ebony/` : relancer une commande de création ne les remplace jamais.

## Les tests

Chaque accès au système (disque, horloge, sortie du journal) passe par un contrat, avec un adaptateur réel et un adaptateur de test : on teste sans toucher au disque. Pour tester une route sans lancer de serveur, on construit un contexte (`cEbContexte`) et on le donne au routeur. Les tests se lancent avec `owl test` : voir [Tester](tests.md).

## L'arrêt et la charge

À l'arrêt, `Fermeture()` du service arrête l'application. **`owl serve` traite les requêtes une par une** : le temps d'une route retarde les suivantes. Une route doit donc répondre vite.
