# Module: OhMyPoshRandomTheme.psm1
# Version: 1.0.0
# Author: (OctaEDLP00)
# ------------------------------------------------------------
# Exports:
#   - Install-OhMyPoshRandomTheme   # instala/configura en $PROFILE (interactivo)
#   - Set-OhMyPoshThemeOnStartup    # ejecuta la lógica de elegir tema y cargar oh-my-posh (puede dot-sourcearse desde profile)
#   - Get-AvailablePoshThemes       # lista temas .omp.json en la carpeta configurada
# ------------------------------------------------------------

# Module-level defaults
$Script:ModuleMarker = "# === OhMyPoshRandomTheme START ==="
$Script:ModuleMarkerEnd = "# === OhMyPoshRandomTheme END ==="
$Script:DefaultThemesDir = Join-Path $env:LOCALAPPDATA "Programs\oh-my-posh\themes"
$Script:ProfileBackupDir = Join-Path $env:LOCALAPPDATA "OhMyPoshRandomTheme\backups"

function Get-AvailablePoshThemes {
    <#
    .SYNOPSIS
      Lista los temas .omp.json dentro de una ruta.
    .PARAMETER ThemesDir
      Ruta a buscar; si no se provee usa el default.
    #>
    param(
      [string] $ThemesDir = $Script:DefaultThemesDir
    )

    if (-not (Test-Path $ThemesDir)) {
      Write-Verbose "Get-AvailablePoshThemes: ThemesDir no existe: $ThemesDir"
      return @()
    }

    return Get-ChildItem -Path $ThemesDir -Filter '*.omp.json' -File -ErrorAction SilentlyContinue |
      ForEach-Object { [System.IO.Path]::GetFileNameWithoutExtension($_.Name) }
}

function Get-ProfilePath {
  <#
  .SYNOPSIS
    Devuelve la ruta del $PROFILE usado por la sesión actual.
  #>
  return $PROFILE
}

function Backup-Profile {
  param(
    [string] $ProfilePath
  )
  if (-not (Test-Path $ProfilePath)) {
    return $null
  }

  if (-not (Test-Path $Script:ProfileBackupDir)) {
    New-Item -Path $Script:ProfileBackupDir -ItemType Directory -Force | Out-Null
  }

  $time = (Get-Date).ToString('yyyyMMdd-HHmmss')
  $backup = Join-Path $Script:ProfileBackupDir ("profile-backup-$time.ps1")
  Copy-Item -Path $ProfilePath -Destination $backup -Force
  return $backup
}

function Add-MarkerBlockToProfile {
  param(
    [string] $ProfilePath,
    [string] $ModulePath,
    [string] $ThemesDir,
    [string[]] $Candidates
  )

  # Build the block to add (only variables + dot-source of module)
  $candidatesList = $Candidates -join "', '"
  $block = @(
    $Script:ModuleMarker,
    "# Configuración añadida por OhMyPoshRandomTheme",
    "\$env:OMP_THEME = 'random'",
    "\$OMP_THEME_RANDOM_CANDIDATES = @('$candidatesList')",
    "\$OMP_THEMES_DIR = '$ThemesDir'",
    "# Dot-source the module (path may be absolute or relative to this profile)",
    ". '$ModulePath'",
    $Script:ModuleMarkerEnd,
    ""
  ) -join "`n"

  # Only add if marker not present
  $content = Get-Content -Path $ProfilePath -Raw -ErrorAction Stop
  if ($content -match [regex]::Escape($Script:ModuleMarker)) {
    Write-Output "El profile ya contiene una configuración de OhMyPoshRandomTheme — no se adicionó nada."
    return $false
  }

  Add-Content -Path $ProfilePath -Value $block -Force
  return $true
}

