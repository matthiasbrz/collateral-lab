<#
.SYNOPSIS
    Verifie l'etat du depot collateral-lab. Ne modifie rien sans -Nettoyer.

.DESCRIPTION
    Neuf familles de controles : environnement, configuration, arborescence,
    fichiers parasites, gouvernance des donnees, qualite du code,
    chaine de production, graphe dbt, etat Git.

    Code retour 0 si tout passe, 1 sinon.

.PARAMETER Nettoyer
    Supprime les parasites detectes : __pycache__, .ruff_cache, .pytest_cache,
    src/data, bases egarees. Sans ce drapeau, ils sont seulement signales.

.PARAMETER Rapide
    Saute la reconstruction de l'entrepot et les tests de donnees.

.EXAMPLE
    .\scripts\etat_depot.ps1
    .\scripts\etat_depot.ps1 -Nettoyer
    .\scripts\etat_depot.ps1 -Rapide
#>

[CmdletBinding()]
param(
    [switch]$Nettoyer,
    [switch]$Rapide
)

$script:echecs = 0

function Section($titre)  { Write-Host "`n$titre" -ForegroundColor Cyan }
function Ok($message)     { Write-Host "  [OK    ] $message" -ForegroundColor Green }
function Alerte($message) { Write-Host "  [ALERTE] $message" -ForegroundColor Yellow }
function Echec($message)  { Write-Host "  [ECHEC ] $message" -ForegroundColor Red; $script:echecs++ }
function Detail($lignes)  { $lignes | ForEach-Object { Write-Host "           $_" -ForegroundColor DarkGray } }

# --- Ancrage : on remonte jusqu'a pyproject.toml, on ne compte pas les niveaux ---
$racine = $PSScriptRoot
while ($racine -and -not (Test-Path (Join-Path $racine 'pyproject.toml'))) {
    $racine = Split-Path -Parent $racine
}
if (-not $racine) {
    Write-Host "[ECHEC ] racine introuvable : aucun pyproject.toml depuis $PSScriptRoot" -ForegroundColor Red
    exit 1
}
Set-Location $racine
Write-Host "Depot : $racine" -ForegroundColor White


# ============================================================================
Section "1. Environnement"
# ============================================================================

if ($env:VIRTUAL_ENV) {
    Ok "environnement virtuel actif : $(Split-Path -Leaf $env:VIRTUAL_ENV)"
} else {
    Echec "aucun environnement virtuel actif - lancez .\.venv\Scripts\Activate.ps1"
}

$versionPython = (& python --version 2>&1) -join ''
if ($LASTEXITCODE -eq 0) { Ok $versionPython } else { Echec "python introuvable" }

$cheminPaquet = (& python -c "import collateral; print(collateral.__file__)" 2>&1) -join ''
if ($LASTEXITCODE -eq 0) {
    Ok "paquet importable : $cheminPaquet"
} else {
    Echec "paquet collateral non importable - lancez pip install -e .[dev]"
    Detail $cheminPaquet
}


# ============================================================================
Section "2. Configuration"
# ============================================================================

# Constantes definies deux fois : le bug qui a coute l'apres-midi du 28/08.
$fichierConfig = Join-Path $racine 'src\collateral\config.py'
if (Test-Path $fichierConfig) {
    $doublons = Select-String -Path $fichierConfig -Pattern '^([A-Z_][A-Z0-9_]*)\s*=' |
        ForEach-Object { $_.Matches[0].Groups[1].Value } |
        Group-Object | Where-Object { $_.Count -gt 1 }

    if ($doublons) {
        Echec "constantes definies plusieurs fois dans config.py (la derniere gagne)"
        Detail ($doublons | ForEach-Object { "$($_.Name) : $($_.Count) affectations" })
    } else {
        Ok "aucune constante dupliquee dans config.py"
    }
} else {
    Echec "src\collateral\config.py introuvable"
}

