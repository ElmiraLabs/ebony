# Test de scripts\genere-aiguillage.ps1 : les deux aiguillages (commandes et sous-commandes) generes d'apres de faux modules, ses refus, -Verifie, et le resultat compile et s'execute.
# Sans rien ecrire dans le depot : tout se passe dans des dossiers temporaires du systeme a nom unique, supprimes a la fin. owl n'est lance qu'une fois, sur un mini-projet de deux fichiers (quelques secondes).
# Usage : .\tests\integration\aiguillage.ps1      (code de sortie 0 si tout passe, 1 sinon). Ce fichier reste ASCII.

$racine = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$programmePowerShell = (Get-Process -Id $PID).Path
$utf8 = New-Object System.Text.UTF8Encoding($false)
$echecs = 0
$zones = New-Object 'System.Collections.Generic.List[string]'

function Verifie([string]$Titre, [bool]$Condition, [string]$Detail) {
    if ($Condition) { Write-Host ("  [OK]     " + $Titre) }
    else { Write-Host ("  [ECHEC]  " + $Titre) -ForegroundColor Red; if ($Detail) { Write-Host ("           " + $Detail) }; $script:echecs++ }
}

function Nouvelle-Zone {
    $zone = Join-Path ([IO.Path]::GetTempPath()) ('eb_aiguillage_' + [guid]::NewGuid().ToString('N').Substring(0, 8))
    New-Item -ItemType Directory -Path $zone | Out-Null
    $script:zones.Add($zone)
    return $zone
}

