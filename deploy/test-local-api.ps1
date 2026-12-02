# Demarre ou arrete une API locale de test sur une copie jetable de la base de
# developpement. Ne touche ni a la base "mediliv" locale ni a la production.
param(
    [ValidateSet('start', 'stop')][string]$Action = 'start',
    [int]$Port = 8079,
    [string]$Scratch = 'mediliv_sectest'
)
$ErrorActionPreference = "Stop"
$racine = Split-Path $PSScriptRoot -Parent
$dossier = Join-Path $racine 'backend\build\sec-test'
$war = Join-Path $racine 'backend\build\libs\abproject-0.0.1-SNAPSHOT.war'
$psql = 'C:\Program Files\PostgreSQL\15\bin\psql.exe'
$java = 'C:\Program Files\Java\jdk-17\bin\java.exe'
if ($Scratch -notmatch '^mediliv_[a-z0-9]*test[a-z0-9]*$') { throw "Nom de base jetable inattendu : $Scratch" }

function Sql($commande) {
    # Les avis de psql (NOTICE) arrivent sur la sortie d'erreur : ils ne doivent pas interrompre le script.
    $ErrorActionPreference = 'Continue'
    $env:PGPASSWORD = 'mediliv'
    $env:PGOPTIONS = '--client-min-messages=warning'
    try { & $psql -h localhost -U mediliv -d postgres -w -Atc $commande 2>&1 | Out-String }
    finally { Remove-Item Env:PGPASSWORD; Remove-Item Env:PGOPTIONS }
}
function Arreter {
    Get-CimInstance Win32_Process -Filter "Name like 'java%'" |
        Where-Object { $_.CommandLine -like "*abproject*" -and $_.CommandLine -like "*sec-test*" } |
        ForEach-Object { Stop-Process -Id $_.ProcessId -Force; "API locale arretee (PID $($_.ProcessId))" }
}

if ($Action -eq 'stop') {
    Arreter
    Start-Sleep -Seconds 3
    (Sql "drop database if exists $Scratch").Trim()
    if (Test-Path $dossier) { Remove-Item -Recurse -Force $dossier }
    "bases locales : " + (Sql "select string_agg(datname, ', ' order by datname) from pg_database where datname like 'mediliv%'").Trim()
    return
}

Arreter
New-Item -ItemType Directory -Force $dossier | Out-Null
(Sql "drop database if exists $Scratch").Trim()
(Sql "create database $Scratch template mediliv").Trim()

$octets = New-Object byte[] 48
[Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($octets)
$variables = @{
    APPLICATION_SECURITY_JWT_SECRET_KEY = [Convert]::ToBase64String($octets)
    SPRING_DATASOURCE_URL               = "jdbc:postgresql://localhost:5432/$Scratch"
    SERVER_PORT                         = "$Port"
    SERVER_ADDRESS                      = '127.0.0.1'
    PHOTO_WINDOWS_BASE_PATH             = ($dossier -replace '\\', '/') + '/fichiers'
    # Prestataire de paiement factice : aucune cle reelle, aucun appel sortant possible.
    YENGAPAY_BASE_URL                   = 'http://127.0.0.1:9'
    YENGAPAY_API_KEY                    = 'cle-factice-de-test'
    YENGAPAY_PROJECT_ID                 = 'projet-factice'
    YENGAPAY_GROUP_ID                   = 'groupe-factice'
    YENGAPAY_WEBHOOK_SECRET             = 'secret-de-test-local'
}
foreach ($k in $variables.Keys) { Set-Item "Env:$k" $variables[$k] }
try {
    # Dossier de travail sans yengapay-local.properties : aucune cle reelle n'est chargee.
    $p = Start-Process -FilePath $java -ArgumentList '-Dsec-test=1', '-jar', "`"$war`"" -WorkingDirectory $dossier `
        -RedirectStandardOutput (Join-Path $dossier 'api-local.log') -RedirectStandardError (Join-Path $dossier 'api-local.err') `
        -WindowStyle Hidden -PassThru
} finally {
    foreach ($k in $variables.Keys) { Remove-Item "Env:$k" -ErrorAction SilentlyContinue }
}
"API locale lancee (PID $($p.Id)), base $Scratch"
for ($i = 0; $i -lt 60; $i++) {
    Start-Sleep -Seconds 3
    $code = & curl.exe -s -o NUL -w "%{http_code}" --max-time 3 "http://127.0.0.1:$Port/ws/produit/lister"
    if ($code -eq '200') { "API locale disponible apres environ $(($i + 1) * 3) s"; return }
    if ($p.HasExited) { break }
}
"ECHEC : l'API locale ne repond pas"
Get-Content (Join-Path $dossier 'api-local.log') -Tail 15 -ErrorAction SilentlyContinue
exit 1
