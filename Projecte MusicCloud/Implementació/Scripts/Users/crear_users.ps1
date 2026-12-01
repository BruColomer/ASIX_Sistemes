param(
    [Parameter(Mandatory=$false)]
    [string]$fitxer = "C:\Users\Administrator\Scripts\Dades\usrs_a_crear.csv"
)

foreach ($linia in Get-Content $fitxer) {
    $usuari = $linia[0]
    $nom = $linia[1]
    $cognom = $linia[2]
    $ruta = $linia[3]
    $grups = $linia[4]
}

