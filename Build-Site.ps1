[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$PublicationPath,
    [Parameter(Mandatory)][string]$OutputDirectory
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'editor/Publication.ps1')
. (Join-Path $PSScriptRoot 'editor/Preview.ps1')

$file = Get-Item -LiteralPath $PublicationPath
if ($file.PSIsContainer -or $file.Length -gt 20000000) { throw 'Choose a publication JSON file under 20 MB.' }
$snapshot = [IO.File]::ReadAllBytes($file.FullName)
if ($snapshot.Length -gt 20000000) { throw 'Choose a publication JSON file under 20 MB.' }
$publication = ConvertTo-NewsPublication (ConvertFrom-NewsJson ($script:Utf8.GetString($snapshot)))

$output = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutputDirectory)
if (Test-Path -LiteralPath $output) { throw 'Choose a new output directory. Existing files will not be replaced.' }
$parent = Split-Path -Parent $output
[void][IO.Directory]::CreateDirectory($parent)
$staging = Join-Path $parent ('.c-news-build-' + [guid]::NewGuid())
try {
    $null = Write-NewsReaderSite $staging (Join-Path $PSScriptRoot 'assets') $publication -PublicationDownload $snapshot
    [IO.File]::WriteAllText((Join-Path $staging '.nojekyll'),'')
    [IO.Directory]::Move($staging,$output)
} finally {
    if ([IO.Directory]::Exists($staging)) {
        $resolved = (Resolve-Path -LiteralPath $staging).ProviderPath
        if ($resolved -eq [IO.Path]::GetFullPath($staging) -and (Split-Path -Parent $resolved) -eq [IO.Path]::GetFullPath($parent)) {
            Remove-Item -LiteralPath $resolved -Recurse -Force
        }
    }
}
Join-Path $output 'index.html'
