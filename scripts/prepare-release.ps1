# Prepare les fichiers d'une release d'ebony, sans rien publier : ebony.exe (coeur seul, construit avec owl-build), ebony-donnees.zip, sa somme .sha256 et ebony-version.txt.
#   .\scripts\prepare-release.ps1                      depuis le commit HEAD, dans tmp\release\<version>\
#   .\scripts\prepare-release.ps1 -Sortie D:\release   autre dossier de sortie
# Les fichiers a publier sous releases/latest/download/ du depot public sont ceux que lit ebony.exe : ebony.exe, ebony-version.txt, ebony-donnees.zip et ebony-donnees.zip.sha256.
# Le zip vient de "git archive" (voir construit-donnees.ps1) ; l'executable est construit dans un dossier temporaire du systeme, depuis le commit HEAD, jamais sous le depot.
# Windows seulement. Duree : de 1 a 3 minutes. Code de sortie 0 si tout est bon, 1 sinon. Ce fichier reste ASCII.

param([string]$Sortie = '')

$ErrorActionPreference = 'Stop'
$depot = Split-Path $PSScriptRoot -Parent
function Echec([string]$Message) { Write-Host ("ECHEC : " + $Message) -ForegroundColor Red; exit 1 }
if (-not (Get-Command owl-build -ErrorAction SilentlyContinue)) { Echec "owl-build introuvable dans le PATH" }
$etat = (& git.exe -C $depot status --porcelain --untracked-files=no -- src modules projet.owl scripts bin LICENSE) -join ''
if ($etat -ne '') { Echec "des fichiers livres (src, modules, scripts, bin) sont modifies : la release se construit depuis un commit propre" }
$version = ((& git.exe -C $depot show 'HEAD:modules/core/execution/VERSION') -join '').Trim()
if ($version -notmatch '^\d+\.\d+\.\d+$') { Echec ("VERSION vaut '" + $version + "'") }
if ($Sortie -eq '') { $Sortie = Join-Path $depot ('tmp\release\' + $version) }
New-Item -ItemType Directory -Force $Sortie | Out-Null

$zone = Join-Path ([IO.Path]::GetTempPath()) ('ebony-release-' + [Guid]::NewGuid().ToString('N').Substring(0, 8))
try {
    # Un export propre du commit : ni fichier non suivi, ni dossier de travail.
    $copie = Join-Path $zone 'projet'
    New-Item -ItemType Directory -Path $copie | Out-Null
    $tar = Join-Path $zone 'sources.tar'
    & git.exe -C $depot archive --format=tar -o $tar HEAD src modules/core projet.owl scripts/genere-aiguillage.ps1 scripts/aiguillage.tpl scripts/aiguillage-sous.tpl
    if ($LASTEXITCODE -ne 0) { Echec "git archive a echoue" }
    & (Join-Path $env:SystemRoot 'System32\tar.exe') -xf $tar -C $copie
    if ($LASTEXITCODE -ne 0) { Echec "extraction des sources impossible" }
    # L'aiguillage du depot nomme les commandes des modules : il est regenere pour le coeur seul.
    $sortieAiguillage = (& (Get-Process -Id $PID).Path -NoProfile -File (Join-Path $copie 'scripts\genere-aiguillage.ps1') -Racine $copie 2>&1 | ForEach-Object { "$_" }) -join "`n"
    if ($LASTEXITCODE -ne 0) { Echec ("genere-aiguillage.ps1 a echoue : " + $sortieAiguillage) }
    Remove-Item -LiteralPath (Join-Path $copie 'scripts') -Recurse -Force

    Push-Location $copie
    $construction = (& owl-build . -o ebony 2>&1 | ForEach-Object { "$_" }) -join "`n"
    Pop-Location
    $exe = Join-Path $copie 'exe\windows-x86_64\ebony.exe'
    if (-not (Test-Path -LiteralPath $exe)) { Echec ("l'executable n'a pas ete construit : " + $construction) }
    Copy-Item -LiteralPath $exe -Destination (Join-Path $Sortie 'ebony.exe') -Force
}
finally {
    Set-Location $depot
    if (Test-Path -LiteralPath $zone) { Remove-Item -LiteralPath $zone -Recurse -Force -ErrorAction SilentlyContinue }
}

$donnees = (& (Get-Process -Id $PID).Path -NoProfile -File (Join-Path $PSScriptRoot 'construit-donnees.ps1') -CoeurSeul -NomsFixes -Sortie $Sortie 2>&1 | ForEach-Object { "$_" }) -join "`n"
if ($LASTEXITCODE -ne 0) { Echec ("construit-donnees.ps1 a echoue : " + $donnees) }

$exeFinal = Get-Item -LiteralPath (Join-Path $Sortie 'ebony.exe')
Write-Host ("Version  : " + $version)
Write-Host ("Dossier  : " + $Sortie)
Write-Host ("ebony.exe : " + [Math]::Round($exeFinal.Length / 1MB, 1) + " Mo")
foreach ($nom in @('ebony-version.txt', 'ebony-donnees.zip', 'ebony-donnees.zip.sha256')) {
    $f = Join-Path $Sortie $nom
    if (-not (Test-Path -LiteralPath $f)) { Echec ($nom + " absent du dossier de sortie") }
    Write-Host ("Pret     : " + $nom)
}
Write-Host ("Rien n'est publie. Publication : gh release create v" + $version + " <les 4 fichiers> -R ElmiraLabs/ebony --target main --title ""ebony " + $version + """ (pas --prerelease : releases/latest l'ignore).")
exit 0
