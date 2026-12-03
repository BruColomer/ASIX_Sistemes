param(
    [Parameter(Mandatory=$false)]
    [string]$fitxer = "C:\Users\Administrator\Scripts\Dades\usrs_a_crear.csv" 
)

$logs = "C:\Users\Administrator\Scripts\Logs\crear_users"

function crear-usuari {
    param(
        [parameter(mandatory=$true)]
        [string]$usuari,
        [parameter(mandatory=$true)]
        [string]$nom,
        [parameter(mandatory=$true)]
        [string]$cognom,
        [parameter(mandatory=$false)]
        [string]$ruta
    )
    # ho poso aqui perque powershell passa un parametre buid a la funcio i es detecta com si fos un valor qun en realitat esta buida la ruta
    if (-not $ruta) {
        $ruta = "CN=Users,DC=musiccloud,DC=local"
        registrar-log "WARN" "Usuari $usuari, es posa a la ruta $ruta"
    }
    #

    try {
        New-AdUser `
            -Name "$nom $cognom" `
            -GivenName $nom `
            -Surname $cognom `
            -SamAccountName $usuari `
            -UserPrincipalName "$nom.$cognom@musiccloud.local" `
            -Path $ruta `
            -ChangePasswordAtLogon $true `
            -AccountPassword (ConvertTo-SecureString "Musiccloud2026" -AsPlainText -Force) `
            -Enabled $true `
            -ErrorAction Stop
    }
    catch {
        #  no es trovi la ruta 
        registrar-log "ERR" "$_"
        return $false
    }
    registrar-log "INFO" "Usuari $usuari creat a la ruta $ruta"
    return $true
}
function entrar-grup {
    param(
        [parameter(mandatory=$true)]
        [string]$usuari,
        [parameter(mandatory=$true)]
        [string]$grup
    )
    try {
        Add-ADGroupMember -Identity $grup -Members $usuari -ErrorAction Stop
    }
    catch {
        registrar-log "ERR" "$_"
        return
    }
    registrar-log "INFO" "Usuari $usuari afegit a $grup"
}
function registrar-log {
    param(
        [parameter(mandatory=$true)]
        [string]$nivell,
        [parameter(mandatory=$true)]
        [string]$missatge
    )
    $data = get-date -format "yyyy-MM-dd HH:mm:ss"

    switch ($nivell) {
        "INFO" { Write-Information "$data [INFO] $missatge" 6>> "$logs\crear_users.log" }
        "WARN" { Write-Warning "$data [WARN] $missatge" 3>> "$logs\crear_users.warn" }
        "ERR" { (Write-Error "$data [ERR] $missatge" 2>&1).ToString() >> "$logs\crear_users.err" }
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
    if (-not (Test-Path "$logs\crear_users.log")) {
        New-Item -ItemType File -Path "$logs\crear_users.log" | Out-Null
    }
    if (-not (Test-Path "$logs\crear_users.warn")) {
        New-Item -ItemType File -Path "$logs\crear_users.warn" | Out-Null
    }
    if (-not (Test-Path "$logs\crear_users.err")) {
        New-Item -ItemType File -Path "$logs\crear_users.err" | Out-Null
    }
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
    $usuari = $linia.USUARI
    $nom = $linia.NOM
    $cognom = $linia.COGNOM
    $ruta = $linia.RUTA
    $grups = $linia.GRUPS

    #Crear el usuari
    if (crear-usuari -usuari $usuari -nom $nom -cognom $cognom -ruta $ruta) {
        #Afegir el usuari al grup
        entrar-grup -usuari $usuari -grup $grups
    }
}

registrar-log "INFO" "Script finalitzat"
