[CmdletBinding()]
param(
    [string]$SourceRoot,
    [switch]$SkipService
)

$ErrorActionPreference = 'Stop'
if (!$SourceRoot) { $SourceRoot = Join-Path $PSScriptRoot '..\IoTGateway' }
$SourceRoot = (Resolve-Path $SourceRoot).Path
$dotnetCommand = Get-Command dotnet -ErrorAction SilentlyContinue
if ($dotnetCommand) {
    $dotnetPath = $dotnetCommand.Source
} else {
    $dotnetPath = Join-Path $env:ProgramFiles 'dotnet\dotnet.exe'
    if (!(Test-Path $dotnetPath)) { throw 'The .NET SDK is required to publish the Docker inputs.' }
}
$dockerfile = Get-Content (Join-Path $PSScriptRoot 'IoTGateway.Dockerfile') -Raw
$utilities = [regex]::Matches($dockerfile, 'IoTGateway/Utilities/([^/]+)/bin/Release/PublishOutputLinux') |
    ForEach-Object { $_.Groups[1].Value } | Select-Object -Unique

function Publish-Project([string]$ProjectDirectory, [string]$Name, [string]$Output) {
    $project = Join-Path $ProjectDirectory "$Name.csproj"
    if (!(Test-Path $project)) { throw "Project not found: $project" }
    Write-Host "Publishing $Name for linux-x64..."
    & $dotnetPath publish $project -c Release -r linux-x64 --self-contained true -o $Output -v minimal
    if ($LASTEXITCODE -ne 0) { throw "Publishing $Name failed with exit code $LASTEXITCODE" }
}

$serviceDirectory = Join-Path $SourceRoot 'Waher.IoTGateway.Svc'
$serviceOutput = Join-Path $serviceDirectory 'bin\Release\PublishOutputLinux'
if (!$SkipService) {
    Publish-Project $serviceDirectory 'Waher.IoTGateway.Svc' $serviceOutput
}

foreach ($utility in $utilities) {
    $directory = Join-Path $SourceRoot "Utilities\$utility"
    Publish-Project $directory $utility (Join-Path $directory 'bin\Release\PublishOutputLinux\linux-x64')
}

$required = @('Waher.IoTGateway.Svc', 'Waher.IoTGateway.Svc.Linux.manifest', 'Gateway.config',
    'Default', 'Graphics', 'Highlight', 'Language', 'Reports', 'Root', 'Transforms')
foreach ($entry in $required) {
    if (!(Test-Path (Join-Path $serviceOutput $entry))) {
        throw "Required gateway publish artifact missing: $entry"
    }
}
foreach ($utility in $utilities) {
    $executable = Join-Path $SourceRoot "Utilities\$utility\bin\Release\PublishOutputLinux\linux-x64\$utility"
    if (!(Test-Path $executable)) { throw "Required utility executable missing: $executable" }
}
Write-Host "Published gateway and $($utilities.Count) utilities. Docker inputs are ready."
