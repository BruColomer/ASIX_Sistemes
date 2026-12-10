param(
    [Parameter(Mandatory=$false)]
    [string]$fitxer = "C:\Users\Administrator\Scripts\Dades\carpetes_a_crear.csv"
)

function crear-carpeta {
    param(
        [parameter(mandatory=$true)]
        [string]$carpeta,
        [parameter(mandatory=$true)]
        [string]$ruta
    )
    New-Item -ItemType Directory -Name $carpeta -Path $ruta
}

################# Main ##################

foreach ($linia in Import-Csv $fitxer) {
    $carpeta = $linia.CARPETA
    $ruta = $linia.RUTA
    $nom_grup = $linia.NOM

    crear-carpeta -carpeta $carpeta -ruta $ruta

    # nomes pot llegir
    New-ADGroup -Name "DL_${nom_grup}_R" `
        -Path "OU=UO_Grups,OU=UO_MusicCloud,DC=musiccloud,DC=local" `
        -GroupScope DomainLocal

    # pot llegir i modificar
    New-ADGroup -Name "DL_${nom_grup}_RW" `
        -Path "OU=UO_Grups,OU=UO_MusicCloud,DC=musiccloud,DC=local" `
        -GroupScope DomainLocal

    # o pot fer tot
    New-ADGroup -Name "DL_${nom_grup}_ADM" `
        -Path "OU=UO_Grups,OU=UO_MusicCloud,DC=musiccloud,DC=local" `
        -GroupScope DomainLocal

    # assignar permisos a dl
    $directori = "$ruta\$carpeta"
    # Oi, ci fa que tambe s'apliqui a les subcarpetes
    icacls $directori /grant "DL_${nom_grup}_R:(OI)(CI)RX"
    icacls $directori /grant "DL_${nom_grup}_RW:(OI)(CI)M"
    icacls $directori /grant "DL_${nom_grup}_ADM:(OI)(CI)F"
}
