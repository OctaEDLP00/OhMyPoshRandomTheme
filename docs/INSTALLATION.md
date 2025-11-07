# Installation Guide

## Prerequisites
- Windows PowerShell 5.1 or PowerShell 7+
- [oh-my-posh](https://ohmyposh.dev/docs/installation/windows)
- Themes installed under:
%LocalAppData%\Programs\oh-my-posh\themes

## Local Installation

1. Clone the repository:
 ```pws
 git clone https://github.com/<your-user>/OhMyPoshRandomTheme.git
 cd OhMyPoshRandomTheme
 ```

 2. Copy module files to your PowerShell modules folder:

```pws
$target = "$HOME\Documents\PowerShell\Modules\OhMyPoshRandomTheme\1.0.0"
New-Item -Path $target -ItemType Directory -Force
Copy-Item -Path .\src\* -Destination $target -Recurse
```

3. Import the module:

```pws
Import-Module OhMyPoshRandomTheme
```

4. Run the installer:

```pws
Install-OhMyPoshRandomTheme
```

5. Reload your profile or restart PowerShell:

```pws
. $PROFILE
```

You should now see:

[oh-my-posh] Random theme 'spaceship' loaded
