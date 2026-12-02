# Test local du correctif des colonnes geographiques (adresse, livraison, suivi,
# point de vente). Ecrit en base : API locale uniquement, sur une base jetable.
param(
    [string]$Base = "http://127.0.0.1:8079",
    [string]$Password = "Mediliv2026"
)
$ErrorActionPreference = "Stop"
if (([uri]$Base).Host -notin @('localhost', '127.0.0.1')) { throw "Test reserve a une API locale." }
$api = "$Base/ws"
$script:echecs = 0
$tmp = Join-Path $env:TEMP ("mediliv-geo-" + [guid]::NewGuid().ToString("N") + ".json")

function Check($label, [bool]$ok, $detail = '') {
    if (-not $ok) { $script:echecs++ }
    "{0,-8} {1,-62} {2}" -f $(if ($ok) { '[OK]' } else { '[ECHEC]' }), $label, $detail
}
function Api($method, $path, $token = $null, $body = $null) {
    $a = @('-s', '-X', $method, '--max-time', '30', '-w', "`n%{http_code}")
    if ($token) { $a += @('-H', "Authorization: Bearer $token") }
    if ($null -ne $body) {
        [IO.File]::WriteAllText($tmp, ($body | ConvertTo-Json -Compress -Depth 6), (New-Object Text.UTF8Encoding $false))
        $a += @('-H', 'Content-Type: application/json', '--data-binary', "@$tmp")
    }
    $out = (& curl.exe @a "$api$path") -join "`n"
    $cut = $out.LastIndexOf("`n")
    $raw = if ($cut -gt 0) { $out.Substring(0, $cut) } else { '' }
    $data = $null
    if ($raw) { try { $data = $raw | ConvertFrom-Json } catch { $data = $null } }
    return [pscustomobject]@{ code = [int]$out.Substring($cut + 1).Trim(); json = $data; raw = $raw }
}
function Login($phone) {
    $r = Api POST '/securite/auth' $null @{ telephone = $phone; motDePasse = $Password }
    if ($r.code -ne 200) { throw "Connexion $phone impossible (HTTP $($r.code))" }
    return [pscustomobject]@{ token = ($r.json.token -replace '^Bearer ', ''); reponse = $r.json }
}
function IdDe($token) {
    $p = $token.Split('.')[1].Replace('-', '+').Replace('_', '/')
    switch ($p.Length % 4) { 2 { $p += '==' } 3 { $p += '=' } }
    return ([Text.Encoding]::UTF8.GetString([Convert]::FromBase64String($p)) | ConvertFrom-Json)
}

$client = (Login '76000001').token
$admin = (Login '76000002').token
$employe = (Login '76000003').token

"== Adresses (client)"
$modele = @{ libelle = 'Bureau'; nomDestinataire = 'Test'; telephone = '76000001'; pays = 'Burkina Faso'; ville = 'Ouagadougou'; quartier = 'Zogona'; rue = 'Rue 1'; estAdressePrincipale = $false }
$r = Api POST '/adresse-utilisateur/enregistrer' $client $modele
Check "Creation d'une adresse sans coordonnees (cas de l'application)" ($r.code -eq 200 -and $r.json.idAdresse) "HTTP $($r.code)"
$id1 = $r.json.idAdresse
$r = Api PUT '/adresse-utilisateur/modifier' $client @{ idAdresse = $id1; rue = 'Rue 2' }
Check "Modification de cette adresse" ($r.code -eq 200 -and $r.json.rue -eq 'Rue 2') "HTTP $($r.code)"
$avec = $modele.Clone(); $avec.coordonnees = 'POINT(-1.5197 12.3714)'; $avec.libelle = 'Maison GPS'
$r = Api POST '/adresse-utilisateur/enregistrer' $client $avec
Check "Creation d'une adresse avec coordonnees GPS" ($r.code -eq 200 -and $r.json.coordonnees) "HTTP $($r.code)"
$id2 = $r.json.idAdresse
$r = Api PUT '/adresse-utilisateur/modifier' $client @{ idAdresse = $id2; rue = 'Rue 3' }
Check "Modification d'une adresse qui a deja des coordonnees" ($r.code -eq 200 -and $r.json.rue -eq 'Rue 3' -and $r.json.coordonnees) "HTTP $($r.code)"
$relue = @((Api GET '/adresse-utilisateur/lister' $client).json | Where-Object { $_.idAdresse -eq $id2 })
Check "Coordonnees conservees apres modification" ($relue.Count -eq 1 -and $relue[0].coordonnees) ""
$r = Api PUT '/adresse-utilisateur/modifier' $client @{ idAdresse = $id2; coordonnees = 'pas un point' }
Check "Coordonnees invalides : refusees, rien n'est enregistre" ($r.code -ge 400) "HTTP $($r.code)"
foreach ($id in $id1, $id2) {
    $r = Api DELETE "/adresse-utilisateur/supprimer/$id" $client
    Check "Suppression de l'adresse" ($r.code -eq 200) "HTTP $($r.code)"
}

