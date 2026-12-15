param(
    [Parameter(Mandatory=$false)]
    [string]$fitxer = "C:\Users\Administrator\Scripts\Dades\carpetes_a_crear.csv"
)

$logs = "C:\Users\Administrator\Scripts\Logs\crear_fitxers_i_dl"

function registrar-log {
    param(
        [parameter(mandatory=$true)]
        [string]$nivell,
        [parameter(mandatory=$true)]
        [string]$missatge
    )
    $data = get-date -format "yyyy-MM-dd HH:mm:ss"

    switch ($nivell) {
        "INFO" { Write-Information "$data [INFO] $missatge" 6>> "$logs\crear_fitxers_i_dl.log" }
        "WARN" { Write-Warning "$data [WARN] $missatge" 3>> "$logs\crear_fitxers_i_dl.warn" }
        "ERR" { (Write-Error "$data [ERR] $missatge" 2>&1).ToString() >> "$logs\crear_fitxers_i_dl.err" }
    }
}
function provar-ruta-logs {
    if (-not (Test-Path $logs)) {
        try {
            New-Item -ItemType Directory -Path $logs -ErrorAction Stop | Out-Null
        }
        catch {
            exit
        }
    }
    if (-not (Test-Path "$logs\crear_fitxers_i_dl.log")) {
        New-Item -ItemType File -Path "$logs\crear_fitxers_i_dl.log" | Out-Null
    }
    if (-not (Test-Path "$logs\crear_fitxers_i_dl.warn")) {
        New-Item -ItemType File -Path "$logs\crear_fitxers_i_dl.warn" | Out-Null
    }
    if (-not (Test-Path "$logs\crear_fitxers_i_dl.err")) {
        New-Item -ItemType File -Path "$logs\crear_fitxers_i_dl.err" | Out-Null
    }
}
function crear-carpeta {
    param(
        [parameter(mandatory=$true)]
        [string]$carpeta,
        [parameter(mandatory=$true)]
        [string]$ruta
    )
    try {
        New-Item -ItemType Directory -Name $carpeta -Path $ruta -ErrorAction Stop | Out-Null
    }
    catch {
        registrar-log "ERR" "$_"
        return
    }
    registrar-log "INFO" "Carpeta $carpeta creada $ruta"
}
function crear-dl {
    param(
        [parameter(mandatory=$true)]
        [string]$grup
    )
    try {
        New-ADGroup -Name $grup `
            -Path "OU=UO_Grups,OU=UO_MusicCloud,DC=musiccloud,DC=local" `
            -GroupScope DomainLocal `
            -ErrorAction Stop
    }
    catch {
        registrar-log "ERR" "$_"
        return
    }
    registrar-log "INFO" "Grup $grup creat"
}
function posar-permis {
    param(
        [parameter(mandatory=$true)]
        [string]$directori,
        [parameter(mandatory=$true)]
        [string]$grup,
        [parameter(mandatory=$true)]
        [string]$permis
    )
    # Oi, ci fa que tambe s'apliqui a les subcarpetes
    $sortida = icacls $directori /grant "${grup}:(OI)(CI)$permis" 2>&1
    # icacls no va amb try, si falla el codi de sortida no es 0
    if ($LASTEXITCODE -ne 0) {
        # s'agafa de $sortida perque icals no dona $_ 
        registrar-log "ERR" "$sortida"
        return
    }
    registrar-log "INFO" "Permis $permis de $grup posat a $directori"
}
function provar-fitxer {
    try {
        $fitxer_trobat = Get-Item "$fitxer" -ErrorAction Stop
    }
    catch {
        registrar-log "ERR" "$_"
        exit
    }
}

################# Main ##################

provar-ruta-logs
registrar-log "INFO" "Script executat"
provar-fitxer

foreach ($linia in Import-Csv $fitxer) {
    $carpeta = $linia.CARPETA
    $ruta = $linia.RUTA
    $nom_grup = $linia.NOM

    crear-carpeta -carpeta $carpeta -ruta $ruta

    # nomes pot llegir
    crear-dl -grup "DL_${nom_grup}_R"

    # pot llegir i modificar
    crear-dl -grup "DL_${nom_grup}_RW"

    # o pot fer tot
    crear-dl -grup "DL_${nom_grup}_ADM"

    # assignar permisos a dl
    $directori = "$ruta\$carpeta"
    posar-permis -directori $directori -grup "DL_${nom_grup}_R" -permis "RX"
    posar-permis -directori $directori -grup "DL_${nom_grup}_RW" -permis "M"
    posar-permis -directori $directori -grup "DL_${nom_grup}_ADM" -permis "F"
}

registrar-log "INFO" "Script finalitzat"
