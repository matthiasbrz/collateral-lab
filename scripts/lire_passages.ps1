#requires -Version 5.1
<#
.SYNOPSIS
    Lit les passages quotidiens de publication.yml sur main.
.DESCRIPTION
    Le premier creneau quotidien etait le 02/12/2026 a 04:40 UTC (JOURNAL.md).
    L'API donne l'arrivee (created_at). Le creneau est le dernier 04:40 UTC
    deja passe. A partir de 24 h de retard, cette attribution est ambigue.
    La duree se mesure de run_started_at a updated_at pour un passage termine.
#>

$ErrorActionPreference = 'Stop'
$culture = [Globalization.CultureInfo]::InvariantCulture
$zoneParis = if ([Environment]::OSVersion.Platform -eq [PlatformID]::Win32NT) {
    'Romance Standard Time'
} else {
    'Europe/Paris'
}
$paris = [TimeZoneInfo]::FindSystemTimeZoneById($zoneParis)

$premierCreneauUtc = ([datetimeoffset]'2026-12-02T04:40:00Z').UtcDateTime
$formatUtc = "yyyy-MM-dd'T'HH:mm:ss'Z'"
$debut = $premierCreneauUtc.ToString($formatUtc, $culture)
$fin = [datetime]::UtcNow.ToString($formatUtc, $culture)
$api = 'https://api.github.com/repos/matthiasbrz/collateral-lab/actions/workflows/publication.yml/runs'
$url = "${api}?event=schedule&branch=main&created=$debut..$fin&per_page=100"
$entetes = @{
    Accept = 'application/vnd.github+json'
    'X-GitHub-Api-Version' = '2026-03-10'
}

$page = 1
$passages = @(
    do {
        $reponse = Invoke-RestMethod -Uri "$url&page=$page" -Headers $entetes -UserAgent 'collateral-lab'
        $reponse.workflow_runs
        $page++
    } while ($reponse.workflow_runs.Count -eq 100)
)

foreach ($passage in ($passages | Sort-Object created_at, id)) {
    $arriveeUtc = ([datetimeoffset]$passage.created_at).UtcDateTime
    $creneauUtc = $arriveeUtc.Date + $premierCreneauUtc.TimeOfDay
    if ($arriveeUtc -lt $creneauUtc) {
        $creneauUtc = $creneauUtc.AddDays(-1)
    }

    $retard = $arriveeUtc - $creneauUtc
    $delai = '{0} h {1:00}' -f $retard.Hours, $retard.Minutes
    $jour = $creneauUtc.ToString('yyyy-MM-dd', $culture)
    $arrivee = [TimeZoneInfo]::ConvertTimeFromUtc($arriveeUtc, $paris).ToString('yyyy-MM-dd HH:mm', $culture)

    $etat = if ($passage.conclusion) { $passage.conclusion } else { $passage.status }
    $duree = '-'
    if ($passage.status -eq 'completed' -and $passage.run_started_at -and $passage.updated_at) {
        $execution = [datetimeoffset]$passage.updated_at - [datetimeoffset]$passage.run_started_at
        $duree = '{0} min {1} s' -f [math]::Floor($execution.TotalMinutes), $execution.Seconds
    }

    "creneau $jour | arrive $arrivee Paris | retard $delai | $etat | $duree"
}
