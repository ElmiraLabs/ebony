# Mesure : ebony.exe, l'executable d'ebony construit avec owl-build, contre le lanceur actuel (bin\ebony.cmd + owl sur un point d'entree reduit).
#
# Pourquoi : owl-build produit un binaire autonome (ni owl dans le PATH, ni lanceur), mais mesure sur 1.9.0 puis 1.10.0 il semble recompiler le projet entier a chaque lancement : le temps de demarrage suit la taille du projet.
# Ce script rend la mesure reproductible, pour la redonner a l'equipe d'OWL a chaque version et voir le jour ou le defaut est corrige.
#
# Le script copie src\ et modules\ dans un dossier temporaire du systeme (jamais sous le depot), y ecrit un projet.owl dont le bloc Projet appelle EbPrincipalExecute() (un exe n'execute que ce bloc, pas le code du sommet d'un script),
# lance owl-build, puis chronometre le meme appel (par defaut "doctor") N fois : en executable, puis avec owl --check sur la meme copie, puis avec le lanceur actuel si -AvecLanceur.
# Il ne modifie rien dans le depot. INFORMATIF : code 0 meme si l'executable est lent ; code 1 seulement si la copie ne se construit pas ou si l'executable ne repond pas.
# Une duree ne se compare qu'a une autre mesuree dans les memes conditions : le script avertit quand la machine n'est pas au repos.
#
# Usage : .\scripts\mesure-exe.ps1 [-Commande doctor] [-Repetitions 2] [-CoeurSeul] [-AvecLanceur]      Windows seulement. Duree : de 2 a 4 minutes (la premiere construction d'owl-build prepare un cache d'environ 200 s).
# -CoeurSeul : ne copie que modules\core (le contenu de l'instantane public). Ce fichier reste ASCII.

param(
    [string]$Commande = 'doctor',
    [int]$Repetitions = 2,
    [switch]$CoeurSeul,
    [switch]$AvecLanceur
)

$ErrorActionPreference = 'Stop'
$racine = Split-Path $PSScriptRoot -Parent
if ($Repetitions -lt 1) { Write-Host "ECHEC : -Repetitions doit etre au moins 1" -ForegroundColor Red; exit 1 }
if (-not (Get-Command owl-build -ErrorAction SilentlyContinue)) { Write-Host "ECHEC : owl-build introuvable dans le PATH" -ForegroundColor Red; exit 1 }

$charges = @()
foreach ($i in 1..2) { $charges += [double](Get-CimInstance Win32_Processor | Measure-Object -Property LoadPercentage -Average).Average; if ($i -eq 1) { Start-Sleep -Seconds 4 } }
$chargeMoyenne = [Math]::Round(($charges | Measure-Object -Average).Average, 0)
if ($chargeMoyenne -gt 25) { Write-Host ("ATTENTION : processeur occupe a " + $chargeMoyenne + " % : les durees ci-dessous ne sont pas comparables a une mesure faite machine au repos.") -ForegroundColor Yellow }

function Duree([scriptblock]$Action) {
    $chrono = [Diagnostics.Stopwatch]::StartNew()
    $sortie = & $Action 2>&1 | Out-String
    $chrono.Stop()
    return [pscustomobject]@{ Secondes = [Math]::Round($chrono.Elapsed.TotalSeconds, 1); Code = $LASTEXITCODE; Sortie = $sortie }
}

$versionOwl = (& owl --version 2>&1 | ForEach-Object { "$_" }) -join ' '
$zone = Join-Path ([IO.Path]::GetTempPath()) ('ebony-exe-' + [Guid]::NewGuid().ToString('N').Substring(0, 8))
$copie = Join-Path $zone 'projet'
New-Item -ItemType Directory -Path $copie | Out-Null
$echec = $false

