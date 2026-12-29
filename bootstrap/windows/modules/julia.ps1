. (Join-Path $PSScriptRoot 'common.ps1')

Write-Step 'Installing Julia via juliaup...'
Install-WingetPackage -Id '9NJNWW8PVKMN' -Name 'Julia' -Source 'msstore'

Refresh-Path

if (Test-Command juliaup) {
    & juliaup add release
    Assert-NativeCommandSucceeded `
        -Description 'Installing the Julia release channel' `
        -ExitCode $LASTEXITCODE

    & juliaup default release
    Assert-NativeCommandSucceeded `
        -Description 'Selecting the Julia release channel' `
        -ExitCode $LASTEXITCODE

    Save-PowerShellCompletion -Name juliaup -Generate {
        & juliaup completions power-shell
    }

    Write-Info 'Julia installation complete.'
} else {
    throw 'Juliaup is not available after the Store installation. Finish the Store installation, reopen PowerShell, and rerun the julia module.'
}
