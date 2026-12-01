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
        [parameter(mandatory=$true)]
        [string]$ruta
    )
    New-AdUser `
        -Name "$nom $cognom" `
        -GivenName $nom `
        -Surname $cognom `
        -SamAccountName $usuari `
        -UserPrincipalName "$nom.$cognom@musiccloud.local" `
        -Path $ruta `
        -ChangePasswordAtLogon $true `
        -AccountPassword (ConvertTo-SecureString "Musiccloud2026" -AsPlainText -Force) `
        -Enabled $true
}
function entrar-grup {
    param(
        [parameter(mandatory=$true)]
        [string]$usuari,
        [parameter(mandatory=$true)]
        [string]$grup
    )
    Add-ADGroupMember -Identity $grup -Members $usuari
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
        "ERR" { Write-Error "$data [ERR] $missatge" 2>> "$logs\crear_users.err" }
    }
}

################# Main ##################

registrar-log "INFO" "Script executat"

foreach ($linia in Import-Csv $fitxer) {
    $usuari = $linia.USUARI
    $nom = $linia.NOM
    $cognom = $linia.COGNOM
    $ruta = $linia.RUTA
    $grups = $linia.GRUPS

    crear-usuari -usuari $usuari -nom $nom -cognom $cognom -ruta $ruta
    registrar-log "INFO" "Usuari $usuari creat a $ruta"

    entrar-grup -usuari $usuari -grup $grups
    registrar-log "INFO" "Usuari $usuari afegit a $grups"
}

registrar-log "INFO" "Script finalitzat"
