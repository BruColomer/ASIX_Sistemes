function registrar-log {
    param(
        [parameter(mandatory=$true)]
        [string]$nivell,
        [parameter(mandatory=$true)]
        [string]$missatge,
        [parameter(mandatory=$true)]
        [string]$nom_log
    )
    $data = get-date -format "yyyy-MM-dd HH:mm:ss"

    switch ($nivell) {
        "INFO" { Write-Information "$data [INFO] $missatge" 6>> "$nom_log.log" }
        "WARN" { Write-Warning "$data [WARN] $missatge" 3>> "$nom_log.warn" }
        "ERR" { (Write-Error "$data [ERR] $missatge" 2>&1).ToString() >> "$nom_log.err" }
    }
}

Export-ModuleMember -Function registrar-log
