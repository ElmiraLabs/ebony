// Aiguillage généré par scripts\genere-aiguillage.ps1 d'après commandes.json : ne pas le modifier à la main.
// Chaque commande est une procédure EbExecute<Nom>() sans argument.
EbAiguillage est une CollectionDeProcédures

	PROCEDURE EbExecuteCommande(sCommande est une chaîne)
		SELON sCommande
{{CAS}}
			AUTRE CAS
			ExceptionDéclenche(9, "Commande inconnue : « " + sCommande + " ». Essayez « ebony aide ».")
		FIN
	FIN
FIN