# Un faux depot : le generateur et ses deux modeles, un dossier src\commandes, un dossier modules vide.
function Nouveau-Depot {
    $depot = Nouvelle-Zone
    New-Item -ItemType Directory -Path (Join-Path $depot 'scripts') | Out-Null
    foreach ($nom in 'genere-aiguillage.ps1', 'aiguillage.tpl', 'aiguillage-sous.tpl') { Copy-Item -LiteralPath (Join-Path $racine ('scripts\' + $nom)) -Destination (Join-Path $depot 'scripts') }
    New-Item -ItemType Directory -Path (Join-Path $depot 'src\commandes') -Force | Out-Null
    New-Item -ItemType Directory -Path (Join-Path $depot 'modules') | Out-Null
    return $depot
}

function Declare-Module([string]$Depot, [string]$Module, [string]$Json) {
    $dossier = Join-Path $Depot ('modules\' + $Module + '\outils')
    New-Item -ItemType Directory -Path $dossier -Force | Out-Null
    [IO.File]::WriteAllText((Join-Path $dossier 'commandes.json'), $Json, $utf8)
}

# Lance le generateur dans le faux depot ; rend le code de sortie et tout ce qu'il a ecrit (sortie et erreurs).
function Genere([string]$Depot, [bool]$Verifie) {
    $arguments = @('-NoProfile', '-File', (Join-Path $Depot 'scripts\genere-aiguillage.ps1'), '-Racine', $Depot)
    if ($Verifie) { $arguments += '-Verifie' }
    $sortie = (& $programmePowerShell @arguments 2>&1 | ForEach-Object { "$_" }) -join "`n"
    $code = $LASTEXITCODE
    # PowerShell coupe les longs messages d'erreur en fin de ligne : les espaces sont normalises pour que les recherches de phrases tiennent.
    return [pscustomobject]@{ Code = $code; Sortie = ($sortie -replace '\s+', ' ') }
}

function Lit([string]$Depot, [string]$Fichier) { return [IO.File]::ReadAllText((Join-Path $Depot ('src\commandes\' + $Fichier)), $utf8) }

function Nombre-De-Lignes([string]$Texte, [string]$Motif) { return ([regex]::Matches($Texte, $Motif, 'Multiline')).Count }

$jsonCoeur = '{ "commandes": [ { "noms": ["", "aide"], "procedure": "EbAfficheAide" }, { "noms": ["make"], "procedure": "EbExecuteMake" }, { "parent": "make", "noms": ["controller"], "procedure": "EbExecuteMakeController" } ] }'
$jsonModule = '{ "commandes": [ { "noms": ["migrate"], "procedure": "EbExecuteMigrate" }, { "parent": "make", "noms": ["resource"], "procedure": "EbExecuteMakeResource" }, { "parent": "make", "noms": ["migration"], "procedure": "EbExecuteMakeMigration" } ] }'

try {
    Write-Host "sans sous-commande : le comportement d'avant"
    $depot = Nouveau-Depot
    Declare-Module $depot 'core' '{ "commandes": [ { "noms": ["version"], "procedure": "EbExecuteVersion" } ] }'
    $r = Genere $depot $false
    Verifie "le generateur reussit" ($r.Code -eq 0) $r.Sortie
    $principal = Lit $depot 'EbAiguillage.owl'
    $sous = Lit $depot 'EbAiguillageSous.owl'
    Verifie "l'aiguillage des commandes porte la commande" ($principal -match 'CAS "version"\s+EbExecuteVersion\(\)') ''
    Verifie "l'aiguillage des sous-commandes n'a aucune ligne CAS (hors AUTRE CAS)" ((Nombre-De-Lignes $sous '^\t+CAS ') -eq 0) ''
    Verifie "l'aiguillage des sous-commandes ne garde pas de ligne vide parasite" (-not ($sous -match "SELON [^\n]*\n\n")) ''
    $r = Genere $depot $true
    Verifie "-Verifie : a jour" ($r.Code -eq 0) $r.Sortie

    Write-Host "avec des sous-commandes (le coeur et un module)"
    $depot = Nouveau-Depot
    Declare-Module $depot 'core' $jsonCoeur
    Declare-Module $depot 'burin' $jsonModule
    $r = Genere $depot $false
    Verifie "le generateur reussit" ($r.Code -eq 0) $r.Sortie
    Verifie "il dit combien de commandes et de sous-commandes" (($r.Sortie -match '4 nom\(s\) de commande') -and ($r.Sortie -match '3 nom\(s\) de sous-commande')) $r.Sortie
    $principal = Lit $depot 'EbAiguillage.owl'
    $sous = Lit $depot 'EbAiguillageSous.owl'
    Verifie "l'aiguillage des commandes ne contient aucune sous-commande" (($principal -notmatch 'EbExecuteMakeResource') -and ($principal -notmatch 'EbExecuteMakeController') -and ($principal -match 'CAS "make"\s+EbExecuteMake\(\)')) ''
    Verifie "chaque sous-commande a sa ligne (commande puis sous-commande)" (($sous -match 'CAS "make controller"\s+EbExecuteMakeController\(\)') -and ($sous -match 'CAS "make resource"\s+EbExecuteMakeResource\(\)') -and ($sous -match 'CAS "make migration"\s+EbExecuteMakeMigration\(\)')) ''
    Verifie "la liste des sous-commandes d'une commande : le coeur d'abord, puis le module, dans l'ordre du fichier" ($sous -match 'CAS "make"\s+RENVOYER "controller\|resource\|migration"') ''
    Verifie "une commande sans sous-commande n'a pas de liste" ($sous -notmatch 'CAS "migrate"') ''
    $r = Genere $depot $true
    Verifie "-Verifie : a jour" ($r.Code -eq 0) $r.Sortie
    [IO.File]::AppendAllText((Join-Path $depot 'src\commandes\EbAiguillageSous.owl'), "// modifie a la main`n", $utf8)
    $r = Genere $depot $true
    Verifie "-Verifie : un aiguillage des sous-commandes modifie a la main est refuse et nomme" (($r.Code -eq 1) -and ($r.Sortie -match 'EbAiguillageSous\.owl n''est pas a jour')) $r.Sortie
    $null = Genere $depot $false
    [IO.File]::AppendAllText((Join-Path $depot 'src\commandes\EbAiguillage.owl'), "// modifie a la main`n", $utf8)
    $r = Genere $depot $true
    Verifie "-Verifie : un aiguillage des commandes modifie a la main est refuse et nomme" (($r.Code -eq 1) -and ($r.Sortie -match 'EbAiguillage\.owl n''est pas a jour')) $r.Sortie

    Write-Host "refus"
    $cas = @(
        @{ Titre = "un couple (parent, nom) declare deux fois (deux modules)"; Module = '{ "commandes": [ { "parent": "make", "noms": ["controller"], "procedure": "EbExecuteAutre" } ] }'; Attendu = "sous-commande 'make controller' est declaree deux fois" },
        @{ Titre = "un parent que aucun module ne declare comme commande"; Module = '{ "commandes": [ { "parent": "inconnue", "noms": ["x"], "procedure": "EbExecuteX" } ] }'; Attendu = "parent 'inconnue', qui n'est declare comme commande par aucun module" },
        @{ Titre = "un nom de sous-commande avec une majuscule"; Module = '{ "commandes": [ { "parent": "make", "noms": ["Resource"], "procedure": "EbExecuteX" } ] }'; Attendu = "nom de sous-commande invalide" },
        @{ Titre = "un nom de sous-commande vide"; Module = '{ "commandes": [ { "parent": "make", "noms": [""], "procedure": "EbExecuteX" } ] }'; Attendu = "nom de sous-commande invalide" },
        @{ Titre = "un parent invalide"; Module = '{ "commandes": [ { "parent": "Make", "noms": ["x"], "procedure": "EbExecuteX" } ] }'; Attendu = "parent invalide" },
        @{ Titre = "un parent qui est lui-meme une sous-commande (un seul niveau)"; Module = '{ "commandes": [ { "parent": "controller", "noms": ["x"], "procedure": "EbExecuteX" } ] }'; Attendu = "parent 'controller', qui n'est declare comme commande par aucun module" }
    )
    foreach ($essai in $cas) {
        $depotRefus = Nouveau-Depot
        Declare-Module $depotRefus 'core' $jsonCoeur
        Declare-Module $depotRefus 'zzz' $essai.Module
        $r = Genere $depotRefus $false
        Verifie ("refus : " + $essai.Titre) (($r.Code -eq 1) -and $r.Sortie.Contains($essai.Attendu)) $r.Sortie
    }
    # Le meme nom de commande (sans parent) dans deux modules reste refuse, comme avant.
    $depotDouble = Nouveau-Depot
    Declare-Module $depotDouble 'core' $jsonCoeur
    Declare-Module $depotDouble 'zzz' '{ "commandes": [ { "noms": ["make"], "procedure": "EbExecuteAutreMake" } ] }'
    $r = Genere $depotDouble $false
    Verifie "refus : une commande declaree deux fois (deux modules) reste refusee" (($r.Code -eq 1) -and $r.Sortie.Contains("la commande 'make' est declaree deux fois")) $r.Sortie

    Write-Host "le resultat compile et s'execute (owl, mini-projet hors depot)"
    $projet = Nouvelle-Zone
    Copy-Item -LiteralPath (Join-Path $depot 'src\commandes\EbAiguillageSous.owl') -Destination $projet
    # Le depot du cas precedent a ete modifie a la main : on regenere avant de copier.
    $null = Genere $depot $false
    Copy-Item -LiteralPath (Join-Path $depot 'src\commandes\EbAiguillageSous.owl') -Destination $projet -Force
    $souches = @'
EbEssaiSouches est une CollectionDeProc{E}dures
	PROCEDURE EbExecuteMakeController()
		Trace("souche-controller")
	FIN

	PROCEDURE EbExecuteMakeResource()
		Trace("souche-resource")
	FIN

	PROCEDURE EbExecuteMakeMigration()
		Trace("souche-migration")
	FIN
FIN
'@
    [IO.File]::WriteAllText((Join-Path $projet 'souches.owl'), $souches.Replace("`r`n", "`n").Replace('{E}', [string][char]0xE9), $utf8)
    $essai = @'
SI EbExecuteSousCommande("make", "resource") ALORS
	Trace("trouvee-resource")
SINON
	Trace("absente-resource")
FIN
SI EbExecuteSousCommande("make", "inconnue") ALORS
	Trace("trouvee-inconnue")
SINON
	Trace("absente-inconnue")
FIN
SI EbExecuteSousCommande("autre", "resource") ALORS
	Trace("trouvee-autre")
SINON
	Trace("absente-autre")
FIN
Trace("liste-make=" + EbSousCommandesDe("make"))
Trace("liste-autre=[" + EbSousCommandesDe("autre") + "]")
'@
    [IO.File]::WriteAllText((Join-Path $projet 'essai.owl'), $essai.Replace("`r`n", "`n"), $utf8)
    Push-Location -LiteralPath $projet
    try {
        $sortieOwl = (cmd /c "owl essai.owl 2>&1") -join "`n"
        $codeOwl = $LASTEXITCODE
    } finally { Pop-Location }
    Verifie "owl compile et execute l'aiguillage genere (code 0)" ($codeOwl -eq 0) $sortieOwl
    Verifie "une sous-commande declaree est executee et trouvee" (($sortieOwl -match 'souche-resource') -and ($sortieOwl -match 'trouvee-resource')) $sortieOwl
    Verifie "une sous-commande inconnue n'execute rien et rend Faux" (($sortieOwl -match 'absente-inconnue') -and ($sortieOwl -notmatch 'trouvee-inconnue')) $sortieOwl
    Verifie "un nom de commande inconnu rend Faux, meme avec le nom d'une sous-commande existante" (($sortieOwl -match 'absente-autre') -and ($sortieOwl -notmatch 'trouvee-autre')) $sortieOwl
    Verifie "une seule souche est executee" ((Nombre-De-Lignes $sortieOwl '^souche-') -eq 1) $sortieOwl
    Verifie "la liste des sous-commandes est rendue, vide pour une commande sans sous-commande" (($sortieOwl -match 'liste-make=controller\|resource\|migration') -and ($sortieOwl -match 'liste-autre=\[\]')) $sortieOwl
}
catch { Write-Host ("  [ECHEC]  exception inattendue : " + $_) -ForegroundColor Red; $echecs++ }
finally {
    foreach ($zone in $zones) { if (Test-Path -LiteralPath $zone) { Remove-Item -LiteralPath $zone -Recurse -Force -Confirm:$false } }
}

if ($echecs -eq 0) { Write-Host "OK : l'aiguillage des sous-commandes est genere, refuse ce qu'il doit refuser et s'execute"; exit 0 }
Write-Host ($echecs.ToString() + " verification(s) en echec") -ForegroundColor Red
exit 1
