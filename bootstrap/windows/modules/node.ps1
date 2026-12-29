. (Join-Path $PSScriptRoot 'common.ps1')

if (-not (Test-Command mise)) {
    & (Join-Path $PSScriptRoot 'mise.ps1')
}

Write-Step 'Installing Node.js via mise...'
Ensure-MiseTool -Tool 'node' -Version 'latest'

Ensure-UserNpmPrefix

$packages = @(Read-PackageList -Name 'npm')

Write-Step 'Installing global npm packages...'

foreach ($package in $packages) {
    & mise -C $HOME exec node -- npm list -g --depth=0 $package *> $null
    if ($LASTEXITCODE -eq 0) {
        Write-Info "$package already installed"
        continue
    }

    Write-Step "Installing $package..."
    & mise -C $HOME exec node -- npm install -g $package
    Assert-NativeCommandSucceeded `
        -Description "Installing npm package $package" `
        -ExitCode $LASTEXITCODE
}

Save-PowerShellCompletion -Name codex -Generate {
    & mise -C $HOME exec node '--' codex completion powershell
}

Write-Info 'Global npm packages installation complete.'
