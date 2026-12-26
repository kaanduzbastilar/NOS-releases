# NOS one-line install (WinUtil style). Works even from a non-admin PowerShell:
#   irm https://raw.githubusercontent.com/kaanduzbastilar/NOS-releases/main/install.ps1 | iex
# Downloads the latest NOS package from the public NOS-releases repository, verifies SHA256, installs to C:\NOS,
# creates shortcuts and starts the Toolbox. (The source repository is private; tools\Publish-Release.ps1 copies
# this file to NOS-releases with every release.)

& {
    $ErrorActionPreference = 'Stop'
    $ProgressPreference = 'SilentlyContinue'
    $Repo = 'kaanduzbastilar/NOS-releases'
    $Self = "https://raw.githubusercontent.com/$Repo/main/install.ps1"
    $Dest = "$env:SystemDrive\NOS"
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

    # Plain ASCII on purpose: this file is read by irm | iex, whatever the console code page is
    function Write-NosStep { param([int]$N, [string]$Text) Write-Host ("   [{0}/5] " -f $N) -ForegroundColor DarkCyan -NoNewline; Write-Host $Text.PadRight(44, '.') -NoNewline }
    function Write-NosDone { param([string]$Note = 'done') Write-Host " $Note" -ForegroundColor Green }
    $host.UI.RawUI.WindowTitle = 'NOS install'
    Write-Host ''
    Write-Host '   N O S' -ForegroundColor Cyan
    Write-Host '   Windows 11 optimization kit' -ForegroundColor DarkGray
    Write-Host ('   ' + ('-' * 52)) -ForegroundColor DarkGray

    $admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    if (-not $admin) {
        Write-Host '   Administrator rights are needed; continuing in a new window.' -ForegroundColor Yellow
        Start-Process powershell.exe "-NoProfile -ExecutionPolicy Bypass -Command `"irm '$Self' | iex`"" -Verb RunAs
        return
    }

  try {
    Write-NosStep 1 'Checking the latest version'
    $manifest = Invoke-RestMethod "https://raw.githubusercontent.com/$Repo/main/manifest.json" -Headers @{ 'Cache-Control' = 'no-cache' } -TimeoutSec 30
    Write-NosDone "v$($manifest.version)"
    # What an installed NOS consists of (same list as lib\Updater.ps1 and Build-ISO)
    $items = 'Toolbox.ps1', 'Gui.ps1', 'FirstLogon.ps1', 'Launch.cmd', 'Launch-GUI.cmd', 'version.json', 'config.json', 'lib', 'lang', 'assets'
    $tmp = Join-Path $env:TEMP "NOS-install"
    try {
        Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
        New-Item -ItemType Directory $tmp | Out-Null
        $zip = Join-Path $tmp 'NOS.zip'
        Write-NosStep 2 'Downloading'
        Invoke-WebRequest $manifest.url -OutFile $zip -UseBasicParsing -TimeoutSec 60
        Write-NosDone ('{0:N1} MB' -f ((Get-Item $zip).Length / 1MB))

        Write-NosStep 3 'Verifying the package (SHA256)'
        $hash = (Get-FileHash $zip -Algorithm SHA256).Hash
        if ($hash -ne ([string]$manifest.sha256).ToUpper()) { throw "SHA256 mismatch! Expected $($manifest.sha256), got $hash. Installation cancelled." }
        Write-NosDone 'ok'

        Expand-Archive $zip (Join-Path $tmp 'x') -Force
        $src = Get-ChildItem (Join-Path $tmp 'x') -Recurse -Filter Toolbox.ps1 | Select-Object -First 1
        if (-not $src) { throw 'Invalid package.' }
        $src = $src.DirectoryName

        Write-NosStep 4 "Installing to $Dest"
        $cfgBackup = $null
        if (Test-Path "$Dest\config.json") { $cfgBackup = Get-Content "$Dest\config.json" -Raw }
        New-Item -ItemType Directory $Dest -Force | Out-Null
        # Replace the package and leave nothing else in C:\NOS (older files, an earlier full-repository copy)
        Get-ChildItem $Dest -Force | Where-Object { $_.Name -ne 'config.json' } | Remove-Item -Recurse -Force
        foreach ($item in $items) { Copy-Item (Join-Path $src $item) $Dest -Recurse -Force }
        if ($cfgBackup) { [IO.File]::WriteAllText("$Dest\config.json", $cfgBackup, (New-Object Text.UTF8Encoding $false)) }
        Get-ChildItem $Dest -Recurse -File | Unblock-File -ErrorAction SilentlyContinue
        Write-NosDone
    } finally {
        Remove-Item $tmp -Recurse -Force -ErrorAction SilentlyContinue
    }

    Write-NosStep 5 'Creating the shortcuts'
    # Same shortcuts as lib\Common.ps1 Set-NosShortcuts: the NOS window, plus the console menu in the Start menu
    $shell = New-Object -ComObject WScript.Shell
    $startMenu = "$env:ProgramData\Microsoft\Windows\Start Menu\Programs"
    foreach ($dir in [Environment]::GetFolderPath('Desktop'), $startMenu) {
        $lnk = $shell.CreateShortcut((Join-Path $dir 'NOS Toolbox.lnk'))
        $lnk.TargetPath = Join-Path $env:SystemRoot 'System32\conhost.exe'
        $lnk.Arguments = "--headless `"$Dest\Launch-GUI.cmd`""
        $lnk.WorkingDirectory = $Dest
        $lnk.IconLocation = "$Dest\assets\nos.ico"
        $lnk.WindowStyle = 7
        $lnk.Save()
    }
    $lnk = $shell.CreateShortcut((Join-Path $startMenu 'NOS Toolbox (Console).lnk'))
    $lnk.TargetPath = "$Dest\Launch.cmd"
    $lnk.WorkingDirectory = $Dest
    $lnk.IconLocation = "$Dest\assets\nos.ico"
    $lnk.Save()

    Write-NosDone
    Write-Host ''
    Write-Host "   NOS v$($manifest.version) is installed. Opening NOS Toolbox..." -ForegroundColor Green
    Start-Process (Join-Path $env:SystemRoot 'System32\conhost.exe') "--headless powershell.exe -NoProfile -ExecutionPolicy Bypass -STA -WindowStyle Hidden -File `"$Dest\Gui.ps1`""
    Start-Sleep -Seconds 3
  } catch {
    # The elevated window closes when the script ends: keep it open so the error can be read
    Write-Host ' failed' -ForegroundColor Red
    Write-Host ''
    Write-Host "   $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ''
    [void](Read-Host '   Press Enter to close')
  }
}
