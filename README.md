# 🎨 OhMyPoshRandomTheme

A PowerShell module that brings **“Oh My Zsh”-style random themes** to [oh-my-posh](https://ohmyposh.dev).<br>
Automatically picks a random theme each time you open PowerShell — clean, simple, and fully customizable.

---

## 🚀 Features

- ✅ Random oh-my-posh theme at every startup
- ✅ Optional interactive installer (safely updates your `$PROFILE`)
- ✅ Automatic backup of your PowerShell profile
- ✅ Detects existing `.omp.json` themes
- ✅ Customizable candidate list (`$OMP_THEME_RANDOM_CANDIDATES`)
- ✅ Displays `[oh-my-posh] Random theme '<name>' loaded` at launch

---

## 🧩 Installation

```ps1
git clone https://github.com/<your-user>/OhMyPoshRandomTheme.git
cd OhMyPoshRandomTheme
Import-Module .\src\OhMyPoshRandomTheme.psm1
Install-OhMyPoshRandomTheme
```

Once installed, restart PowerShell or reload your profile:

```ps1
. $PROFILE
```

You should see something like:

```
[oh-my-posh] Random theme 'spaceship' loaded
```

---

## 🧠 Usage

### 🎯 Manual Theme Selection

If you set a fixed theme, it will load that theme every time instead of random:

```ps1
$env:OMP_THEME = "material"
```

### 📜 Listing Available Themes

```ps1
Get-AvailablePoshThemes
```

### ⚙️ Change Random Candidates

```ps1
$OMP_THEME_RANDOM_CANDIDATES = @('zash', 'spaceship', 'robbyrussell')
```

---

## 🧱 Project Structure

```
OhMyPoshRandomTheme/
├── src/
│   ├── OhMyPoshRandomTheme.psm1
│   └── OhMyPoshRandomTheme.psd1
├── examples/
│   └── ExampleProfile.ps1
├── docs/
│   └── INSTALLATION.md
├── Publish.ps1
└── README.md
```

---

## 📦 Publish to PowerShell Gallery

1. Register at [PowerShell Gallery](https://www.powershellgallery.com/)
2. Create an API Key
3. Run:

```ps1
Publish-Module -Path .\src -NuGetApiKey "<YOUR_API_KEY>"
```

---

## 🪄 Example Output

```
[oh-my-posh] Random theme 'spaceship' loaded
```

---

## 🧑‍💻 Author

**OctaEDLP00**
💡 GitHub: [@OctaEDLP00](https://github.com/OctaEDLP00)

---

## 🪪 License

[MIT License](./LICENSE)