"== Commande livree a domicile, puis tournee du livreur"
$produit = @((Api GET '/produit/lister').json | Where-Object { $_.prixVente -gt 0 -and $_.estActif -ne $false })[0]
$prix = [long]$produit.prixVente
$num = 'GEO-' + (Get-Random -Minimum 100000 -Maximum 999999)
$cmd = Api POST '/commande/enregistrer' $client @{ numeroCommande = $num; sousTotal = $prix; montantReduction = 0; fraisLivraison = 1500; montantTotal = $prix + 1500; modeReception = 'LIVRAISON'; statutCommande = 'EN_ATTENTE' }
Check "Commande en livraison creee" ($cmd.code -eq 200) "HTTP $($cmd.code)"
$idCmd = $cmd.json.idCommande
$r = Api POST '/ligne-commande/enregistrer' $client @{ idCommande = $idCmd; idProduit = $produit.idProduit; quantite = 1 }
Check "Article ajoute" ($r.code -eq 200) "HTTP $($r.code)"
$r = Api POST '/paiement/enregistrer' $client @{ idCommande = $idCmd; referencePaiement = "P-$num"; modePaiement = 'PAIEMENT_LIVRAISON'; montant = $prix + 1500; statut = 'PAIEMENT_A_LA_LIVRAISON' }
Check "Paiement a la livraison enregistre" ($r.code -eq 200) "HTTP $($r.code)"
$r = Api PUT '/commande/modifier' $client @{ idCommande = $idCmd; statutCommande = 'CONFIRMEE' }
Check "Commande confirmee" ($r.code -eq 200) "HTTP $($r.code)"

$t = Api GET '/livraison/tournees' $employe
Check "Le livreur ouvre ses tournees (creation de la livraison)" ($t.code -eq 200) "HTTP $($t.code)"
$course = @($t.json | Where-Object { $_.idCommande -eq $idCmd })
Check "La nouvelle commande apparait dans les tournees" ($course.Count -eq 1) "$($course.Count) course(s)"
if ($course.Count -eq 1) {
    $idLiv = $course[0].idLivraison
    $r = Api POST "/livraison/prendre/$idLiv" $employe
    Check "Le livreur prend la course (suivi sans GPS)" ($r.code -eq 200) "HTTP $($r.code)"
    $r = Api POST "/livraison/statut/$idLiv" $employe @{ statut = 'EN_ROUTE'; latitude = 12.3714; longitude = -1.5197; commentaire = 'En route' }
    Check "Le livreur passe en route avec sa position GPS" ($r.code -eq 200) "HTTP $($r.code)"
    $r = Api POST "/livraison/statut/$idLiv" $employe @{ statut = 'LIVREE'; paiementEncaisse = $true }
    Check "Le livreur termine la livraison et encaisse" ($r.code -eq 200) "HTTP $($r.code)"
    $suivis = @((Api GET '/suivi-livraison/lister' $admin).json | Where-Object { $_.idLivraison -eq $idLiv })
    Check "Suivi enregistre (3 etapes, dont une avec position)" ($suivis.Count -eq 3 -and @($suivis | Where-Object { $_.coordonnees }).Count -eq 1) "$($suivis.Count) etape(s)"
    $etat = (Api GET "/commande/rechercher/$idCmd" $client).json.statutCommande
    Check "Le client voit sa commande livree" ($etat -eq 'LIVREE') $etat
}

"== Point de vente (administrateur)"
$pharma = @((Api GET '/pharmacie/lister').json)[0]
$r = Api POST '/point-vente/enregistrer' $admin @{ idPharmacie = $pharma.idPharmacie; nom = "Point test $num"; adresse = 'Avenue test'; estActif = $true; coordonnees = 'POINT(-1.52 12.37)' }
Check "Creation d'un point de vente avec coordonnees" ($r.code -eq 200) "HTTP $($r.code)"
$idPv = $r.json.idPointVente
$r = Api POST '/point-vente/enregistrer' $admin @{ idPharmacie = $pharma.idPharmacie; nom = "Point sans GPS $num"; adresse = 'Avenue test'; estActif = $true }
Check "Creation d'un point de vente sans coordonnees" ($r.code -eq 200) "HTTP $($r.code)"
if ($idPv) {
    $r = Api PUT '/point-vente/modifier' $admin @{ idPointVente = $idPv; adresse = 'Avenue modifiee' }
    Check "Modification d'un point de vente qui a des coordonnees" ($r.code -eq 200) "HTTP $($r.code)"
}

Remove-Item $tmp -ErrorAction SilentlyContinue
""
"== BILAN : $($script:echecs) echec(s)"
exit $script:echecs
