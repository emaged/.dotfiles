#requires -Version 5.1
# Dependency-free checks: parsing, previews and mocked helpers. No installers run.
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$failures = [Collections.Generic.List[string]]::new()
function Assert-True {
    param([bool]$Condition, [string]$Message)
    if (-not $Condition) { $failures.Add($Message) }
}

foreach ($file in Get-ChildItem (Join-Path $root 'windows') -Filter '*.ps1' -Recurse) {
    $tokens = $null
    $errors = $null
    $null = [Management.Automation.Language.Parser]::ParseFile($file.FullName, [ref]$tokens, [ref]$errors)
    foreach ($error in $errors) { $failures.Add("$($file.Name): $error") }
}

# If a preview accidentally reaches a package manager, fail instead of executing it.
function winget { throw 'Preview called winget' }
function scoop { throw 'Preview called scoop' }
function mise { throw 'Preview called mise' }
$preview = @(& (Join-Path $root 'windows/install.ps1') -DryRun -Modules @('Node.PS1', 'node') 6>&1)
Assert-True (@($preview -cmatch '^  node$').Count -eq 1) 'Mixed-case node was not normalized'
Assert-True (@($preview -match '^  node$').Count -eq 1) 'Mixed-case node ran more than once'
$expectedPlans = @{
    yazi = 'prerequisites,file-tools,yazi'
    cargo_packages = 'prerequisites,rust,cargo_packages'
    'dev-tools' = 'prerequisites,rust,file-tools,dev-tools'
}
foreach ($name in $expectedPlans.Keys) {
    $preview = @(& (Join-Path $root 'windows/install.ps1') -DryRun -Modules $name 6>&1)
    $order = ($preview -match '^  ' -replace '^  ', '') -join ','
    Assert-True ($order -eq $expectedPlans[$name]) "Unexpected module order for ${name}: $order"
}
& (Join-Path $root 'windows/install.ps1') -Help
$available = @(& (Join-Path $root 'windows/install.ps1') -List)
Assert-True ($available -contains 'node') 'Module listing omitted node'
$rejected = $false
try { & (Join-Path $root 'windows/install.ps1') -DryRun -Modules '../install' }
catch { $rejected = $true }
Assert-True $rejected 'Invalid module selection was accepted'

. (Join-Path $root 'windows/modules/common.ps1')
$script:calls = [Collections.Generic.List[string]]::new()
function scoop {
    $script:calls.Add(($args -join ' '))
    $global:LASTEXITCODE = 0
    if ($args[0] -eq 'bucket' -and $args[1] -eq 'list') {
        [pscustomobject]@{ Name = 'main'; Source = 'test'; Manifests = 1 }
    } elseif ($args[0] -eq 'list') {
        [pscustomobject]@{ Name = 'git'; Version = '1'; Info = '' }
    } elseif ($args[0] -eq 'install') {
        $global:LASTEXITCODE = 9
    } else { throw "Unexpected Scoop mutation: $args" }
}
Ensure-ScoopBucket -Name 'main'
Install-ScoopPackage -Package 'main/git'
Assert-True (-not ($script:calls -match 'bucket add|^install ')) 'Rerun mutated an installed Scoop package/bucket'
$rejected = $false
try { Install-ScoopPackage -Package 'missing' } catch { $rejected = $true }
Assert-True $rejected 'Failed Scoop install was reported as successful'

$oldPath = $env:Path
try {
    $env:Path = 'C:\bootstrap-test-session-path;' + $env:Path
    Refresh-Path
    Assert-True ($env:Path.StartsWith('C:\bootstrap-test-session-path;')) 'Refresh-Path discarded session entries'
} finally { $env:Path = $oldPath }

$script:calls.Clear()
function mise {
    $script:calls.Add(($args -join ' '))
    $global:LASTEXITCODE = 0
    switch ($args[2]) {
        'ls' { '[{"version":"24.0.0","requested_version":"24"}]' }
        'where' { 'C:\test\node' }
        default { throw "Unexpected mise mutation: $args" }
    }
}
Ensure-MiseTool -Tool 'node'
Assert-True (-not ($script:calls -match ' use | install ')) 'Existing mise selection was replaced or upgraded'
Assert-True ((Read-PackageList -Name 'pipx') -contains 'pynvim') 'Python provider missing from package list'

$script:calls.Clear()
$script:rustDefault = 'nightly'
$script:stableInstalled = $false
$script:componentExitCode = 0
function rustup {
    $command = $args -join ' '
    $script:calls.Add($command)
    $global:LASTEXITCODE = 0
    switch ($command) {
        'default' {
            if ($script:rustDefault -eq 'broken') {
                $global:LASTEXITCODE = 1
                Write-Error 'unreadable settings'
            } elseif (-not $script:rustDefault) {
                $global:LASTEXITCODE = 1
                Write-Error 'no default toolchain is configured'
            } else { "$script:rustDefault (default)" }
        }
        'run stable cargo --version' {
            if (-not $script:stableInstalled) { $global:LASTEXITCODE = 1 }
        }
        'toolchain install stable --profile default' { $script:stableInstalled = $true }
        'default stable' { $script:rustDefault = 'stable' }
        'component add --toolchain stable rust-analyzer rust-src rustfmt clippy' {
            if (-not $script:stableInstalled) { throw 'Components requested before stable Rust was installed' }
            $global:LASTEXITCODE = $script:componentExitCode
        }
        default { throw "Unexpected rustup command: $command" }
    }
}
Ensure-StableRust
Assert-True $script:stableInstalled 'Missing stable Rust was not installed with the default profile'
Assert-True ($script:rustDefault -eq 'nightly') 'Existing Rust default was changed'
Assert-True ($script:calls -contains 'component add --toolchain stable rust-analyzer rust-src rustfmt clippy') 'Missing stable Rust components'
$script:calls.Clear()
$script:rustDefault = ''
Ensure-StableRust
Ensure-StableRust
Assert-True ($script:rustDefault -eq 'stable') 'Missing Rust default was not set'
Assert-True (@($script:calls -eq 'default stable').Count -eq 1) 'Rust default was set repeatedly'
Assert-True (-not ($script:calls -match '^toolchain install')) 'Existing stable Rust was reinstalled'
Assert-True (@($script:calls -match '^component add ').Count -eq 2) 'Stable components were skipped on rerun'
$script:componentExitCode = 71
$rejected = $false
try { Ensure-StableRust } catch { $rejected = $_.Exception.Message -match 'exit code 71' }
Assert-True $rejected 'Rust component installation failure was ignored'
$script:componentExitCode = 0
$script:rustDefault = 'broken'
$rejected = $false
try { Ensure-StableRust } catch { $rejected = $_.Exception.Message -match 'unreadable settings' }
Assert-True $rejected 'Rust configuration error was ignored'

if ($failures.Count -gt 0) { throw ($failures -join "`n") }
Write-Host 'Windows parser, preview and mocked helper checks passed.'
