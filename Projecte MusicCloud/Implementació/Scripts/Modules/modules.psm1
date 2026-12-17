
function registrar-log {
    param(
        [parameter(mandatory=$true)]
        [string]$nivell,
        [parameter(mandatory=$true)]
        [string]$missatge,
        [parameter(mandatory=$true)]
        [string]$logs,
        [parameter(mandatory=$true)]
        [string]$nom
    )
    $data = get-date -format "yyyy-MM-dd HH:mm:ss"

    switch ($nivell) {
        "INFO" { Write-Information "$data [INFO] $missatge" 6>> "$logs\$nom.log" }
        "WARN" { Write-Warning "$data [WARN] $missatge" 3>> "$logs\$nom.warn" }
        "ERR" { (Write-Error "$data [ERR] $missatge" 2>&1).ToString() >> "$logs\$nom.err" }
    }
}

#Prova la ruta dels logs si no existeix la cre
function provar-ruta-logs {
    param(
        [parameter(mandatory=$true)]
        [string]$logs,
        [parameter(mandatory=$true)]
        [string]$nom
    )
    if (-not (Test-Path $logs)) {
        try {
            New-Item -ItemType Directory -Path $logs -ErrorAction Stop | Out-Null
        }
        catch {
            exit
        }
    }
    if (-not (Test-Path "$logs\$nom.log")) {
        New-Item -ItemType File -Path "$logs\$nom.log" | Out-Null
    }
    if (-not (Test-Path "$logs\$nom.warn")) {
        New-Item -ItemType File -Path "$logs\$nom.warn" | Out-Null
    }
    if (-not (Test-Path "$logs\$nom.err")) {
        New-Item -ItemType File -Path "$logs\$nom.err" | Out-Null
    }
}

#Mira si existeis el fitxercsv
function provar-fitxercsv {
    param(
        [parameter(mandatory=$true)]
        [string]$fitxer,
        [parameter(mandatory=$true)]
        [string]$logs,
        [parameter(mandatory=$true)]
        [string]$nom
    )
    try {
        $fitxer_trobat = Get-Item "$fitxer" -ErrorAction Stop
    }
    catch {
        registrar-log "ERR" "$_" $logs $nom
        exit
    }
}

Export-ModuleMember -Function registrar-log, provar-ruta-logs, provar-fitxercsv
