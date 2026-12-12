# Fabrique le zip de DONNEES d'ebony.exe : ce qu'ebony lit dans son dossier d'installation en plus de l'executable, et sa somme SHA-256.
#   .\scripts\construit-donnees.ps1                       zip du commit HEAD, dans tmp\archives\
#   .\scripts\construit-donnees.ps1 -Ref v0.2.0           zip d'un tag ou d'un commit
#   .\scripts\construit-donnees.ps1 -Sortie D:\depot\out  autre dossier de sortie (cree s'il n'existe pas)
#   .\scripts\construit-donnees.ps1 -NomsFixes            ecrit aussi ebony-donnees.zip, son .sha256 et ebony-version.txt (les noms que lit ebony.exe sous releases/latest/download/ du depot public ElmiraLabs/ebony)
#   .\scripts\construit-donnees.ps1 -CoeurSeul           ne garde que la bibliotheque du coeur (celle de l'instantane public)
#
# Contenu (mesure : a l'execution ebony ne lit que modules/<module>/execution/** dans son dossier d'installation ; les .tpl n'existent pas et modules/core/outils/modeles ne contient que des README) :
#   modules/<module>/execution/**   la bibliotheque d'execution de chaque module (dont modules/core/execution/VERSION et les manifestes modules/<module>/execution/modules/*.json)
#   bin/ebony-supprime.ps1          la suppression bornee des versions installees
#   LICENSE                         la licence MIT, qui doit accompagner toute copie
# Les entrees sont a la RACINE du zip (pas de dossier ebony-<version>/) : l'installateur extrait dans <programmes>\ebony\<version>\ a cote de ebony.exe.
# Le zip est fait avec "git archive" A PARTIR D'UN COMMIT : il ne contient jamais un fichier non suivi, et refait depuis le meme commit il donne les memes octets.
# Sortie : ebony-donnees-<version>.zip et son .sha256 (une ligne "<somme>  <nom>", lisible par sha256sum). Code de sortie 0 si tout est bon, 1 sinon. Ce fichier reste ASCII.

param(
    [string]$Ref = 'HEAD',
    [string]$Sortie = '',
    [switch]$NomsFixes,
    [switch]$CoeurSeul
)

$ErrorActionPreference = 'Stop'
$depot = Split-Path $PSScriptRoot -Parent
if ($Sortie -eq '') { $Sortie = Join-Path $depot 'tmp\archives' }
$utf8 = New-Object System.Text.UTF8Encoding($false)

function Echec([string]$Message) { Write-Host ("ECHEC : " + $Message) -ForegroundColor Red; exit 1 }
# Nom ExecuteGit et "git.exe" : une fonction nommee "Git" s'appellerait elle-meme (PowerShell ignore la casse, mesure dans construit-archive.ps1).
function ExecuteGit([string[]]$Arguments) {
    $ancien = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    $sortie = & git.exe -C $depot @Arguments 2>&1 | ForEach-Object { "$_" }
    $code = $LASTEXITCODE
    $ErrorActionPreference = $ancien
    if ($code -ne 0) { Echec ("git " + ($Arguments -join ' ') + " : " + ($sortie -join ' ')) }
    return $sortie
}

$commit = (ExecuteGit @('rev-parse', '--verify', ($Ref + '^{commit}')) | Select-Object -First 1).Trim()
$version = ((ExecuteGit @('show', ($commit + ':modules/core/execution/VERSION'))) -join '').Trim()
if ($version -notmatch '^\d+\.\d+\.\d+$') { Echec ("modules/core/execution/VERSION vaut '" + $version + "' dans " + $commit.Substring(0, 8) + " : attendu majeur.mineur.correctif") }