function Install-OhMyPoshRandomTheme {
  <#
  .SYNOPSIS
    Interactivo: configura el $PROFILE para usar este módulo (agrega variables y dot-source).
  .DESCRIPTION
    - Comprueba existencia de $PROFILE, hace backup.
    - Pregunta la ruta de themes (o usa default).
    - Inserta solo las variables y el dot-source del módulo (no sobreescribe el resto).
    - Valida que haya al menos 1 tema en la ruta elegida.
  #>
  [CmdletBinding()]
  param()

  Write-Host "OhMyPoshRandomTheme - Instalador/Configurador" -ForegroundColor Cyan

  $profilePath = Get-ProfilePath
  if (-not (Test-Path $profilePath)) {
    Write-Host "No se encontró un profile en: $profilePath" -ForegroundColor Yellow
    $create = Read-Host "Querés crear uno ahora? (y/n)"
    if ($create -ne 'y') {
      Write-Host "Instalación cancelada." -ForegroundColor Red
      return
    }
    # create empty profile directory if needed
    $dir = Split-Path $profilePath -Parent
    if (-not (Test-Path $dir)) { New-Item -Path $dir -ItemType Directory -Force | Out-Null }
    New-Item -Path $profilePath -ItemType File -Force | Out-Null
    Write-Host "Profile creado en $profilePath" -ForegroundColor Green
  }

  # Backup
  $backup = Backup-Profile -ProfilePath $profilePath
  if ($backup) {
    Write-Host "Backup del profile en: $backup" -ForegroundColor Green
  }

  # Ask for themes dir
  $useDefault = Read-Host "Ruta de themes actual: `"$Script:DefaultThemesDir`". Deseás usar esta ruta? (y = si, n = ingresar otra)"
  if ($useDefault -eq 'y' -or $useDefault -eq 'Y' -or [string]::IsNullOrWhiteSpace($useDefault)) {
    $themesDir = $Script:DefaultThemesDir
  } else {
    $themesDir = Read-Host "Ingresá la ruta completa a la carpeta de themes"
  }

  # Normalize path
  $themesDir = Resolve-Path -Path $themesDir -ErrorAction SilentlyContinue
  if (-not $themesDir) {
    Write-Host "La ruta de themes no existe o no se resolvió." -ForegroundColor Yellow
    $tryAgain = Read-Host "Querés crear la carpeta? (y/n)"
    if ($tryAgain -eq 'y') {
      New-Item -Path $themesDir -ItemType Directory -Force | Out-Null
      Write-Host "Directorio creado: $themesDir" -ForegroundColor Green
    } else {
      Write-Host "Instalación cancelada porque no hay carpeta válida de themes." -ForegroundColor Red
      return
    }
  } else {
    $themesDir = $themesDir.ProviderPath
  }

  # Check for themes
  $available = Get-AvailablePoshThemes -ThemesDir $themesDir
  if (-not $available -or $available.Count -eq 0) {
    Write-Host "No se encontraron archivos *.omp.json en $themesDir" -ForegroundColor Yellow
    $cont = Read-Host "Querés continuar y dejar la lista de candidatos vacía? (y/n)"
    if ($cont -ne 'y') {
      Write-Host "Instalación cancelada." -ForegroundColor Red
      return
    }
  } else {
    Write-Host "Se detectaron los siguientes temas: $([string]::Join(', ', $available))" -ForegroundColor Green
  }

  # Prepopulate a sensible short-candidate list (si hay temas detectados, elegimos un subset; si no, usamos ejemplos)
  if ($available -and $available.Count -gt 0) {
    $candidates = $available | Select-Object -First ([Math]::Min(10,$available.Count))
  } else {
    $candidates = @('zash','paradox','spaceship','robbyrussell','agnoster')
  }

  Write-Host ""
  Write-Host "Se agregará al profile únicamente:"
  Write-Host " - \$env:OMP_THEME = 'random'"
  Write-Host " - \$OMP_THEME_RANDOM_CANDIDATES = @('...')"
  Write-Host " - \$OMP_THEMES_DIR = '$themesDir'"
  Write-Host " - Dot-source del módulo para que Set-OhMyPoshThemeOnStartup esté disponible"
  $ok = Read-Host "Confirmás agregar esto a $profilePath ? (y/n)"
  if ($ok -ne 'y') {
    Write-Host "No se modificó el profile." -ForegroundColor Yellow
    return
  }

  # Resolve module path: if module was installed system-wide, dot-source by module name; else use module file path
  $moduleFile = $MyInvocation.MyCommand.Path
  if (-not $moduleFile) {
    Write-Host "No pude determinar la ruta del módulo desde esta sesión. Asegurate de ejecutar Install-OhMyPoshRandomTheme desde el módulo cargado (. <path>\OhMyPoshRandomTheme.psm1)." -ForegroundColor Yellow
    return
  }

  $added = Add-MarkerBlockToProfile -ProfilePath $profilePath -ModulePath $moduleFile -ThemesDir $themesDir -Candidates $candidates
  if ($added) {
    Write-Host "Profile actualizado con la configuración. Por seguridad, se creó una copia en: $backup" -ForegroundColor Green
    Write-Host "Recargá el profile con: `. $PROFILE` o cerrá/abrí la consola." -ForegroundColor Cyan
  }
}

function Get-RandomPoshTheme {
  param(
    [string] $mode,
    [string[]] $candidates,
    [string] $themesDir
  )

  if (-not $mode) { $mode = "random" }

  if ($mode -ne "random") {
    $fileName = if ($mode.EndsWith(".omp.json")) { $mode } else { "$mode.omp.json" }
    if ([System.IO.Path]::IsPathRooted($fileName)) {
      return $fileName
    } else {
      return Join-Path $themesDir $fileName
    }
  }

  if (-not $candidates -or $candidates.Count -eq 0) {
    $candidates = Get-ChildItem -Path $themesDir -Filter "*.omp.json" -Name -ErrorAction SilentlyContinue |
      ForEach-Object { [System.IO.Path]::GetFileNameWithoutExtension($_) -replace '\.omp$','' }
  }

  if (-not $candidates -or $candidates.Count -eq 0) {
    throw "No se encontraron candidatos para temas en las variables ni en $themesDir"
  }

  $chosen = Get-Random -InputObject $candidates
  $fileName = "$chosen.omp.json"
  return Join-Path $themesDir $fileName
}

function Set-OhMyPoshThemeOnStartup {
  param()

  # Read env and variables from session (profile should set them)
  $mode = $env:OMP_THEME
  if (-not $mode) { $mode = 'random' }

  $candidates = (Get-Variable -Name OMP_THEME_RANDOM_CANDIDATES -ErrorAction SilentlyContinue).Value
  $themesDir = (Get-Variable -Name OMP_THEMES_DIR -ErrorAction SilentlyContinue).Value
  if (-not $themesDir) { $themesDir = $Script:DefaultThemesDir }

  try {
    $themePath = Get-RandomPoshTheme -mode $mode -candidates $candidates -themesDir $themesDir
  } catch {
    Write-Host "[oh-my-posh] Error seleccionando tema: $_" -ForegroundColor Yellow
    return
  }

  $themeName = [System.IO.Path]::GetFileNameWithoutExtension($themePath) -replace '\.omp$',''
  $env:RANDOM_THEME = $themeName

  if ($mode -eq "random") {
    Write-Host "[oh-my-posh] Random theme '$themeName' loaded" -ForegroundColor Green
  } else {
    Write-Host "[oh-my-posh] Theme '$themeName' loaded" -ForegroundColor Green
  }

  # Only execute if oh-my-posh is available
  if (Get-Command -Name oh-my-posh -ErrorAction SilentlyContinue) {
    oh-my-posh init pwsh --config $themePath | Invoke-Expression
  } else {
    Write-Host "[oh-my-posh] oh-my-posh no está en PATH. Chequeá la instalación." -ForegroundColor Yellow
  }
}

Export-ModuleMember -Function Install-OhMyPoshRandomTheme, Set-OhMyPoshThemeOnStartup, Get-AvailablePoshThemes
