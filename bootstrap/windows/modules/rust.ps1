. (Join-Path $PSScriptRoot 'common.ps1')

Install-WingetPackage -Id 'Rustlang.Rustup' -Name 'Rustup'
Install-WingetPackage -Id 'LLVM.LLVM' -Name 'LLVM'
Install-WingetPackage -Id 'Kitware.CMake' -Name 'CMake'
Install-WingetPackage -Id 'Ninja-build.Ninja' -Name 'Ninja'
