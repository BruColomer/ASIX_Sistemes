param(
    [Parameter(Mandatory=$false)]
    [string]$fitxer = "C:\Users\Administrator\Scripts\Dades\uo_a_crear.csv"
)
$logs = "C:\Users\Administrator\Scripts\Logs\crear_ou_multiples_fitxer"
$nom = "crear_ou_multiples_fitxer"

Import-Module "C:\Users\Administrator\Scripts\Modules\modules.psm1" -DisableNameChecking

# Si la ruta no existeix, l'UO es crea dins d'aquesta
$ruta_per_defecte = "OU=UO_MusicCloud,DC=musiccloud,DC=local"

function provarruta {
    param(
        [parameter(mandatory=$true)]
        [string]$ruta
    )
    try {
        $UO = Get-ADObject -Identity "$ruta" -ErrorAction Stop
        return $true
    }
    catch {
        return $false
    }
}
function buscar-uo {
    param(
        [parameter(mandatory=$true)]
        [string]$nom,
        [parameter(mandatory=$true)]
        [string]$ruta
    )
    try {
        $UO = Get-ADOrganizationalUnit -Identity "OU=$nom,$ruta" -ErrorAction Stop
    }
    catch {
        $UO = $null
    }
    return $UO
}
function crear-uo {
    param(
        [parameter(mandatory=$true)]
        [string]$nom_uo,
        [parameter(mandatory=$true)]
        [string]$ruta
    )
    try {
        New-ADOrganizationalUnit -Name $nom_uo -Path $ruta -ErrorAction Stop
    }
    catch {
        registrar-log "ERR" "$_" $logs $nom
        return
    }
    registrar-log "INFO" "UO $nom_uo creada a $ruta" $logs $nom
}

################# Main ##################

provar-ruta-logs $logs $nom
registrar-log "INFO" "Escrit executat" $logs $nom
provar-fitxercsv $fitxer $logs $nom

# Recorrem cada fila del CSV (nom d'UO i ruta)
foreach ($fila in (Import-Csv $fitxer)) {
    $nom_uo = $fila.UO
    $ruta = $fila.RUTA

    # Si la ruta no existeix, l'UO va dins d'UO_MusicCloud
    if (-not (provarruta -ruta $ruta)) {
        registrar-log "WARN" "No existeis la $ruta es canvia per la de defecte" $logs $nom
        $ruta = $ruta_per_defecte
    }

    # Si la uo existeix no es crea, sino es crea a la ruta indicada
    $UO = buscar-uo -nom $nom_uo -ruta $ruta

    if (-not $UO) {
        crear-uo -nom_uo $nom_uo -ruta $ruta
    }
    else {
        registrar-log "INFO" "La UO $nom_uo ja existeix" $logs $nom
    }
}

registrar-log "INFO" "Final de l'escript" $logs $nom
