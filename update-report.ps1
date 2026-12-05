param(
    [string]$SourcePath = (Join-Path $PSScriptRoot '../reports/anime-timeline-ranking.html'),
    [string]$Destination = 'reports/anime-timeline-ranking.html'
)
$ErrorActionPreference = 'Stop'

$sourceFile = Get-Item -LiteralPath $SourcePath
if ($sourceFile.PSIsContainer) { throw 'SourcePath must be an HTML file.' }

$publicRoot = [System.IO.Path]::GetFullPath((Join-Path $PSScriptRoot 'public'))
if ([System.IO.Path]::IsPathRooted($Destination)) {
    $destination = [System.IO.Path]::GetFullPath($Destination)
} else {
    $destination = [System.IO.Path]::GetFullPath((Join-Path $publicRoot $Destination))
}
$publicPrefix = $publicRoot.TrimEnd([char[]]@('\', '/')) + [System.IO.Path]::DirectorySeparatorChar
if (-not $destination.StartsWith($publicPrefix, [System.StringComparison]::OrdinalIgnoreCase)) {
    throw "Destination must stay inside the public directory: $publicRoot"
}

New-Item -ItemType Directory -Path ([System.IO.Path]::GetDirectoryName($destination)) -Force | Out-Null
Copy-Item -LiteralPath $sourceFile.FullName -Destination $destination -Force
if ((Get-FileHash -LiteralPath $sourceFile.FullName).Hash -ne (Get-FileHash -LiteralPath $destination).Hash) {
    throw 'Copied report does not match the source file.'
}

Write-Output "Report copied to $destination"
Write-Output 'If this is a new report, update public/reports/manifest.json and the archive links in public/index.html.'
Write-Output 'Review git diff, then commit and push to publish through Cloudflare.'
