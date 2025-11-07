$moduleName = "OhMyPoshRandomTheme"
$version = "1.0.0"
$modulePath = ".\src"
$packagePath = "$moduleName.$version.nupkg"

# Build .nupkg for PSGallery
Publish-Module -Path $modulePath -NuGetApiKey "<YOUR_API_KEY>" -Verbose
