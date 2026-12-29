. (Join-Path $PSScriptRoot 'common.ps1')

Install-WingetPackage -Id 'Mozilla.Firefox' -Name 'Firefox'
Write-Info 'Firefox installed. This bootstrap does not force the Windows default browser.'
