param(
    [Parameter(Mandatory=$false)]
    [string]$fitxer = "C:\Users\Administrator\Scripts\Dades\usrs_a_crear.csv"
)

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

################# Main ##################

foreach ($linia in Import-Csv $fitxer) {
    $usuari = $linia.USUARI
    $nom = $linia.NOM
    $cognom = $linia.COGNOM
    $ruta = $linia.RUTA
    $grups = $linia.GRUPS

    crear-usuari -usuari $usuari -nom $nom -cognom $cognom -ruta $ruta

    Add-ADGroupMember -Identity $grups -Members $usuari
}
