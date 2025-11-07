@{
  RootModule = 'OhMyPoshRandomTheme.psm1'
  ModuleVersion = '1.0.0'
  GUID = 'd7c1f9b7-0000-4a2d-9f3b-000000000000'
  Author = 'OctaEDLP00'
  CompanyName = ''
  Copyright = '(c) OctaEDLP00'
  Description = 'Módulo para cargar temas oh-my-posh aleatorios y agregar configuración al $PROFILE de forma segura.'
  FunctionsToExport = @('Install-OhMyPoshRandomTheme','Set-OhMyPoshThemeOnStartup','Get-AvailablePoshThemes')
  PrivateData = @{
    PSData = @{
      Tags = @('oh-my-posh','theme','random','powershell')
      LicenseUri = ''
      ProjectUri = ''
    }
  }
}
