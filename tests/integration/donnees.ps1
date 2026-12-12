# Test de scripts\construit-donnees.ps1 : le zip de donnees d'ebony.exe a le contenu prevu, se refait a l'identique, et SUFFIT a ebony pour generer un projet qui compile
# (l'executable n'a besoin, dans son dossier d'installation, que de ce zip). Tout est ecrit dans le dossier temporaire du systeme (jamais sous le depot : les .owl extraits y seraient charges avec les notres).
# Environ 1 minute (ebony recompile son projet a chaque lancement). Usage : .\tests\integration\donnees.ps1     (code de sortie 0 si tout passe, 1 sinon). Ce fichier reste ASCII.

$depot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$script = Join-Path $depot 'scripts\construit-donnees.ps1'
$programmePowerShell = (Get-Process -Id $PID).Path
$echecs = 0
function Verifie([string]$Titre, [bool]$Condition, [string]$Detail) {
    if ($Condition) { Write-Host ("  [OK]     " + $Titre) -ForegroundColor Green }
    else { Write-Host ("  [ECHEC]  " + $Titre) -ForegroundColor Red; if ($Detail -ne '') { Write-Host ("           " + $Detail) }; $script:echecs++ }
}

$zone = Join-Path ([IO.Path]::GetTempPath()) ('ebony_donnees_' + [Guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Force $zone | Out-Null
try {
    $version = (Get-Content -LiteralPath (Join-Path $depot 'modules\core\execution\VERSION') -TotalCount 1).Trim()

    Write-Host "le zip de donnees : contenu et reproductibilite"
    $sortie1 = Join-Path $zone 'sortie1'
    $texte = (& $programmePowerShell -NoProfile -File $script -Sortie $sortie1 2>&1 | ForEach-Object { "$_" }) -join "`n"
    Verifie "construit-donnees.ps1 rend 0" ($LASTEXITCODE -eq 0) $texte
    $zip = Join-Path $sortie1 ('ebony-donnees-' + $version + '.zip')
    Verifie "le zip porte la version de VERSION dans son nom" (Test-Path -LiteralPath $zip) $texte
    $somme = if (Test-Path -LiteralPath ($zip + '.sha256')) { (Get-Content -LiteralPath ($zip + '.sha256') -TotalCount 1) } else { '' }
    Verifie "le .sha256 est au format '<somme>  <nom>' et correspond au zip" (($somme -match '^[0-9a-f]{64}  ebony-donnees-') -and ($somme.Substring(0, 64) -eq (Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash.ToLowerInvariant())) $somme
    $sortie2 = Join-Path $zone 'sortie2'
    $null = & $programmePowerShell -NoProfile -File $script -Sortie $sortie2 2>&1
    $zip2 = Join-Path $sortie2 ('ebony-donnees-' + $version + '.zip')
    Verifie "refait depuis le meme commit, le zip a les memes octets" ((Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash -eq (Get-FileHash -LiteralPath $zip2 -Algorithm SHA256).Hash) ''
    $null = & $programmePowerShell -NoProfile -File $script -Sortie (Join-Path $zone 'fixes') -NomsFixes 2>&1
    Verifie "-NomsFixes ecrit ebony-donnees.zip et son .sha256 au nom fixe" ((Test-Path -LiteralPath (Join-Path $zone 'fixes\ebony-donnees.zip')) -and ((Get-Content -LiteralPath (Join-Path $zone 'fixes\ebony-donnees.zip.sha256') -TotalCount 1) -match '  ebony-donnees\.zip$')) ''
    Verifie "-NomsFixes ecrit aussi ebony-version.txt : la version seule, que lit ebony.exe en premier" (((Get-Content -LiteralPath (Join-Path $zone 'fixes\ebony-version.txt') -TotalCount 1 -ErrorAction SilentlyContinue) -eq $version) -and (@(Get-Content -LiteralPath (Join-Path $zone 'fixes\ebony-version.txt')).Count -eq 1)) ''

    $extrait = Join-Path $zone 'installe'
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [System.IO.Compression.ZipFile]::ExtractToDirectory($zip, $extrait)
    $fichiers = @(Get-ChildItem -LiteralPath $extrait -Recurse -File | ForEach-Object { $_.FullName.Substring($extrait.Length + 1).Replace('\', '/') })
    Verifie "les entrees sont a la racine du zip (pas de dossier ebony-<version>/)" (($fichiers -contains 'LICENSE') -and ($fichiers -contains 'modules/core/execution/VERSION')) (($fichiers | Select-Object -First 3) -join ', ')
    Verifie "VERSION, le script de suppression et la licence y sont" (($fichiers -contains 'bin/ebony-supprime.ps1') -and ((Get-Content -LiteralPath (Join-Path $extrait 'modules\core\execution\VERSION') -TotalCount 1).Trim() -eq $version)) ''
    Verifie "rien d'autre : ni src, ni le lanceur, ni le code des commandes (modules/*/outils), ni .commandes" (@($fichiers | Where-Object { $_ -match '^(src/|bin/ebony(\.cmd)?$|modules/[^/]+/outils/|\.commandes/|ebony\.owl$|projet\.owl$)' }).Count -eq 0) ''
    Verifie "tout .owl est dans un dossier modules/<module>/execution" (@($fichiers | Where-Object { $_ -like '*.owl' -and $_ -notmatch '^modules/[^/]+/execution/' }).Count -eq 0) ''

    Write-Host "le zip suffit : ebony genere un projet slim qui compile, avec ce seul dossier comme installation"
    $travail = Join-Path $zone 'travail'
    New-Item -ItemType Directory -Force $travail | Out-Null
    Push-Location $depot
    $genere = (& owl ebony.owl ('-racine=' + $extrait) ('-cwd=' + $travail) new demo --kit slim 2>&1 | ForEach-Object { "$_" }) -join "`n"
    $codeNew = $LASTEXITCODE
    Pop-Location
    Verifie "ebony new demo --kit slim rend 0 avec l'installation extraite du zip" ($codeNew -eq 0) $genere
    $projet = Join-Path $travail 'demo'
    Verifie "le projet est cree avec sa bibliotheque ebony/ (copiee depuis le zip)" ((Test-Path -LiteralPath (Join-Path $projet 'projet.owl')) -and (Test-Path -LiteralPath (Join-Path $projet 'ebony\VERSION'))) $genere
    if (Test-Path -LiteralPath $projet) {
        Push-Location $projet
        $verif = (& owl --check projet.owl 2>&1 | ForEach-Object { "$_" }) -join ' '
        Pop-Location
        Verifie "owl --check du projet genere : aucune erreur ni avertissement" (($verif -match '"errors":\[\]') -and ($verif -match '"warnings":\[\]')) $verif
    }

    # Controle negatif : sans le zip (installation vide), la meme commande est refusee ; le test precedent peut donc echouer.
    $vide = Join-Path $zone 'vide'
    New-Item -ItemType Directory -Force $vide | Out-Null
    $travailVide = Join-Path $zone 'travail-vide'
    New-Item -ItemType Directory -Force $travailVide | Out-Null
    Push-Location $depot
    $refuse = (& owl ebony.owl ('-racine=' + $vide) ('-cwd=' + $travailVide) new demo --kit slim 2>&1 | ForEach-Object { "$_" }) -join "`n"
    $codeVide = $LASTEXITCODE
    Pop-Location
    Verifie "sans le zip (installation vide), ebony new est refuse : le module core est introuvable" (($codeVide -ne 0) -and ($refuse -match 'core')) $refuse
}
finally {
    Set-Location $depot
    if (Test-Path -LiteralPath $zone) { Remove-Item -LiteralPath $zone -Recurse -Force -ErrorAction SilentlyContinue }
}

if ($echecs -eq 0) { Write-Host "TOUT PASSE : le zip de donnees a le contenu prevu et suffit a ebony" -ForegroundColor Green; exit 0 }
Write-Host ("ECHEC : " + $echecs + " verification(s)") -ForegroundColor Red
exit 1
