# Example PowerShell Profile using OhMyPoshRandomTheme

# === OhMyPoshRandomTheme START ===
# Added automatically by Install-OhMyPoshRandomTheme
$env:OMP_THEME = 'random'
$OMP_THEME_RANDOM_CANDIDATES = @(
  'zash',
  'spaceship',
  'paradox',
  'robbyrussell',
  'material'
)
$OMP_THEMES_DIR = 'C:\Users\<USERNAME>\AppData\Local\Programs\oh-my-posh\themes'

# Load the module and apply random theme
. 'C:\Users\<USERNAME>\Documents\PowerShell\Modules\OhMyPoshRandomTheme\1.0.0\OhMyPoshRandomTheme.psm1'
Set-OhMyPoshThemeOnStartup
# === OhMyPoshRandomTheme END ===