try {
    Copy-Item -LiteralPath (Join-Path $racine 'src') -Destination (Join-Path $copie 'src') -Recurse
    if ($CoeurSeul) {
        New-Item -ItemType Directory -Path (Join-Path $copie 'modules') | Out-Null
        Copy-Item -LiteralPath (Join-Path $racine 'modules\core') -Destination (Join-Path $copie 'modules\core') -Recurse
        # L'aiguillage du depot nomme les commandes des modules : sans eux, il est regenere pour le coeur seul (comme le fait publie-instantane.ps1).
        $scriptsCopie = Join-Path $copie 'scripts'
        New-Item -ItemType Directory -Path $scriptsCopie | Out-Null
        Copy-Item -LiteralPath (Join-Path $racine 'scripts\genere-aiguillage.ps1') -Destination $scriptsCopie
        Copy-Item -LiteralPath (Join-Path $racine 'scripts\aiguillage.tpl') -Destination $scriptsCopie
        Copy-Item -LiteralPath (Join-Path $racine 'scripts\aiguillage-sous.tpl') -Destination $scriptsCopie
        $sortieAiguillage = (& (Get-Process -Id $PID).Path -NoProfile -File (Join-Path $scriptsCopie 'genere-aiguillage.ps1') -Racine $copie 2>&1 | ForEach-Object { "$_" }) -join "`n"
        if ($LASTEXITCODE -ne 0) { throw ("genere-aiguillage.ps1 a echoue : " + $sortieAiguillage) }
        Remove-Item -LiteralPath $scriptsCopie -Recurse -Force
    } else {
        Copy-Item -LiteralPath (Join-Path $racine 'modules') -Destination (Join-Path $copie 'modules') -Recurse
    }
    $utf8 = New-Object Text.UTF8Encoding($false)
    # Le projet.owl du depot porte lui-meme l'appel d'EbPrincipalExecute() (garde : la bibliotheque doit etre a cote de l'executable) : il est copie tel quel.
    Copy-Item -LiteralPath (Join-Path $racine 'projet.owl') -Destination (Join-Path $copie 'projet.owl')
    $nbFichiers = @(Get-ChildItem -LiteralPath $copie -Recurse -Filter '*.owl' -File).Count

    Push-Location $copie
    $construction = Duree { owl-build . -o ebony }
    Pop-Location
    $exe = Join-Path $copie 'exe\windows-x86_64\ebony.exe'
    if (-not (Test-Path -LiteralPath $exe)) { Write-Host ("ECHEC : l'executable n'a pas ete construit : " + $construction.Sortie) -ForegroundColor Red; exit 1 }
    $taille = [Math]::Round((Get-Item -LiteralPath $exe).Length / 1MB, 1)

    # Comme apres une installation : modules\core (dont execution\VERSION, que teste la garde de projet.owl) est a cote de l'executable. Aucun argument -racine= ni -cwd= (fRepExe() et fRepEnCours() suffisent).
    $dossierModules = Join-Path (Split-Path $exe -Parent) 'modules'
    New-Item -ItemType Directory -Path $dossierModules -Force | Out-Null
    Copy-Item -LiteralPath (Join-Path $racine 'modules\core') -Destination (Join-Path $dossierModules 'core') -Recurse
    $arguments = @($Commande)
    $lignes = @()
    Push-Location $copie
    foreach ($i in 1..$Repetitions) {
        $m = Duree { & $exe @arguments }
        if ($m.Code -ne 0 -and $m.Code -ne 1) { Write-Host ("ECHEC : l'executable rend le code " + $m.Code + " : " + $m.Sortie) -ForegroundColor Red; $echec = $true }
        if ($m.Sortie.Trim() -eq '') { Write-Host "ECHEC : l'executable n'ecrit rien (le point d'entree n'est pas dans le bloc Projet ?)" -ForegroundColor Red; $echec = $true }
        $lignes += [pscustomobject]@{ Chemin = ('ebony.exe ' + $Commande); Secondes = $m.Secondes }
    }
    $verification = Duree { owl --check projet.owl }
    $lignes += [pscustomobject]@{ Chemin = 'owl --check projet.owl (meme copie)'; Secondes = $verification.Secondes }
    Pop-Location

    if ($AvecLanceur) {
        $lanceur = Join-Path $racine 'bin\ebony.cmd'
        Push-Location $zone
        foreach ($i in 1..$Repetitions) {
            $m = Duree { & $lanceur $Commande }
            $lignes += [pscustomobject]@{ Chemin = ('bin\ebony.cmd ' + $Commande + ' (point d''entree reduit)'); Secondes = $m.Secondes }
        }
        Pop-Location
    }

    Write-Host ""
    Write-Host ("OWL : " + $versionOwl + " ; charge du processeur : " + $chargeMoyenne + " % ; fichiers .owl : " + $nbFichiers + $(if ($CoeurSeul) { ' (coeur seul)' } else { '' }))
    Write-Host ("Construction d'ebony.exe : " + $construction.Secondes + " s ; taille : " + $taille + " Mo")
    $lignes | Format-Table -AutoSize | Out-String | Write-Host
    Write-Host "INFORMATIF : si ebony.exe met a peu pres le temps d'owl --check, l'executable recompile le projet a chaque lancement."
}
finally {
    Set-Location $racine
    if (Test-Path -LiteralPath $zone) { Remove-Item -LiteralPath $zone -Recurse -Force -ErrorAction SilentlyContinue }
}
if ($echec) { exit 1 }
exit 0
