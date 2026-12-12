// Aiguillage des sous-commandes généré par scripts\genere-aiguillage.ps1 : ne pas le modifier à la main.
// Une ligne CAS par sous-commande, sous la forme « <commande> <sous-commande> » ; chacune est une procédure EbExecute<Nom>() sans argument.
EbAiguillageSous est une CollectionDeProcédures

	// Exécute la sous-commande de cette commande. Rend Vrai si elle existe, Faux sinon.
	PROCEDURE EbExecuteSousCommande(sCommande est une chaîne, sSousCommande est une chaîne) : booléen
		sCle est une chaîne = sCommande + " " + sSousCommande
		SELON sCle
{{CAS}}
			AUTRE CAS
			RENVOYER Faux
		FIN
		RENVOYER Vrai
	FIN

	// Les noms des sous-commandes de cette commande, séparés par « | » ; vide si elle n'en a aucune.
	PROCEDURE EbSousCommandesDe(sCommande est une chaîne) : chaîne
		SELON sCommande
{{LISTES}}
			AUTRE CAS
			RENVOYER ""
		FIN
		RENVOYER ""
	FIN
FIN