# Les dossiers d'execution : un par module qui en a un dans CE commit.
$modules = @(ExecuteGit @('ls-tree', '--name-only', $commit, 'modules/') | Where-Object { $_ -match '^modules/[^/]+$' })
$chemins = @()
foreach ($module in $modules) {
    $execution = @(ExecuteGit @('ls-tree', '-d', '--name-only', $commit, ($module + '/execution')))
    if ($execution.Count -gt 0) { $chemins += ($module + '/execution') }
}
if ($chemins -notcontains 'modules/core/execution') { Echec "modules/core/execution est absent du commit : pas de bibliotheque d'ebony" }
if ($CoeurSeul) { $chemins = @($chemins | Where-Object { $_ -eq 'modules/core/execution' }) }
$fichiers = @('LICENSE', 'bin/ebony-supprime.ps1')
foreach ($f in $fichiers) { if (@(ExecuteGit @('ls-tree', '--name-only', $commit, $f)).Count -eq 0) { Echec ($f + " est absent du commit") } }
$tout = @($chemins) + @($fichiers)

$nom = 'ebony-donnees-' + $version
New-Item -ItemType Directory -Force $Sortie | Out-Null
$zip = Join-Path $Sortie ($nom + '.zip')
$fichierSomme = $zip + '.sha256'
foreach ($ancien in @($zip, $fichierSomme)) { if (Test-Path -LiteralPath $ancien) { Remove-Item -LiteralPath $ancien -Force } }
$null = ExecuteGit (@('archive', '--format=zip', '-o', $zip, $commit, '--') + $tout)

# Controle du contenu : uniquement ce qui est prevu, la version, les deux scripts PowerShell, aucun .owl hors des dossiers d'execution.
Add-Type -AssemblyName System.IO.Compression.FileSystem
$archive = [System.IO.Compression.ZipFile]::OpenRead($zip)
try {
    $entrees = @($archive.Entries | Where-Object { $_.Name -ne '' } | ForEach-Object { $_.FullName })
    $permis = '^(modules/[^/]+/execution/|bin/ebony-supprime\.ps1$|LICENSE$)'
    $hors = @($entrees | Where-Object { $_ -notmatch $permis })
    if ($hors.Count -gt 0) { Echec ("entrees hors du contenu prevu : " + (($hors | Select-Object -First 3) -join ', ')) }
    foreach ($attendu in @('modules/core/execution/VERSION', 'bin/ebony-supprime.ps1', 'LICENSE')) { if ($entrees -notcontains $attendu) { Echec ($attendu + " absent du zip") } }
    $entreeVersion = $archive.GetEntry('modules/core/execution/VERSION')
    $lecteur = New-Object System.IO.StreamReader($entreeVersion.Open()); $versionDansZip = $lecteur.ReadToEnd().Trim(); $lecteur.Dispose()
    if ($versionDansZip -ne $version) { Echec ("VERSION du zip vaut " + $versionDansZip + " au lieu de " + $version) }
} finally { $archive.Dispose() }

$somme = (Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash.ToLowerInvariant()
[IO.File]::WriteAllText($fichierSomme, ($somme + '  ' + $nom + '.zip' + "`n"), $utf8)
$fichiersFixes = @()
if ($NomsFixes) {
    $zipFixe = Join-Path $Sortie 'ebony-donnees.zip'
    Copy-Item -LiteralPath $zip -Destination $zipFixe -Force
    [IO.File]::WriteAllText(($zipFixe + '.sha256'), ($somme + '  ebony-donnees.zip' + "`n"), $utf8)
    # ebony-version.txt : la version, que ebony.exe lit en premier pour nommer le zip et le dossier d'installation (les trois fichiers sont publies sous des noms fixes).
    $versionFixe = Join-Path $Sortie 'ebony-version.txt'
    [IO.File]::WriteAllText($versionFixe, ($version + "`n"), $utf8)
    $fichiersFixes = @($zipFixe, ($zipFixe + '.sha256'), $versionFixe)
}

Write-Host ("Zip      : " + $zip)
Write-Host ("Version  : " + $version + "  (commit " + $commit.Substring(0, 12) + ")")
Write-Host ("Contenu  : " + $entrees.Count + " fichiers (" + ($tout -join ', ') + ")")
Write-Host ("Taille   : " + (Get-Item -LiteralPath $zip).Length + " octets")
Write-Host ("SHA-256  : " + $somme)
foreach ($fichierFixe in $fichiersFixes) { Write-Host ("Nom fixe : " + $fichierFixe) }
exit 0