$racineCalculee = ((& python -c "from collateral import config; print(config.RACINE)" 2>&1) -join '').Trim()
if ($LASTEXITCODE -eq 0) {
    if ($racineCalculee.TrimEnd('\') -ieq $racine.TrimEnd('\')) {
        Ok "config.RACINE = $racineCalculee"
    } else {
        Echec "config.RACINE pointe ailleurs que la racine du depot"
        Detail @("attendu : $racine", "obtenu  : $racineCalculee")
    }
} else {
    Echec "config.RACINE illisible"
    Detail $racineCalculee
}


# ============================================================================
Section "3. Arborescence"
# ============================================================================

$attendus = @(
    'pyproject.toml', 'README.md', 'JOURNAL.md', '.gitignore',
    'src\collateral\__init__.py', 'src\collateral\config.py', 'src\collateral\journal.py',
    'src\collateral\db.py', 'src\collateral\sql.py', 'src\collateral\controle.py',
    'src\collateral\download.py', 'src\collateral\load.py', 'dagster_home\dagster.yaml'
)
$absents = @($attendus | Where-Object { -not (Test-Path (Join-Path $racine $_)) })
if ($absents) {
    Echec "$($absents.Count) fichier(s) attendu(s) absent(s)"
    Detail $absents
} else {
    Ok "$($attendus.Count) fichiers attendus presents"
}

# Ce qui est suivi a la racine doit etre attendu.
# Constat du 16/09 : collateral-lab suivi a la racine, retire le 22/09,
# sans qu'aucun motif ne l'aurait vu revenir.
$racineAutorisee = @(
    '.gitignore', '.vscode', 'JOURNAL.md', 'LICENSE', 'README.md',
    'pyproject.toml', 'constraints.txt', '.github'
    'dagster_home', 'data', 'docs', 'scripts', 'sql', 'src', 'tests', 'transform'
)
$racineSuivie = @(& git ls-files | ForEach-Object { ($_ -split '/')[0] } | Sort-Object -Unique)
$inconnus = @($racineSuivie | Where-Object { $_ -notin $racineAutorisee })
if ($inconnus.Count -eq 0) {
    Ok "$($racineSuivie.Count) entrees suivies a la racine, toutes attendues"
} else {
    Echec "$($inconnus.Count) entree(s) suivie(s) a la racine hors liste blanche"
    Detail $inconnus
}

# -Filter ne connait pas les classes de caracteres : on filtre avec une regex.
function Compter($chemin, $motif) {
    if (-not (Test-Path $chemin)) { return @() }
    return @(Get-ChildItem -Path $chemin -File | Where-Object { $_.Name -match $motif })
}

$scriptsSql = Compter (Join-Path $racine 'sql') '^\d\d_.*\.sql$'
if ($scriptsSql.Count -gt 0) { Ok "$($scriptsSql.Count) scripts d'ingestion dans sql\" }
else { Echec "aucun script sql\NN_*.sql" }

$testsUnitaires = Compter (Join-Path $racine 'tests\unitaires') '^test.*\.py$'
if ($testsUnitaires.Count -gt 0) { Ok "$($testsUnitaires.Count) fichiers de tests unitaires" }
else { Echec "aucun fichier tests\unitaires\test_*.py" }

# Le bloc "Lancer" du README doit etre identique au fichier execute par
# reproduction_clone_neuf. Constat du 26/09 : le README mentait a quatre endroits, dont
# une commande qui echouait.
$readme = @(Get-Content (Join-Path $racine 'README.md') -Encoding UTF8)
$debut = ($readme | Select-String -SimpleMatch '<!-- lancer:debut -->' | Select-Object -First 1).LineNumber
$fin = ($readme | Select-String -SimpleMatch '<!-- lancer:fin -->' | Select-Object -First 1).LineNumber
$fichier = @(Get-Content (Join-Path $racine 'scripts\lancer.txt') | ForEach-Object { $_.TrimEnd() } | Where-Object { $_ })

if (-not $debut -or -not $fin -or $fin -le $debut) {
    Echec "README : marqueurs lancer:debut / lancer:fin introuvables"
} else {
    $bloc = @($readme[$debut..($fin -2)] |
        Where-Object { $_ -notmatch '^\s*```'} |
        ForEach-Object { $_.TrimEnd() } | Where-Object { $_ })
    $ecarts = @(Compare-Object $fichier $bloc -SyncWindow 0)
    if ($ecarts.Count -eq 0) {
        Ok "bloc Lancer du README identique a scripts\lancer.txt ($($fichier.Count) commandes)"
    } else {
        Echec "bloc Lancer du README different de scripts\lancer.txt"
        Detail ($ecarts | ForEach-Object { "$($_.SideIndicator) $($_.InputObject)" })
    }
}

# Gabarits non remplis : un <...> oublie dans un document actuel, ou dans une
# ligne ajoutee au journal depuis main. Constat du 24/10 : la phrase-gabarit du
# README et la ligne du J3 publiees avec leurs chevrons. Le 25/10, git diff
# --staged affichait encore celle du README, et la relecture ne l'a pas vue
# (regle 12 : une commande, pas l'oeil).
# Le code entre accents graves est ignore : `git branch -d <nom>` reste permis.
$motifGabarit = '<(?!https?://)[\p{L}\d][^<>]*>'
$sansCode = '`[^`]*`'
$gabarits = @()
$encodageConsole = [Console]::OutputEncoding
[Console]::OutputEncoding = [Text.Encoding]::UTF8   # git ecrit en UTF-8
try {
    $chemins = @('README.md', 'docs/*.md', 'transform/*.md', 'transform/*.yml')
    $documents = @(& git -c core.quotepath=off ls-files --cached --others --exclude-standard -- $chemins |
        Where-Object { Test-Path -LiteralPath $_ })
    foreach ($document in $documents) {
        $numero = 0
        foreach ($ligne in @(Get-Content -LiteralPath $document -Encoding UTF8)) {
            $numero++
            foreach ($trouve in [regex]::Matches(($ligne -replace $sansCode, ''), $motifGabarit)) {
                $gabarits += "${document}:$numero : $($trouve.Value)"
            }
        }
    }
    # Le journal est historique : seules les lignes ajoutees depuis main sont lues.
    & git show-ref --verify --quiet "refs/remotes/origin/main"
    if ($LASTEXITCODE -eq 0) {
        $ajouts = @(& git diff --no-color origin/main -- JOURNAL.md 2>$null |
            Where-Object { $_ -match '^\+(?!\+\+)' })
        foreach ($ligne in $ajouts) {
            foreach ($trouve in [regex]::Matches(($ligne -replace $sansCode, ''), $motifGabarit)) {
                $gabarits += "JOURNAL.md, ligne ajoutee depuis main : $($trouve.Value)"
            }
        }
    }
} finally {
    [Console]::OutputEncoding = $encodageConsole
}
if ($gabarits) { Echec "$($gabarits.Count) gabarit(s) non rempli(s)" ; Detail $gabarits }
else { Ok "aucun gabarit non rempli : README, docs\, transform\, lignes ajoutees au journal" }

# ============================================================================
Section "4. Fichiers parasites"
# ============================================================================

$parasites = @()
$parasites += Get-Item (Join-Path $racine 'src\data') -ErrorAction SilentlyContinue
$parasites += Get-ChildItem -Path (Join-Path $racine 'src') -Recurse -Include '*.duckdb', '*.duckdb.wal', '*.csv', '*.csv.gz' -ErrorAction SilentlyContinue
$parasites += Get-ChildItem -Path $racine -Recurse -Directory -Filter '__pycache__' -ErrorAction SilentlyContinue
$parasites += Get-ChildItem -Path $racine -Recurse -Directory -Filter '.ruff_cache' -ErrorAction SilentlyContinue
$parasites += Get-ChildItem -Path $racine -Recurse -Directory -Filter '.pytest_cache' -ErrorAction SilentlyContinue
$parasites = @($parasites | Where-Object { $_ -and $_.FullName -notlike "*\.venv\*" })
# Bases DuckDB egarees : une seule est legitime, avec son WAL. Un WAL contient
# des ecritures validees pas encore reportees dans la base : le supprimer les
# perd, DuckDB le rejoue a la prochaine ouverture (constat du 15/10).
$baseLegitime = Join-Path $racine 'collateral.duckdb'
$legitimes = @($baseLegitime, "$baseLegitime.wal")
$parasites += Get-ChildItem -Path $racine -Recurse -Include '*.duckdb', '*.duckdb.wal' -ErrorAction SilentlyContinue |
    Where-Object { $_.FullName -notin $legitimes }

if ($parasites) {
    if ($Nettoyer) {
        $parasites | ForEach-Object { Remove-Item $_.FullName -Recurse -Force -ErrorAction SilentlyContinue }
        Ok "$($parasites.Count) parasite(s) supprime(s)"
        Detail ($parasites | ForEach-Object { $_.FullName.Replace($racine, '.') })
    } else {
        Alerte "$($parasites.Count) parasite(s) detecte(s) - relancez avec -Nettoyer"
        Detail ($parasites | ForEach-Object { $_.FullName.Replace($racine, '.') })
    }
} else {
    Ok "aucun fichier parasite"
}


# ============================================================================
Section "5. Gouvernance des donnees (regle 4)"
# ============================================================================

$suivis = @(& git ls-files | Where-Object { $_ -match '\.(csv|gz|zip|parquet|duckdb)$' })
if ($suivis) {
    Echec "DONNEES VERSIONNEES - violation de la regle 4"
    Detail $suivis
} else {
    Ok "aucune donnee versionnee"
}

$artefacts = @(& git ls-files | Where-Object { $_ -match 'egg-info|__pycache__|\.venv/' })
if ($artefacts) {
    Echec "artefacts de build suivis par Git"
    Detail (@($artefacts | Select-Object -First 5) + "correctif : git rm -r --cached le_chemin")
} else {
    # Un artefact genere suivi par Git fait echouer le rituel.
    # La vigilance a echoue trois fois : egg-info (28/08), logs/ (04/09), .user.yml (15/09).
    $motifsGeneres = @(
        '\.egg-info', '(^|/)__pycache__/', '(^|/)\.venv/',
        '(^|/)target', '(^|/)logs/', '(^|/)dbt_packages/', '\.user\.yml$',
        '\.duckdb(\.wal)?$', '(^|/)\.ruff_cache/', '(^|/)\.pytest_cache/',
        '^docs/plans/.*\.json$'
    )
    $generesSuivis = @(& git ls-files | Where-Object {
        $f = $_ ; @($motifsGeneres | Where-Object { $f -match $_ }).Count -gt 0
    })
    if ($generesSuivis.Count -eq 0) {
        Ok "aucun fichier genere suivi ($($motifsGeneres.Count) motifs examines)"
    } else {
        Echec "$($generesSuivis.Count) fichier(s) genere(s) suivi(s) par Git"
        Detail $generesSuivis
    }
}


# ============================================================================
Section "6. Qualite du code"
# ============================================================================

# pytest d'abord : il ne depend de rien et dure une seconde.
$sortiePytest = & pytest -q 2>&1
if ($LASTEXITCODE -eq 0) {
    Ok "pytest"
    Detail (@($sortiePytest) | Select-Object -Last 1)
} else {
    Echec "pytest"
    Detail $sortiePytest
}

$sortieRuff = & ruff check . 2>&1
if ($LASTEXITCODE -eq 0) { Ok "ruff check" } else { Echec "ruff check"; Detail $sortieRuff }

$sortieFormat = & ruff format --check . 2>&1
if ($LASTEXITCODE -eq 0) { Ok "ruff format --check" } else { Echec "ruff format --check"; Detail $sortieFormat }

# 26/11/2026 (PR #139) : dbt parse acceptait deux espaces devant la premiere cle d'etoile.yml, PyYAML refusait le fichier.
$fichiersYaml = @(& git -c core.quotepath=false ls-files --cached --others --exclude-standard -- '*.yml' '*.yaml')
if ($LASTEXITCODE -ne 0) {
    Echec "YAML : git ls-files a echoue"
} elseif ($fichiersYaml.Count -eq 0) {
    Echec "YAML : aucun fichier a lire"
} else {
    $lectureYaml = @'
import sys
import yaml

try:
    with open(sys.argv[1], 'rb') as fichier:
        yaml.safe_load(fichier)
except (yaml.YAMLError, OSError, UnicodeError) as erreur:
    print(erreur)
    sys.exit(1)
'@

    $nbYamlLus = 0
    foreach ($cheminYaml in $fichiersYaml) {
        $sortieYaml = @(& python -c $lectureYaml $cheminYaml 2>&1)
        $codeYaml = $LASTEXITCODE
        if ($codeYaml -ne 0) {
            Echec "YAML illisible : $cheminYaml"
            Detail $sortieYaml
            break
        }
        $nbYamlLus++
    }

    if ($nbYamlLus -eq $fichiersYaml.Count) {
        Ok "YAML : $nbYamlLus fichiers lus"
    }
}

# ============================================================================
Section "7. Chaine de production"
# ============================================================================

if ($Rapide) {
    Alerte "chaine non verifiee (-Rapide)"
} else {
    $sortieLoad = & python -m collateral.load 2>&1
    if ($LASTEXITCODE -eq 0) { Ok "collateral.load" }
    else { Echec "collateral.load"; Detail $sortieLoad }

# dbt reconstruit le mart AVANT que sa signature ne soit lue.
    # Sans cette etape, le rituel certifiait le mart de la derniere
    # execution manuelle - constate le 21/09.
    $dbt = Join-Path $racine '.venv\Scripts\dbt.exe'
    Push-Location (Join-Path $racine 'transform')
    try { $sortieDbt = & $dbt build --profiles-dir . 2>&1 ; $codeDbt = $LASTEXITCODE }
    finally { Pop-Location }
    if ($codeDbt -eq 0) { Ok "dbt build" }
    else { Echec "dbt build (code $codeDbt)" ; Detail ($sortieDbt | Select-Object -Last 15) }

# Regle 15 : un test dont la cible disparait n'echoue pas, il cesse d'exister.
    # Le graphe est compare a une valeur declaree, mise a jour dans le meme
    # commit que tout ajout ou retrait voulu.
    # dbt ordonne sa ligne "Found" selon l'ordre d'analyse : le snapshot y passe
    # avant ou apres les tests. Chaque compteur est lu par son nom (13/10).
    $ligneFound = [regex]::Match(($sortieDbt | Out-String), 'Found [^\r\n]*')
    $compte = foreach ($type in 'models?', 'snapshots?', 'data tests?') {
        $trouve = [regex]::Match($ligneFound.Value, "(\d+) $type\b")
        if ($trouve.Success) { $trouve.Groups[1].Value } else { 'absent' }
    }
    $attendu = ((Get-Content (Join-Path $racine 'docs\graphe_attendu.txt') -Raw).Trim()) -split '\s+'
    if (-not $ligneFound.Success) {
        Echec "compteur dbt introuvable dans la sortie"
    } elseif (($compte -join ' ') -eq ($attendu -join ' ')) {
        OK "graphe conforme : $($compte[0]) modeles, $($compte[1]) snapshot(s), $($compte[2]) tests"
    } else {
        Echec "graphe : $($compte -join ' / '), attendu $($attendu -join ' / ') (modeles / snapshots / tests)"
        Detail "ecart voulu : mettre a jour docs\graphe_attendu.txt dans le meme commit"
    }

    # Relations orphelines : toute relation de la base doit figurer au manifeste
    # que dbt build vient d'ecrire (17/10, constat du 10/10).
    $orphelines = @(& python -m collateral.orphelines 2>&1)
    if ($LASTEXITCODE -eq 0) { Ok "aucune relation orpheline" }
    else { Echec "relations hors manifeste, ou controle illisible" ; Detail $orphelines }

    # Signature : preuve mecanique de non-regression (regle 9).
    # Une seule definition, collateral.controle.signature() (constat S8 n. 2, 15/10).
    $signatureObtenue = ((& python -m collateral.controle --signature 2>&1) -join '').Trim()
    $fichierSignature = Join-Path $racine 'docs\signature_attendue.txt'

    if ($LASTEXITCODE -ne 0) {
        Echec "signature illisible"
        Detail $signatureObtenue
    } elseif (-not (Test-Path $fichierSignature)) {
        Alerte "docs\signature_attendue.txt absent - signature actuelle : $signatureObtenue"
        Detail @("pour l'ancrer : Set-Content docs\signature_attendue.txt -Value '$signatureObtenue'")
    } else {
        $signatureAttendue = (Get-Content $fichierSignature -Raw).Trim()
        if ($signatureObtenue -eq $signatureAttendue) {
            Ok "signature inchangee : $signatureAttendue"
        } else {
            Echec "SIGNATURE MODIFIEE"
            Detail @(
                "attendue : $signatureAttendue",
                "obtenue  : $signatureObtenue",
                "si le changement est voulu, mettez a jour docs\signature_attendue.txt",
                "dans le meme commit que la modification qui le provoque."
            )
        }
    }
}

# ============================================================================
Section "8. Graphe dbt"
# ============================================================================

$dossierModeles = Join-Path $racine 'transform\models'
$modeles = @(Get-ChildItem -Path $dossierModeles -Recurse -Filter '*.sql' -ErrorAction SilentlyContinue)

if ($modeles.Count -eq 0) {
    Echec "aucun modele sous transform\models - le controle n'a rien examine"
} else {
    # Toute table du projet citee sans ref() ni source() est une arete manquante.
    $motifEnDur =   '(FROM|JOIN)\s+(\w+\.)?(raw_|stg_|int_|fct_|agg_|dim_|mart_|ref_)'
    $enDur = @($modeles | Select-String -Pattern $motifEnDur)

    if ($enDur) {
        Echec "$($enDur.Count) reference(s) en dur dans les modeles dbt"
        Detail ($enDur | ForEach-Object { "$($_.Filename):$($_.LineNumber)  $($_.Line.Trim())" })
    } else {
        Ok "$($modeles.Count) modeles examines, aucune reference en dur"
    }
}

# Aucune fonction dependante du moment ou du hasard dans un modele.
# Constat du 11/09 : current_date rendait ref_seuils_prix_m2 non deterministe,
# corrige le 18/09 sans controle. Les commentaires sont exclus : ils peuvent
# legitimement citer ces fonctions.
$motifInstable = '\b(current_date|current_time|current_timestamp|current_localtime|current_localtimestamp|localtime|localtimestamp|now|today|get_current_time|get_current_timestamp|transaction_timestamp|random|setseed|uuid|gen_random_uuid|run_started_at|invocation_id)\b'
$instables = @()
foreach ($f in Get-ChildItem (Join-Path $racine 'transform\models') -Recurse -Filter  '*.sql') {
    $n = 0
    foreach  ($ligne in Get-Content $f.FullName) {
        $n++
        $code = ($ligne -replace '\{#.*?#\}', '') -replace '--.*$', ''
        if ($code -match $motifInstable) { $instables += "$($f.Name):$n $($ligne.Trim())" }
    }
}
if ($instables.Count -eq 0) { Ok "aucune fonction instable dans les modeles" }
else { Echec "$($instables.Count) fonction(s) instable(s) dans les modeles" ; Detail $instables }

# ============================================================================
Section "9. Etat Git"
# ============================================================================

$branche = ((& git rev-parse --abbrev-ref HEAD 2>&1) -join '').Trim()
Ok "branche : $branche"

$modifications = @(& git status --porcelain)
if ($modifications) {
    Alerte "$($modifications.Count) modification(s) non commitee(s)"
    Detail (@($modifications) | Select-Object -First 10)
} else {
    Ok "arbre de travail propre"
}

# On evite la notation @{u} : PowerShell y voit un debut de table de hachage.
& git show-ref --verify --quiet "refs/remotes/origin/$branche"
if ($LASTEXITCODE -eq 0) {
    $aPousser = ((& git rev-list --count "origin/$branche..HEAD") -join '').Trim()
    if ([int]$aPousser -gt 0) { Alerte "$aPousser commit(s) non pousse(s) - git push" }
    else { Ok "rien a pousser" }
} else {
    Alerte "branche sans suivi distant - git push -u origin $branche"
}

if ($branche -ne 'main') {
    & git show-ref --verify --quiet "refs/remotes/origin/main"
    if ($LASTEXITCODE -eq 0) {
        $avance = ((& git rev-list --count "origin/main..HEAD") -join '').Trim()
        if ([int]$avance -gt 0) { Alerte "$avance commit(s) d'avance sur main - fusion en attente" }
        else { Ok "aucune avance sur main" }
    }
}

$locales = @(& git for-each-ref --format='%(refname:short)' refs/heads/ |
    where-Object { $_ -notin @('main', $branche) })
$enAvance = @() ; $fusionnees = @()
foreach ($b in $locales) {
    $n = [int]((& git rev-list --count "main..$b") -join '').Trim()
    if ($n -gt 0) { $enAvance += "$b : $n commit(s) non fusionne(s)" } else { $fusionnees += $b }
}
if ($enAvance) { Alerte "$($enAvance.Count) branche(s) non fusionnee(s)" ; Detail $enAvance }
else { Ok "aucune branche locale en avance sur main" }
if ($fusionnees) { Alerte "$($fusionnees.Count) branche(s) fusionnee(s) : git branch -d <nom>" ; Detail $fusionnees }

# ============================================================================
Write-Host ""
if ($script:echecs -eq 0) {
    Write-Host "VERDICT : depot conforme." -ForegroundColor Green
    exit 0
} else {
    Write-Host "VERDICT : $($script:echecs) controle(s) en echec." -ForegroundColor Red
    exit 1
}