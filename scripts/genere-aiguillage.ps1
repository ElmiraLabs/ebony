# Genere les deux aiguillages d'apres les declarations des modules : modules\<nom>\outils\commandes.json.
#   src\commandes\EbAiguillage.owl      une ligne CAS par commande (modele : scripts\aiguillage.tpl)
#   src\commandes\EbAiguillageSous.owl  une ligne CAS par sous-commande, et la liste des sous-commandes de chaque commande (modele : scripts\aiguillage-sous.tpl)
#
# OWL sait appeler une procedure par son nom (ExecuteTraitement) mais PAS une procedure de Collection, ni meme une procedure de projet des qu'un projet.owl est present
# (OWL 1.11.0) : appeler la commande ou la sous-commande d'un module demande du code qui la nomme.
# Ces aiguillages sont donc ECRITS par ce script et versionnes ; -Verifie (utilise par scripts\controle-commandes.ps1) echoue si l'un d'eux n'est pas a jour. Un commandes.json :
#   { "commandes": [
#       { "noms": ["token"], "procedure": "EbExecuteToken" },
#       { "parent": "make", "noms": ["resource"], "procedure": "EbExecuteMakeResource" } ] }
# "noms" : un ou plusieurs noms de commande (minuscules ASCII ; "" est le nom vide, sans commande) ; "procedure" : une procedure sans argument.
# "parent" (facultatif) : l'entree est une SOUS-commande de cette commande (un seul niveau : "ebony make resource") ; le parent doit etre une commande declaree par un module, sans parent,
# et les noms d'une sous-commande sont des minuscules ASCII non vides.
# Ordre : le coeur d'abord (module core), puis les autres modules par ordre alphabetique ; dans un module, l'ordre du fichier. Un nom de commande en double entre deux modules est refuse,
# un couple (parent, nom) en double aussi.
#
# Usage : .\scripts\genere-aiguillage.ps1 [-Racine <dossier>] [-Verifie]     code 0 si ecrit (ou a jour avec -Verifie), 1 sinon. Ce fichier reste ASCII.

param([string]$Racine = '', [switch]$Verifie)

