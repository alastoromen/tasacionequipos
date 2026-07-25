# Inventario ligero para valoración de equipos
# Exporta JSON junto al script

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$OutputEncoding = [System.Text.Encoding]::UTF8

$Output = [ordered]@{}

Write-Host "Recolectando informacion del equipo..." -ForegroundColor Cyan

# -------------------------
# Equipo y placa base
# -------------------------

$cs = Get-CimInstance Win32_ComputerSystem
$bios = Get-CimInstance Win32_BIOS
$baseboard = Get-CimInstance Win32_BaseBoard

$fabricante = $cs.Manufacturer.Trim()
$modelo = $cs.Model.Trim()

$Output.Equipo = [ordered]@{
    Fabricante = $fabricante
    Modelo = $modelo
    NumeroSerie = $bios.SerialNumber

    PlacaBase = [ordered]@{
        Fabricante = $baseboard.Manufacturer
        Producto = $baseboard.Product
        Version = $baseboard.Version
        NumeroSerie = $baseboard.SerialNumber
    }
}


# -------------------------
# Clasificación empresarial
# -------------------------

$clasificacion = @{
    Segmento = "Consumo"
    Familia = "Desconocida"
    Confianza = "Baja"
}

$texto = "$fabricante $modelo".ToLower()


switch -regex ($texto) {

    "latitude" {
        $clasificacion = @{
            Segmento="Empresarial"
            Familia="Dell Latitude"
            Confianza="Alta"
        }
        break
    }

    "precision" {
        $clasificacion = @{
            Segmento="Workstation Empresarial"
            Familia="Dell Precision"
            Confianza="Alta"
        }
        break
    }

    "optiplex" {
        $clasificacion = @{
            Segmento="Empresarial"
            Familia="Dell OptiPlex"
            Confianza="Alta"
        }
        break
    }

    "thinkpad" {
        $clasificacion = @{
            Segmento="Empresarial"
            Familia="Lenovo ThinkPad"
            Confianza="Alta"
        }
        break
    }

    "thinkcentre" {
        $clasificacion = @{
            Segmento="Empresarial"
            Familia="Lenovo ThinkCentre"
            Confianza="Alta"
        }
        break
    }

    "thinkstation" {
        $clasificacion = @{
            Segmento="Workstation Empresarial"
            Familia="Lenovo ThinkStation"
            Confianza="Alta"
        }
        break
    }

    "elitebook" {
        $clasificacion = @{
            Segmento="Empresarial Premium"
            Familia="HP EliteBook"
            Confianza="Alta"
        }
        break
    }

    "probook" {
        $clasificacion = @{
            Segmento="Empresarial"
            Familia="HP ProBook"
            Confianza="Alta"
        }
        break
    }

    "elitedesk" {
        $clasificacion = @{
            Segmento="Empresarial"
            Familia="HP EliteDesk"
            Confianza="Alta"
        }
        break
    }

    "zbook" {
        $clasificacion = @{
            Segmento="Workstation Empresarial"
            Familia="HP ZBook"
            Confianza="Alta"
        }
        break
    }

    "surface" {
        $clasificacion = @{
            Segmento="Empresarial/Profesional"
            Familia="Microsoft Surface"
            Confianza="Media"
        }
        break
    }

    "macbook" {
        $clasificacion = @{
            Segmento="Profesional"
            Familia="Apple MacBook"
            Confianza="Media"
        }
        break
    }
}

if($esCustom){

    $Output.Equipo.Fabricante =
        "Desconocido (posible equipo custom)"

    $Output.Clasificacion = @{
        Segmento="Equipo Custom"
        Familia="PC ensamblada"
        Referencia="$($baseboard.Manufacturer) $($baseboard.Product)"
        Confianza="Media"
    }
}
##$Output.Clasificacion = $clasificacion


# -------------------------
# CPU
# -------------------------

$cpu = Get-CimInstance Win32_Processor | Select-Object -First 1

$Output.CPU = @{
    Modelo=$cpu.Name.Trim()
    Nucleos=$cpu.NumberOfCores
    Hilos=$cpu.NumberOfLogicalProcessors
    FrecuenciaMaximaMHz=$cpu.MaxClockSpeed
}


# -------------------------
# RAM
# -------------------------

$ram = Get-CimInstance Win32_PhysicalMemory |
    Measure-Object Capacity -Sum

$Output.Memoria = @{
    RAM_GB=[math]::Round($ram.Sum / 1GB,2)
}


# -------------------------
# Almacenamiento
# -------------------------

$Output.Almacenamiento = @()

Get-PhysicalDisk | ForEach-Object {

    switch ($_.MediaType) {

        "SSD" {
            if($_.BusType -eq "NVMe"){
                $tipo = "NVMe SSD"
            }
            else{
                $tipo = "SATA SSD"
            }
        }

        "HDD" {
            $tipo = "HDD"
        }

        default {
            $tipo = "Desconocido"
        }
    }

    $Output.Almacenamiento += @{
        Modelo = $_.FriendlyName
        Tipo = $tipo
        CapacidadGB = [math]::Round($_.Size/1GB,2)
    }

}


# -------------------------
# GPU
# -------------------------

$Output.GPU=@()

Get-CimInstance Win32_VideoController | ForEach-Object {

    $Output.GPU += @{
        Modelo=$_.Name
        VRAM_GB=[math]::Round($_.AdapterRAM/1GB,2)
    }
}


# -------------------------
# Sistema
# -------------------------

$os=Get-CimInstance Win32_OperatingSystem

$Output.Sistema=@{
    Windows=$os.Caption
    Version=$os.Version
}


# -------------------------
# Nombre dinámico del JSON
# -------------------------

$identificador = "Desconocido"

# Preferir fabricante de placa base
if($Output.Equipo.PlacaBase.Fabricante){

    $identificador = ($Output.Equipo.PlacaBase.Fabricante -split "\s+")[0]

}
elseif($Output.Equipo.Fabricante){

    $identificador = ($Output.Equipo.Fabricante -split "\s+")[0]

}

# Normalizar nombres comunes
switch -regex ($identificador.ToLower()) {

    "asustek|asus" {
        $identificador="Asus"
        break
    }

    "micro-star|msi" {
        $identificador="MSI"
        break
    }

    "hewlett|hp" {
        $identificador="HP"
        break
    }

    "lenovo" {
        $identificador="Lenovo"
        break
    }

    "dell" {
        $identificador="Dell"
        break
    }

    "gigabyte" {
        $identificador="Gigabyte"
        break
    }
}


# Quitar caracteres no válidos
$identificador = $identificador -replace '[\\/:*?"<>|]',''


$nombreBase = "ValoracionEquipo$identificador"
$archivo = Join-Path $PSScriptRoot "$nombreBase.json"


# Crear nombre incremental si existe
$contador = 1

while(Test-Path $archivo){

    $archivo = Join-Path $PSScriptRoot "$nombreBase($contador).json"
    $contador++

}


# Exportar
$Output |
    ConvertTo-Json -Depth 6 |
    Out-File $archivo -Encoding UTF8


Write-Host ""
Write-Host "JSON generado:" -ForegroundColor Green
Write-Host $archivo