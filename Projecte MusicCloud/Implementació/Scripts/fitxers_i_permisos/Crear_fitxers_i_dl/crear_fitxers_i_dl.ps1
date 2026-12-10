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
function crear-dl {
    param(
        [parameter(mandatory=$true)]
        [string]$grup
    )
    New-ADGroup -Name $grup `
        -Path "OU=UO_Grups,OU=UO_MusicCloud,DC=musiccloud,DC=local" `
        -GroupScope DomainLocal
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
    icacls $directori /grant "${grup}:(OI)(CI)$permis"
}

################# Main ##################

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
