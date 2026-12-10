param(
    [Parameter(Mandatory=$false)]
    [string]$fitxer = "C:\Users\Administrator\Scripts\Dades\carpetes_a_crear.csv"
)

foreach ($linia in Import-Csv $fitxer) {
    $carpeta = $linia.CARPETA
    $ruta = $linia.RUTA

    New-Item -ItemType Directory -Name $carpeta -Path $ruta
}
