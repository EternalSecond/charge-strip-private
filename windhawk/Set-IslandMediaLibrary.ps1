param([switch]$Restore)

$ErrorActionPreference = 'Stop'
$principal = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
if (!$principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    throw 'Run this script from an administrator PowerShell.'
}

$key = 'HKLM:\SOFTWARE\Windhawk\Engine\Mods\island-media-controls'
$config = Get-ItemProperty -LiteralPath $key
if ($config.Version -notin @('1.0.0', '1.0.15')) { throw 'Expected installed Island Media Controls 1.0.0 or 1.0.15.' }

$root = Join-Path (Split-Path $PSScriptRoot) 'build'
$version = $config.Version
$backup = if ($version -eq '1.0.0') { Join-Path $root 'island-media-original-library.txt' } else { Join-Path $root "island-media-original-library-${version}.txt" }
$name = "island-media-controls_${version}_charge-strip-tray-v12.dll"
$officialPattern = '^island-media-controls_' + [regex]::Escape($version) + '_\d+\.dll$'
$previous = @('island-media-controls_1.0.0_charge-strip.dll', 'island-media-controls_1.0.0_charge-strip-tray.dll', 'island-media-controls_1.0.0_charge-strip-tray-v2.dll', 'island-media-controls_1.0.0_charge-strip-tray-v3.dll', 'island-media-controls_1.0.0_charge-strip-tray-v4.dll', 'island-media-controls_1.0.0_charge-strip-tray-v5.dll', 'island-media-controls_1.0.0_charge-strip-tray-v6.dll')
$libraryDir = Join-Path $env:ProgramData 'Windhawk\Engine\Mods\64'
$previous += 'island-media-controls_1.0.0_charge-strip-tray-v7.dll'
$previous += 'island-media-controls_1.0.0_charge-strip-tray-v8.dll'
$previous += 'island-media-controls_1.0.0_charge-strip-tray-v9.dll'
$previous += 'island-media-controls_1.0.0_charge-strip-tray-v10.dll'
$previous += 'island-media-controls_1.0.0_charge-strip-tray-v11.dll'
if ($Restore) {
    $original = [IO.File]::ReadAllText($backup).Trim()
    if ($original -notmatch $officialPattern -or
        !(Test-Path -LiteralPath (Join-Path $libraryDir $original))) {
        throw 'Original library was not found.'
    }
    if ($config.LibraryFileName -ne $name -and $config.LibraryFileName -notin $previous) { throw 'The installed mod has changed since integration.' }
    Set-ItemProperty -LiteralPath $key -Name LibraryFileName -Value $original
} else {
    if ($config.LibraryFileName -eq $name) { return }
    if ($config.LibraryFileName -notin $previous -and $config.LibraryFileName -notmatch $officialPattern) {
        throw 'Unexpected installed library. Existing configuration was left intact.'
    }
    $binary = Join-Path $root $name
    Get-Item -LiteralPath $binary | Out-Null
    if ($config.LibraryFileName -notin $previous) { [IO.File]::WriteAllText($backup, $config.LibraryFileName) }
    Copy-Item -LiteralPath $binary -Destination (Join-Path $libraryDir $name) -Force
    Set-ItemProperty -LiteralPath $key -Name LibraryFileName -Value $name
}
