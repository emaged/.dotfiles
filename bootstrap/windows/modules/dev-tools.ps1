. (Join-Path $PSScriptRoot 'common.ps1')

Write-Step 'Installing development tools...'

$wingetPackages = @(
    @{ Id = 'Apache.Maven'; Name = 'Maven' },
    @{ Id = 'GitLab.GLab'; Name = 'GitLab CLI' },
    @{ Id = 'Microsoft.OpenJDK.25'; Name = 'Microsoft OpenJDK 25 (JDT LS runtime)' },
    @{ Id = 'Microsoft.OpenJDK.21'; Name = 'Microsoft OpenJDK 21' },
    @{ Id = 'Microsoft.OpenJDK.17'; Name = 'Microsoft OpenJDK 17' },
    @{ Id = 'Microsoft.OpenJDK.11'; Name = 'Microsoft OpenJDK 11' },
    @{ Id = 'EclipseAdoptium.Temurin.8.JDK'; Name = 'Temurin JDK 8' },
    @{ Id = 'MongoDB.MongoDBAtlasCLI'; Name = 'MongoDB Atlas CLI' },
    @{ Id = 'MongoDB.DatabaseTools'; Name = 'MongoDB Database Tools' },
    @{ Id = 'MongoDB.Shell'; Name = 'MongoDB Shell' },
    @{ Id = 'Postman.Postman'; Name = 'Postman' },
    @{ Id = 'RubyInstallerTeam.RubyWithDevKit.3.4'; Name = 'Ruby 3.4 with DevKit' },
    @{ Id = 'Clement.bottom'; Name = 'bottom' },
    @{ Id = 'sharkdp.bat'; Name = 'bat' },
    @{ Id = 'dandavison.delta'; Name = 'delta' },
    @{ Id = 'eza-community.eza'; Name = 'eza' },
    @{ Id = 'dundee.gdu'; Name = 'gdu' },
    @{ Id = 'JesseDuffield.lazygit'; Name = 'lazygit' },
    @{ Id = 'FiloSottile.mkcert'; Name = 'mkcert' }
)

foreach ($package in $wingetPackages) {
    Install-WingetPackage -Id $package.Id -Name $package.Name
}

Ensure-Scoop
Ensure-ScoopBucket -Name 'main'

$scoopPackages = @(
    'luarocks',
    'meson',
    'tectonic',
    'wget',
    'tree-sitter'
)

foreach ($package in $scoopPackages) {
    Install-ScoopPackage -Package $package
}

Write-Info 'Development tools installed.'
