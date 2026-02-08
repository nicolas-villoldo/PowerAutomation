# ============================================================
# Proyecto: PowerAutomation - File Organizer PRO
# Autor: Nico (El Gigachad del Scripting)
# Descripción: Organiza archivos, calcula peso en MB y genera logs.
# ============================================================

# Seteo de rutas dinámicas (Funciona donde sea que lo pongas)
$CurrentDir = $PSScriptRoot
$SourceFolder = Join-Path $CurrentDir "Origen"
$DestinationFolder = Join-Path $CurrentDir "Destino"
$LogFolder = Join-Path $CurrentDir "Logs"

# 1. Asegurar que existan las carpetas necesarias
foreach ($Path in @($SourceFolder, $DestinationFolder, $LogFolder)) {
    if (!(Test-Path $Path)) { 
        New-Item -ItemType Directory -Path $Path 
        Write-Host " Carpeta creada: $Path" -ForegroundColor Gray
    }
}

# 2. Configuración del Log con fecha y hora
$LogFile = Join-Path $LogFolder ("Log_" + (Get-Date -Format "yyyy-MM-dd_HH-mm-ss") + ".txt")
Add-Content -Path $LogFile -Value "--- Sesión iniciada: $(Get-Date) ---"

try {
    # 3. Obtener archivos de la carpeta Origen
    $Files = Get-ChildItem -Path $SourceFolder
    
    if ($Files.Count -eq 0) {
        Write-Host " No hay nada en Origen para procesar, Nico." -ForegroundColor Yellow
    } else {
        foreach ($File in $Files) {
            # 4. Magia: Cálculo de peso en MegaBytes
            $PesoMB = [Math]::Round($File.Length / 1MB, 2)
            
            # 5. Acción de copiado
            $DestPath = Join-Path $DestinationFolder $File.Name
            Copy-Item $File.FullName -Destination $DestPath -Force
            
            # 6. Reporte en consola y log
            $Mensaje = " Copiado: $($File.Name) | Peso: $PesoMB MB"
            Write-Host $Mensaje -ForegroundColor Cyan
            Add-Content -Path $LogFile -Value $Mensaje
        }

        # 7. El Broche de Oro: Cartelito de Windows
        Write-Host "` ¡Misión cumplida! Todo ordenado." -ForegroundColor Green
        $wshell = New-Object -ComObject Wscript.Shell
        $wshell.Popup("¡Listo Nico! Se procesaron $($Files.Count) archivos con éxito.", 0, "PowerAutomation PRO", 64)
    }
}
catch {
    Write-Host " Error inesperado: $($_.Exception.Message)" -ForegroundColor Red
}