$ErrorActionPreference = 'Stop'
if ($Racine -eq '') { $Racine = Split-Path $PSScriptRoot -Parent }
$Racine = (Resolve-Path -LiteralPath $Racine).Path.TrimEnd('\')
$utf8 = New-Object System.Text.UTF8Encoding($false)

function Get-CommandesDesModules([string]$RacineDepot) {
    $dossiers = @(Get-ChildItem -LiteralPath (Join-Path $RacineDepot 'modules') -Directory | Sort-Object { if ($_.Name -ceq 'core') { '' } else { $_.Name } })
    $entrees = New-Object 'System.Collections.Generic.List[object]'
    $vus = @{}
    $vusSous = @{}
    foreach ($dossier in $dossiers) {
        $fichier = Join-Path $dossier.FullName 'outils\commandes.json'
        if (-not (Test-Path -LiteralPath $fichier)) { continue }
        $json = [IO.File]::ReadAllText($fichier, $utf8) | ConvertFrom-Json
        if ($null -eq $json.commandes -or @($json.commandes).Count -eq 0) { throw ("modules/" + $dossier.Name + "/outils/commandes.json : aucune commande declaree") }
        foreach ($commande in @($json.commandes)) {
            $noms = @($commande.noms)
            if ($noms.Count -eq 0) { throw ("modules/" + $dossier.Name + "/outils/commandes.json : une commande sans nom") }
            if ($commande.procedure -notmatch '^Eb[A-Za-z0-9]+$') { throw ("modules/" + $dossier.Name + "/outils/commandes.json : procedure invalide : " + $commande.procedure) }
            $parent = ''
            if ($null -ne $commande.parent) { $parent = [string]$commande.parent }
            if ($null -ne $commande.parent -and $parent -cnotmatch '^[a-z]+$') { throw ("modules/" + $dossier.Name + "/outils/commandes.json : parent invalide (minuscules ASCII, non vide) : " + $parent) }
            foreach ($nom in $noms) {
                if ($parent -eq '') {
                    if ($nom -cnotmatch '^[a-z]*$') { throw ("modules/" + $dossier.Name + "/outils/commandes.json : nom de commande invalide (minuscules ASCII) : " + $nom) }
                    if ($vus.ContainsKey($nom)) { throw ("la commande '" + $nom + "' est declaree deux fois (" + $vus[$nom] + " et " + $dossier.Name + ")") }
                    $vus[$nom] = $dossier.Name
                } else {
                    if ($nom -cnotmatch '^[a-z]+$') { throw ("modules/" + $dossier.Name + "/outils/commandes.json : nom de sous-commande invalide (minuscules ASCII, non vide) : " + $nom) }
                    $cle = $parent + ' ' + $nom
                    if ($vusSous.ContainsKey($cle)) { throw ("la sous-commande '" + $cle + "' est declaree deux fois (" + $vusSous[$cle] + " et " + $dossier.Name + ")") }
                    $vusSous[$cle] = $dossier.Name
                }
            }
            $entrees.Add([pscustomobject]@{ Parent = $parent; Noms = $noms; Procedure = $commande.procedure; Module = $dossier.Name })
        }
    }
    foreach ($entree in $entrees) {
        if ($entree.Parent -ne '' -and -not $vus.ContainsKey($entree.Parent)) {
            throw ("la sous-commande '" + $entree.Parent + " " + ($entree.Noms -join ', ') + "' (module " + $entree.Module + ") a pour parent '" + $entree.Parent + "', qui n'est declare comme commande par aucun module")
        }
    }
    return $entrees.ToArray()
}

function New-TexteAiguillage([string]$RacineDepot) {
    $modele = [IO.File]::ReadAllText((Join-Path $RacineDepot 'scripts\aiguillage.tpl'), $utf8)
    $lignes = New-Object 'System.Collections.Generic.List[string]'
    foreach ($entree in (Get-CommandesDesModules $RacineDepot)) {
        if ($entree.Parent -ne '') { continue }
        $liste = (@($entree.Noms | ForEach-Object { '"' + $_ + '"' }) -join ', ')
        $lignes.Add("`t`t`tCAS " + $liste)
        $lignes.Add("`t`t`t" + $entree.Procedure + "()")
    }
    return $modele.Replace('{{CAS}}', ($lignes -join "`n"))
}

function New-TexteAiguillageSous([string]$RacineDepot) {
    $modele = [IO.File]::ReadAllText((Join-Path $RacineDepot 'scripts\aiguillage-sous.tpl'), $utf8)
    $sousCommandes = @(Get-CommandesDesModules $RacineDepot | Where-Object { $_.Parent -ne '' })
    $lignesCas = New-Object 'System.Collections.Generic.List[string]'
    foreach ($entree in $sousCommandes) {
        $liste = (@($entree.Noms | ForEach-Object { '"' + $entree.Parent + ' ' + $_ + '"' }) -join ', ')
        $lignesCas.Add("`t`t`tCAS " + $liste)
        $lignesCas.Add("`t`t`t" + $entree.Procedure + "()")
    }
    # Les noms des sous-commandes de chaque commande, dans l'ordre de declaration, separes par "|" (le message "Sous-commande inconnue" et l'aide les lisent).
    $lignesListes = New-Object 'System.Collections.Generic.List[string]'
    $parents = @($sousCommandes | ForEach-Object { $_.Parent } | Select-Object -Unique)
    foreach ($parent in $parents) {
        $noms = @($sousCommandes | Where-Object { $_.Parent -ceq $parent } | ForEach-Object { $_.Noms })
        $lignesListes.Add("`t`t`tCAS `"" + $parent + "`"")
        $lignesListes.Add("`t`t`tRENVOYER `"" + ($noms -join '|') + "`"")
    }
    return $modele.Replace('{{CAS}}', ($lignesCas -join "`n")).Replace('{{LISTES}}', ($lignesListes -join "`n"))
}

# Le modele laisse une ligne vide quand il n'y a aucune ligne a inserer : on la retire pour que le fichier genere ne porte pas de ligne vide parasite.
function Retire-LignesVidesParasites([string]$Texte) {
    return ($Texte -replace "(?m)^\r?\n(?=\t\t\tAUTRE CAS)", '')
}

$cibles = @(
    @{ Chemin = (Join-Path $Racine 'src\commandes\EbAiguillage.owl');     Texte = (New-TexteAiguillage $Racine);     Nom = 'src\commandes\EbAiguillage.owl' },
    @{ Chemin = (Join-Path $Racine 'src\commandes\EbAiguillageSous.owl'); Texte = (Retire-LignesVidesParasites (New-TexteAiguillageSous $Racine)); Nom = 'src\commandes\EbAiguillageSous.owl' }
)
if ($Verifie) {
    $echec = $false
    foreach ($cible in $cibles) {
        $actuel = if (Test-Path -LiteralPath $cible.Chemin) { [IO.File]::ReadAllText($cible.Chemin, $utf8) } else { '' }
        if ($actuel -ceq $cible.Texte) { Write-Host ("OK : " + $cible.Nom + " est a jour avec les commandes.json des modules") }
        else { Write-Host ("ECHEC : " + $cible.Nom + " n'est pas a jour avec les commandes.json des modules (relancer scripts\genere-aiguillage.ps1)") -ForegroundColor Red; $echec = $true }
    }
    if ($echec) { exit 1 }
    exit 0
}
foreach ($cible in $cibles) { [IO.File]::WriteAllText($cible.Chemin, $cible.Texte, $utf8) }
$toutes = @(Get-CommandesDesModules $Racine)
$nbCommandes = (@($toutes | Where-Object { $_.Parent -eq '' }) | ForEach-Object { $_.Noms.Count } | Measure-Object -Sum).Sum
$nbSous = (@($toutes | Where-Object { $_.Parent -ne '' }) | ForEach-Object { $_.Noms.Count } | Measure-Object -Sum).Sum
if ($null -eq $nbSous) { $nbSous = 0 }
Write-Host ("Ecrit : src\commandes\EbAiguillage.owl (" + $nbCommandes + " nom(s) de commande)")
Write-Host ("Ecrit : src\commandes\EbAiguillageSous.owl (" + $nbSous + " nom(s) de sous-commande)")
exit 0
