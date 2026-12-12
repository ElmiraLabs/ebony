# Adopter Ebony dans un projet OWL existant

Vous avez déjà un projet OWL (un `projet.owl`) et vous voulez y ajouter Ebony sans repartir de zéro. `ebony init` ajoute la bibliothèque et `ebony.conf` sans rien écraser. Il **n'écrit pas** de service REST : c'est lui qui démarre l'application (configuration, journal), que `ebony new` génère. Ce guide montre comment l'ajouter. Le parcours part d'un projet créé par `owl new projet Boutique`.

## 1. Ajouter Ebony

À la racine du projet :

```powershell
ebony init
```

`ebony init` accepte les mêmes options que `ebony new`, sans nom de projet. Il écrit : `ebony/` (la bibliothèque), `ebony.conf`, `.gitignore`, `README.md` et `AGENTS.md` (consignes pour un assistant de code) s'ils n'existent pas. Pas de fichier de configuration : un projet sans module n'en a pas besoin (voir [la configuration](configuration.md)). **Il conserve tout fichier existant**, `projet.owl` compris, et le dit : « Conservés : projet.owl (non modifiés) ». Le projet compile ensuite sans autre changement (`owl --check projet.owl`).

Sur un projet sans module, il n'y a rien d'autre à faire que d'ajouter le service de l'étape suivante (il liste « Conservés : projet.owl (non modifiés) » et ne demande rien de plus).

Relancer `ebony init` dans un projet qui utilise déjà Ebony est refusé (code 1) : il renvoie vers `ebony upgrade`.

## 2. Ajouter le service qui démarre l'application

Créez `start/ServiceBoutique.owl` (le nom est libre, il doit être unique dans le projet) :

```owl
ServiceBoutique est un ServiceREST
	PROPRIETES
		UrlBase = []
	FIN

	PROCEDURE FinInitialisation()
		oLecture est un cEbLectureEnvReelle
		oSortie  est un cEbSortieJournalConsole
		oHorloge est un cEbHorlogeSysteme
		oApp     est un cEbApplication(oLecture, oSortie, oHorloge)
		cEbServiceApplication.Definit(oApp)
		cEbServiceApplication.Application().Démarre()
	FIN

	PROCEDURE Fermeture()
		cEbServiceApplication.Arrête()
	FIN

	PROCEDURE surErreur()
		cEbServiceApplication.Application().Journal().Erreur("Erreur dans une route : " + ExceptionInfo(errMessage))
		MoiMême..Réponse..CodeÉtat    = httpErreurServeur
		MoiMême..Réponse..TypeContenu = "application/json"
		MoiMême..Réponse..Corps       = `{"code":"erreur_interne","message":"Une erreur interne est survenue."}`
	FIN

	Sante est une OpérationHTTP
		PROPRIETES
			Méthode  = httpGet
			Chemin   = ["health"]
			Réponses = [httpOK, httpServiceIndisponible]
			CodeÉtat = httpOK
		FIN
		PROCEDURE surRequête() : chaîne
			MoiMême..Réponse..TypeContenu = "application/json"
			oSante est un cEbSante <- cEbServiceApplication.Application().Sante()
			SI PAS oSante.Saine() ALORS
				MoiMême..Réponse..CodeÉtat = httpServiceIndisponible
			FIN
			MoiMême..Réponse..Corps = oSante.Corps()
			RENVOYER ""
		FIN
	FIN

	Bonjour est une OpérationHTTP
		PROPRIETES
			Méthode  = httpGet
			Chemin   = ["bonjour"]
			Réponses = [httpOK]
			CodeÉtat = httpOK
		FIN
		PROCEDURE surRequête() : chaîne
			RENVOYER "Bonjour"
		FIN
	FIN
FIN
```

- `FinInitialisation` crée l'application unique, lit la configuration (voir [Configuration](configuration.md)) et démarre le journal. L'application est posée dans `cEbServiceApplication`, pas dans une variable du bloc du service.
- `Sante` répond à `GET /health` : 200 et `{"statut":"ok"}` tant que l'application tourne, 503 sinon.
- `Bonjour` est une route d'exemple : remplacez-la par les vôtres.

Le service d'un projet créé par `ebony new` fait davantage (il monte le routeur d'Ebony et déclare les routes dans `start/Routes.owl`) : comparez avec le dossier `start/` d'un projet neuf pour voir le détail.

Si votre projet a déjà un `ServiceREST`, vous pouvez y ajouter `FinInitialisation` et `Fermeture` au lieu de créer un second service : une seule application est partagée par tous les services.

## 3. Lancer

```powershell
owl --check projet.owl
owl serve --port 8080
```

Puis, depuis un autre terminal :

```powershell
curl.exe -s http://127.0.0.1:8080/health    # {"statut":"ok"}
curl.exe -s http://127.0.0.1:8080/bonjour   # Bonjour
ebony request GET /bonjour --port 8080
```

Le journal de démarrage écrit une ligne JSON `Application démarrée` (voir [Journalisation](journalisation.md)).
