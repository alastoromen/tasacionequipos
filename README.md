#ScriptInventarioWindows

Al ejecutar este script de powershell obtienes un json con los datos más relevantes para tasar el precio del equipo. EL json se genera en la misma carpeta donde se ejecuta el script.

## 🚀 Características

- Powershell script
- Crea archivo json con los resultados
- Clasifica si es un equipo comercial o ensamblado
- Agrega marca de la placa al nombre del archivo
- Si se ejecuta multiples veces agrega numeración al nombre de archivo

## 📋 Requisitos

Antes de comenzar, asegúrate de:

- Habilitar la política para ejecutar scripts de powershell.
- No ejecutar el script desde Desktop si está en OneDrive

Ejemplo para ejecutar scripts durante la sesión de powershell:

- Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass

## 🔧 Ejecución
- Otorga permiso para ejecutar scripts con el siguiente comando Powershell:
    Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
- Ubica Powershell en la carpeta donde se encuentra el script
- Ejecuta .\tasaciónequipos.ps1 en Powershell
## 🔧 Creación de ejecutable .EXE
-Ubicar Powershel en la carpeta del script ps1
- Instalar módulo ps2exe:
    Install-Module ps2exe -Scope CurrentUser
-Ejecutamos el módulo especificando el script ps1 que se convertirá en .exe:
    Invoke-PS2EXE -InputFile .\tasaciónequipos.ps1 -OutputFile .\tasaciónequipos.exe
-Genera el .exe en la misma ubicación del script