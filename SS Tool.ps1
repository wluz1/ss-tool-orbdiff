# Forzar el uso de TLS 1.2 para evitar errores de conexión al descargar desde GitHub
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

# Cargar ensamblados necesarios para la GUI
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# 1. Advertencia inicial sobre el Antivirus
$msgText = "Para evitar problemas con la descarga o ejecución de estas herramientas, se recomienda tener el antivirus desactivado.`n`n(Estas tools acceden a registros del sistema como BAM y Prefetch, lo que puede causar falsos positivos)."
[System.Windows.Forms.MessageBox]::Show($msgText, "Advertencia de Seguridad", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Warning)

# 2. Configuración principal del Formulario (GUI)
$form = New-Object System.Windows.Forms.Form
$form.Text = "SS Tool - Panel"
$form.Size = New-Object System.Drawing.Size(350, 420)
$form.StartPosition = "CenterScreen"
$form.BackColor = [System.Drawing.ColorTranslator]::FromHtml("#1e1e2e") # Fondo oscuro moderno
$form.FormBorderStyle = 'FixedDialog'
$form.MaximizeBox = $false

# Título
$title = New-Object System.Windows.Forms.Label
$title.Text = "SS Downloader"
$title.Font = New-Object System.Drawing.Font("Segoe UI", 18, [System.Drawing.FontStyle]::Bold)
$title.ForeColor = [System.Drawing.ColorTranslator]::FromHtml("#cdd6f4")
$title.AutoSize = $true
$title.Location = New-Object System.Drawing.Point(85, 25)
$form.Controls.Add($title)

# 3. Función de Descarga y Ejecución
$DownloadAndRun = {
    param($url, $fileName)
    $destPath = Join-Path $env:TEMP $fileName
    
    try {
        # Cambiar el cursor a "Cargando"
        $form.Cursor = [System.Windows.Forms.Cursors]::WaitCursor
        Invoke-WebRequest -Uri $url -OutFile $destPath -UseBasicParsing
        Start-Process -FilePath $destPath
        $form.Cursor = [System.Windows.Forms.Cursors]::Default
    } catch {
        $form.Cursor = [System.Windows.Forms.Cursors]::Default
        [System.Windows.Forms.MessageBox]::Show("Error al descargar $fileName.`nVerifica tu conexión o el antivirus.", "Error", 0, 16)
    }
}

# 4. Función para crear botones con estilo (CORREGIDA)
function Create-Button($text, $yPos, $url, $fileName) {
    $btn = New-Object System.Windows.Forms.Button
    $btn.Text = $text
    $btn.Size = New-Object System.Drawing.Size(250, 45)
    $btn.Location = New-Object System.Drawing.Point(40, $yPos)
    $btn.Font = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Bold)
    $btn.BackColor = [System.Drawing.ColorTranslator]::FromHtml("#89b4fa")
    $btn.ForeColor = [System.Drawing.ColorTranslator]::FromHtml("#11111b")
    $btn.FlatStyle = [System.Windows.Forms.FlatStyle]::Flat
    $btn.FlatAppearance.BorderSize = 0
    $btn.Cursor = [System.Windows.Forms.Cursors]::Hand
    
    # Evento Click con GetNewClosure() para que no pierda las variables
    $action = { &$DownloadAndRun -url $url -fileName $fileName }.GetNewClosure()
    $btn.Add_Click($action)
    
    return $btn
}

# 5. Agregar los botones de las Tools
$btnPrefetch = Create-Button "Descargar Prefetchview++" 90 "https://github.com/wluz1/Prefetchview/raw/refs/heads/main/Prefetchview++.exe" "Prefetchview++.exe"
$form.Controls.Add($btnPrefetch)

$btnBam = Create-Button "Descargar BAMReveal" 155 "https://github.com/Orbdiff/BAMReveal/releases/download/v1.2.5/BAMReveal.exe" "BAMReveal.exe"
$form.Controls.Add($btnBam)

$btnFileless = Create-Button "Descargar Fileless" 220 "https://github.com/Orbdiff/Fileless/releases/download/v1.2/Fileless.exe" "Fileless.exe"
$form.Controls.Add($btnFileless)

# 6. Marca de agua (Footer)
$footer = New-Object System.Windows.Forms.Label
$footer.Text = "made by Orbdiff"
$footer.Font = New-Object System.Drawing.Font("Segoe UI", 9, [System.Drawing.FontStyle]::Italic)
$footer.ForeColor = [System.Drawing.ColorTranslator]::FromHtml("#a6adc8")
$footer.AutoSize = $true
$footer.Location = New-Object System.Drawing.Point(120, 340)
$form.Controls.Add($footer)

# Mostrar la GUI
$form.ShowDialog() | Out-Null