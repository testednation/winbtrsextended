# Uninstall WinBtrfs driver packages and disable service cleanly
$ErrorActionPreference = 'SilentlyContinue'

# Remove btrfs.inf and btrfs-vol.inf entries from Windows Driver Store
$output = & pnputil.exe /enum-drivers 2>&1
$currentOem = $null
foreach ($line in $output) {
    if ($line -match 'Published Name\s*:\s*(oem\d+\.inf)') {
        $currentOem = $Matches[1]
    } elseif ($currentOem -and ($line -match 'Original Name\s*:\s*(btrfs(?:-vol)?\.inf)')) {
        & pnputil.exe /delete-driver $currentOem /uninstall /force | Out-Null
        $currentOem = $null
    }
}

# Disable btrfs service so it will not load after reboot
& sc.exe config btrfs start= disabled | Out-Null
& sc.exe delete btrfs | Out-Null

# Unregister shell extension COM entries if present
$shellDll = Join-Path $env:SystemRoot 'System32\shellbtrfs.dll'
if (Test-Path $shellDll) {
    & regsvr32.exe /u /s $shellDll | Out-Null
}
