. (Join-Path $PSScriptRoot 'common.ps1')

Install-WingetPackage -Id 'ImageMagick.ImageMagick' -Name 'ImageMagick'
Install-WingetPackage -Id 'sharkdp.fd' -Name 'fd'
Install-WingetPackage -Id 'jqlang.jq' -Name 'jq'
Install-WingetPackage -Id 'BurntSushi.ripgrep.MSVC' -Name 'ripgrep'
Install-WingetPackage -Id 'ajeetdsouza.zoxide' -Name 'zoxide'
Install-ScoopPackage -Package 'ghostscript'
