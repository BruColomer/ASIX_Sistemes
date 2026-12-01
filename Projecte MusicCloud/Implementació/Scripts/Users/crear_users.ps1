param(
    [Parameter(Mandatory=$false)]
    [string]$fitxer = "C:\Users\Administrator\Scripts\Dades\usrs_a_crear.csv"
)

foreach ($linia in Import-Csv $fitxer) {
    $usuari = $linia.USUARI
    $nom = $linia.NOM
    $cognom = $linia.COGNOM
    $ruta = $linia.RUTA
    $grups = $linia.GRUPS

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
    
    Add-ADGroupMember -Identity $grups -Members $usuari

}

