#requires -Version 5.1
<#
.SYNOPSIS
    Additionne les durees de la semaine demandee ou de la derniere du journal.
.DESCRIPTION
    Fiable depuis la S17. L'ancien format de la S16 donne 234 min au lieu de 248.
    Seule la ligne "fait :" de chaque jour est lue. Si la duree finale manque,
    les minutes connues sont conservees et le total est marque partiel.
#>
param(
    [int]$Semaine,
    [string]$Journal = (Join-Path (Split-Path -Parent $PSScriptRoot) 'JOURNAL.md')
)

$ErrorActionPreference = 'Stop'
$texte = Get-Content -LiteralPath $Journal -Raw -Encoding UTF8

# Couper avant chaque titre de niveau 2 pour ne jamais emprunter le fait du jour suivant.
$entrees = @(
    foreach ($bloc in ($texte -split '(?m)(?=^## )')) {
        if ($bloc -match '^## (\d{4}-\d{2}-\d{2}) - S(\d+)-J(\d+)\b') {
            [pscustomobject]@{
                Date    = $Matches[1]
                Semaine = [int]$Matches[2]
                Jour    = $Matches[3]
                Fait    = [regex]::Match($bloc, '(?m)^fait :[^\r\n]*').Value
            }
        }
    }
)
if ($entrees.Count -eq 0) { throw "Aucune entree de journal dans $Journal" }
if (-not $PSBoundParameters.ContainsKey('Semaine')) {
    $Semaine = $entrees[-1].Semaine
}
$jours = @($entrees | Where-Object { $_.Semaine -eq $Semaine })
if ($jours.Count -eq 0) { throw "Semaine S$Semaine absente de $Journal" }

$motif = 'fusion du J\d : (?<min>\d+) min|' +
         'corrections du J\d : PR n.{1,3}\d+, (?<min>\d+) min|' +
         'hors d.{1,3}p.{1,3}t, (?<min>\d+) min|' +
         '(?<finale>; (?<min>\d+) min\.\s*$)'

$total = 0
$partiel = $false
foreach ($jour in $jours) {
    $termes = @()
    $somme = 0
    $finaleLue = $false
    foreach ($prise in [regex]::Matches($jour.Fait, $motif)) {
        $minutes = [int]$prise.Groups['min'].Value
        $termes += $minutes
        $somme += $minutes
        if ($prise.Groups['finale'].Success) { $finaleLue = $true }
    }
    $total += $somme
    $debut = "S$Semaine-J$($jour.Jour) | $($jour.Date)"
    if ($finaleLue) {
        "$debut | $($termes -join ' + ') = $somme min"
    } else {
        $partiel = $true
        $termes += '?'
        "$debut | $($termes -join ' + ') min | ATTENTION : duree finale illisible"
    }
}

$unite = if ($jours.Count -eq 1) { 'jour' } else { 'jours' }
$heures = [math]::Floor($total / 60)
$reste = '{0:00}' -f ($total % 60)
$bilan = "S$Semaine | $($jours.Count) $unite | $total min | $heures h $reste"
if ($partiel) { $bilan += ' | TOTAL PARTIEL' }
$bilan
