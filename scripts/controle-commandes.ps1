# Controle : les deux aiguillages (EbAiguillage.owl et EbAiguillageSous.owl) sont a jour avec les commandes et sous-commandes declarees par les modules, et le lanceur Linux est bien un script sh en LF.
#
# Il verifie, sans lancer owl :
#   1. src\commandes\EbAiguillage.owl et src\commandes\EbAiguillageSous.owl sont identiques a ce que genere scripts\genere-aiguillage.ps1 d'apres modules\*\outils\commandes.json ;
#   2. bin\ebony (lanceur Linux, script sh) existe et ne contient aucun retour chariot (CR).
# Les lanceurs ne portent plus de liste de commandes (un seul point d'entree, ebony.owl).
#
# Usage : .\scripts\controle-commandes.ps1 [-Racine <dossier>]       code de sortie 0 si tout est d'accord, 1 sinon. Ce fichier reste ASCII.

param([string]$Racine = '')

if ($Racine -eq '') { $Racine = Split-Path $PSScriptRoot -Parent }
$Racine = (Resolve-Path -LiteralPath $Racine).Path.TrimEnd('\')

$problemes = @()

# 1. L'aiguillage est a jour avec les commandes.json des modules.
$scriptGeneration = Join-Path $PSScriptRoot 'genere-aiguillage.ps1'
& $scriptGeneration -Racine $Racine -Verifie *> $null
if ($LASTEXITCODE -ne 0) { $problemes += "src\commandes\EbAiguillage.owl ou EbAiguillageSous.owl n'est pas a jour avec les modules\*\outils\commandes.json (relancer scripts\genere-aiguillage.ps1)" }

# 2. Le lanceur Linux.
$cheminLanceurLinux = Join-Path $Racine 'bin\ebony'
if (-not (Test-Path -LiteralPath $cheminLanceurLinux)) { $problemes += "bin\ebony (lanceur Linux) est introuvable" }
elseif ([IO.File]::ReadAllText($cheminLanceurLinux, [Text.Encoding]::UTF8).Contains("`r")) { $problemes += "bin\ebony contient des retours chariot (CR) : un script sh doit etre en LF" }

if ($problemes.Count -eq 0) {
    Write-Host "OK : les aiguillages sont a jour avec les modules, le lanceur Linux est en LF"
    exit 0
}
foreach ($probleme in $problemes) { Write-Host ("ECHEC : " + $probleme) -ForegroundColor Red }
exit 1
